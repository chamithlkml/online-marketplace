class Address < ApplicationRecord
  validates :house_no, :street, :city, :postcode, :country_code, presence: true
  validates :is_default, uniqueness: { scope: [ :addressable_id, :addressable_type ], conditions: -> { where(is_default: true) } }

  enum :is_default, { default: true, non_default: false }

  belongs_to :addressable, polymorphic: true

  before_validation :ensure_others_non_default, if: :default?

  private

  def ensure_others_non_default
    addressable.addresses.where.not(id: id)
      .where(is_default: true)
      .update_all(is_default: false) unless addressable.nil?
  end
end
