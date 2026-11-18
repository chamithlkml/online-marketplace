class WishlistItem < ApplicationRecord
  belongs_to :customer
  belongs_to :product_variant
  validates :customer_id, uniqueness: { scope: :product_variant_id }
end
