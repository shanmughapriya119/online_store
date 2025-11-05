# app/controllers/products_controller.rb
class ProductsController < ApplicationController
  skip_before_action :check_risk_and_mfa, only: [:index, :show]

  def index
    @products = Product.active.in_stock
    session[:pages_visited] = (session[:pages_visited].to_i + 1)
  end

  def show
    @product = Product.find(params[:id])
    session[:pages_visited] = (session[:pages_visited].to_i + 1)
  end
end