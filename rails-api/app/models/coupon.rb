class Coupon < ApplicationRecord
  validates :code, :discount_type, :value, :valid_until, :valid_from, :usage_limit, :usage_count, presence: true
  validates :code, uniqueness: { case_sensitive: false }

  enum :discount_type, { percent: 0, fixed: 1 }

  has_many :orders
end
