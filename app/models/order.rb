# app/models/order.rb
class Order < ApplicationRecord
  include AASM

  belongs_to :user
  has_many :order_items, dependent: :destroy

  aasm column: 'status' do
    state :pending, initial: true
    state :processing, :shipped, :delivered, :cancelled

    event :process do
      transitions from: :pending, to: :processing
    end

    event :ship do
      transitions from: :processing, to: :shipped
    end

    event :deliver do
      transitions from: :shipped, to: :delivered
    end

    event :cancel do
      transitions from: [:pending, :processing], to: :cancelled
    end
  end
end