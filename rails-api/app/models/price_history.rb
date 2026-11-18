class PriceHistory < ApplicationRecord
  validates :price_cents, :changed_at, presence: true

  belongs_to :product_variant
end
