# app/models/product.rb
class Product < ApplicationRecord
  validates :name, :price, :stock_quantity, presence: true
  validates :price, numericality: { greater_than: 0 }
  validates :stock_quantity, numericality: { greater_than_or_equal_to: 0 }

  scope :active, -> { where(active: true) }
  scope :in_stock, -> { where('stock_quantity > 0') }

  def reduce_stock(quantity)
    update!(stock_quantity: stock_quantity - quantity)
  end
end