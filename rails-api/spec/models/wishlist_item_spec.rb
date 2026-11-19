require 'rails_helper'

RSpec.describe WishlistItem, type: :model do
  let(:customer) { create(:customer) }
  let(:product_variant) { create(:product_variant) }

  def build_wishlist_item(overrides = {})
    build(:wishlist_item, { customer: customer, product_variant: product_variant }.merge(overrides))
  end

  describe 'validations' do
    it 'is valid with valid attributes' do
      expect(build_wishlist_item).to be_valid
    end

    it 'has unique customer_id with product_variant_id' do
      item1 = create(:wishlist_item, customer: customer, product_variant: product_variant)
      item2 = build_wishlist_item(customer: item1.customer, product_variant: item1.product_variant)
      expect(item2).not_to be_valid
    end
  end

  describe 'associations' do
    it { should belong_to(:customer) }
    it { should belong_to(:product_variant) }
  end
end
