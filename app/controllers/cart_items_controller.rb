# app/controllers/cart_items_controller.rb
class CartItemsController < ApplicationController
  before_action :authenticate_user!

  def index
    @cart_items = current_user.cart_items.includes(:product)
    @total = @cart_items.sum(&:total_price)
    session[:behavioral_data] ||= {}
    session[:behavioral_data][:cart_total] = @total
    session[:behavioral_data][:items_in_cart] = @cart_items.sum(:quantity)
  end

  def create
    @product = Product.find(params[:product_id])
    @cart_item = current_user.cart_items.find_or_initialize_by(product: @product)
    @cart_item.quantity = @cart_item.quantity.to_i + params[:quantity].to_i

    if @cart_item.save
      redirect_to cart_items_path, notice: 'Product added to cart'
    else
      redirect_to product_path(@product), alert: @cart_item.errors.full_messages.join(', ')
    end
  end

  def update
    @cart_item = current_user.cart_items.find(params[:id])
    if @cart_item.update(quantity: params[:quantity].to_i)
      redirect_to cart_items_path, notice: 'Cart updated'
    else
      redirect_to cart_items_path, alert: @cart_item.errors.full_messages.join(', ')
    end
  end

  def destroy
    @cart_item = current_user.cart_items.find(params[:id])
    @cart_item.destroy
    redirect_to cart_items_path, notice: 'Item removed from cart'
  end
end