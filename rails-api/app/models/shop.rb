class Shop < ApplicationRecord
  validates :name, presence: true
  validates :name, :slug, uniqueness: true

  enum :status, { pending: 0, active: 1, disabled: 2 }

  slug :name

  belongs_to :vendor
  # has_many :products, dependent: :destroy
  # has_many :reviews, as: :reviewable, dependent: :destroy
  # has_many :follows, dependent: :destroy
end
