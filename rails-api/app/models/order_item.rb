class OrderItem < ApplicationRecord
  validates :quantity, :unit_price_cents, presence: true
  validates :quantity, numericality: { only_integer: true, greater_than: 0 }

  belongs_to :order
  belongs_to :product_variant
  belongs_to :shop
end
