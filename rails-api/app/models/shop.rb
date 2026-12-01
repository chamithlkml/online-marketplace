class Shop < ApplicationRecord
  validates :name, presence: true
  validates :name, :slug, uniqueness: true

  enum :status, { pending: 0, active: 1, disabled: 2 }, validate: true

  slug :name

  belongs_to :vendor
  has_many :products, dependent: :destroy
  has_many :reviews, as: :reviewable, dependent: :destroy
  has_many :follows, dependent: :destroy
  def self.ransackable_attributes(auth_object = nil)
    return [] unless vendor?(auth_object)

    %w[id name slug status average_rating reviews_count created_at] + _ransackers.keys
  end

  def self.ransackable_associations(auth_object = nil)
    return [] unless vendor?(auth_object)

    %w[vendor products]
  end

  def self.ransortable_attributes(auth_object = nil)
    return [] unless vendor?(auth_object)

    ransackable_attributes(auth_object)
  end
end
