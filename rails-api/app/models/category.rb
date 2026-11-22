class Category < ApplicationRecord
  validates :name, :slug, presence: true
  validates :slug, uniqueness: true

  slug :name

  has_many :sub_categories, class_name: "Category", foreign_key: "category_id", dependent: :destroy
  belongs_to :category, class_name: "Category", optional: true
  has_many :products

  def self.ransackable_attributes(auth_object = nil)
    return [] unless [ :vendor, :customer ].include?(auth_object)

    %w[name slug status position] + _ransackers.keys
  end

  def self.ransackable_associations(auth_object = nil)
    return [] unless [ :vendor, :customer ].include?(auth_object)

    %w[category, sub_categories]
  end

  def self.ransortable_attributes(auth_object = nil)
    return [] unless [ :vendor, :customer ].include?(auth_object)

    ransackable_attributes(auth_object)
  end
end
