class Category < ApplicationRecord
  validates :name, :slug, presence: true
  validates :slug, uniqueness: true

  slug :name

  has_many :sub_categories, class_name: "Category", foreign_key: "category_id", dependent: :destroy
  belongs_to :category, class_name: "Category", optional: true
  has_many :products
end
