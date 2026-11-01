class Shop < ApplicationRecord
  validates :name, presence: true
  validates :name, :slug, uniqueness: true

  enum :status, { pending: 0, active: 1, disabled: 2 }

  slug :name

  belongs_to :vendor
  # has_many :products, dependent: :destroy
  # has_many :reviews, as: :reviewable, dependent: :destroy
  # has_many :follows, dependent: :destroy
  def self.ransackable_attributes(auth_object = nil)
    return [] unless auth_object == :vendor

    %w[name slug status average_rating reviews_count] + _ransackers.keys
  end

  def self.ransackable_associations(auth_object = nil)
    return [] unless auth_object == :vendor

    %w[vendor]
  end

  def self.ransortable_attributes(auth_object = nil)
    return [] unless auth_object == :vendor

    ransackable_attributes(auth_object)
  end
end
