# app/models/cart_item.rb
class CartItem < ApplicationRecord
  belongs_to :user
  belongs_to :product

  validates :quantity, numericality: { greater_than: 0 }
  validate :product_in_stock

  def total_price
    product.price * quantity
  end

  private

  def product_in_stock
    return unless product && quantity
    if quantity > product.stock_quantity
      errors.add(:quantity, "Not enough stock available")
    end
  end
end