require 'rails_helper'

RSpec.describe Category, type: :model do
  let(:mobile) { create(:category, name: 'Mobile') }
  let(:shop) { create(:shop) }

  def build_category(overrides = {})
    build(:category, overrides)
  end

  describe 'validations' do
    it 'is valid with valid params' do
      expect(build_category).to be_valid
    end

    it 'must have name' do
      category = build_category(name: nil)
      expect(category).not_to be_valid
    end

    it 'slug must be unique' do
      category = build_category(slug: mobile.slug)
      expect(category).not_to be_valid
    end
  end

  describe 'associations' do
    it 'can have many products' do
      product1 = create(:product, category: mobile, shop: shop)
      product2 = create(:product, category: mobile, shop: shop)

      expect(mobile.products).to include(product1, product2)
    end

    it 'can have many sub categories' do
      sub_category1 = create(:category, category: mobile)
      sub_category2 = create(:category, category: mobile)

      expect(mobile.sub_categories).to include(sub_category1, sub_category2)
    end
  end
end
