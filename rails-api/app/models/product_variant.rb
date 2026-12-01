class ProductVariant < ApplicationRecord
  validates :sku, uniqueness: { case_sensitive: false }
  validates :sku, :name, :price_cents, presence: true
  validates :name, uniqueness: { scope: :product_id, case_sensitive: false }
  validates :stock_quantity, numericality: { only_integer: true, greater_than_or_equal_to: 0 }

  belongs_to :product
  has_many :order_items, dependent: :destroy
  has_many :price_histories, dependent: :destroy
  has_many :reviews, as: :reviewable, dependent: :destroy
  has_many :wishlist_items, dependent: :destroy

  after_save :add_price_history, if: :saved_change_to_price_cents?

  def self.ransackable_attributes(auth_object = nil)
    return [] unless vendor_or_customer?(auth_object)

    %w[id sku name price_cents stock_quantity reviews_count created_at] + _ransackers.keys
  end

  def self.ransackable_associations(auth_object = nil)
    return [] unless vendor_or_customer?(auth_object)

    %w[product]
  end

  def self.ransortable_attributes(auth_object = nil)
    return [] unless vendor_or_customer?(auth_object)

    ransackable_attributes(auth_object)
  end

  private

  def add_price_history
    price_histories.create!(price_cents: price_cents, changed_at: Time.current)
  end
end
