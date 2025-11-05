# app/controllers/orders_controller.rb
class OrdersController < ApplicationController
  before_action :authenticate_user!

  def new
    @cart_items = current_user.cart_items.includes(:product)
    return redirect_to cart_items_path, alert: 'Your cart is empty' if @cart_items.empty?

    @order = Order.new
    calculate_risk_and_require_mfa_if_needed
  end

  def index
    @orders = current_user.orders
  end

  def create
    @order = current_user.orders.build(order_params)
    
    if high_risk_order? && !session[:mfa_verified]
      session[:require_mfa_verification] = true
      session[:return_to] = new_order_path
      redirect_to mfa_verification_path and return
    end

    if create_order_with_items
      session[:mfa_verified] = false
      session[:mfa_verified_at] = nil
      redirect_to order_path(@order), notice: 'Order placed successfully'
    else
      render :new
    end
  end

  def show
    @order = current_user.orders.find(params[:id])
  end

  private

  def order_params
    params.require(:order).permit(:shipping_address, :billing_address)
  end

  def calculate_risk_and_require_mfa_if_needed
    cart_total = @cart_items.sum(&:total_price)
    session[:behavioral_data] ||= {}
    session[:behavioral_data][:cart_total] = cart_total
    session[:behavioral_data][:items_in_cart] = @cart_items.sum(:quantity)

    risk_service = MlRiskScoringService.new(current_user, request, session[:behavioral_data])
    
    if risk_service.high_risk?
      session[:require_mfa_verification] = true
      session[:return_to] = new_order_path
    end
  end

  def high_risk_order?
    risk_service = MlRiskScoringService.new(current_user, request, session[:behavioral_data])
    risk_service.high_risk?
  end

  def create_order_with_items
    Order.transaction do
      @order.total_amount = calculate_total
      @order.risk_data = { risk_score: MlRiskScoringService.new(current_user, request, session[:behavioral_data]).calculate_risk_score }
      @order.mfa_verified = session[:mfa_verified] || false
      
      if @order.save
        add_order_items
        clear_cart
        true
      else
        false
      end
    end
  end

  def calculate_total
    current_user.cart_items.includes(:product).sum do |item|
      item.product.price * item.quantity
    end
  end

  def add_order_items
    current_user.cart_items.includes(:product).each do |cart_item|
      @order.order_items.create!(
        product: cart_item.product,
        quantity: cart_item.quantity,
        unit_price: cart_item.product.price
      )
      cart_item.product.reduce_stock(cart_item.quantity)
    end
  end

  def clear_cart
    current_user.cart_items.destroy_all
  end
end