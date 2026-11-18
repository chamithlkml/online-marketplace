class Order < ApplicationRecord
  validates :total_cents, presence: true

  enum :status, { draft: 0, placed: 1, cancelled: 2, out_for_delivery: 3, delivered: 4 }

  belongs_to :customer
  belongs_to :coupon, optional: true
  has_one :address, as: :addressable
  has_many :order_items, dependent: :destroy
end
