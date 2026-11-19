class Product < ApplicationRecord
  validates :title, presence: true
  validates :title, uniqueness: { scope: :shop_id, case_sensitive: false }

  enum :status, { draft: 0, active: 1, archived: 2 }

  belongs_to :shop
  belongs_to :category
  has_many :product_variants, dependent: :destroy
end
