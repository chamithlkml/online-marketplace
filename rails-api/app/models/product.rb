class Product < ApplicationRecord
  validates :title, presence: true
  validates :title, uniqueness: { scope: :shop_id, case_sensitive: false }
  before_save :set_published_at, if: -> { will_save_change_to_status?(to: "active") }

  enum :status, { draft: 0, active: 1, archived: 2 }, validate: true
  scope :published_since, ->(date) { active.where("published_at >= ?", date) }

  belongs_to :shop
  belongs_to :category
  has_many :product_variants, dependent: :destroy

  def self.ransackable_attributes(auth_object = nil)
    return [] unless vendor_or_customer?(auth_object)

    %w[id title description status published_at created_at] + _ransackers.keys
  end

  def self.ransackable_associations(auth_object = nil)
    return [] unless vendor_or_customer?(auth_object)

    %w[shop product_variants]
  end

  def self.ransortable_attributes(auth_object = nil)
    return [] unless vendor_or_customer?(auth_object)

    ransackable_attributes(auth_object)
  end

  private

  def set_published_at
    self.published_at = Time.current
  end
end
