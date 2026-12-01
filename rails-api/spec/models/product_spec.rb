require 'rails_helper'

RSpec.describe Product, type: :model do
  let(:category) { create(:category) }
  let(:shop) { create(:shop) }
  let(:active_product) { create(:product, shop: shop, category: category, status: :active) }

  def build_product(overrides = {})
    build(:product, { shop: shop, category: category, title: 'Product A' }.merge(overrides))
  end

  describe 'validations' do
    it 'is valid with valid attributes' do
      expect(build_product).to be_valid
    end

    it 'must have a title' do
      expect(build_product(title: nil)).not_to be_valid
    end

    it 'title should be unique for a given shop' do
      build_product(title: 'Some Title').save!

      expect(build_product(title: 'Some Title')).not_to be_valid
      expect(build_product(title: 'some title')).not_to be_valid
    end
  end

  describe 'status enum' do
    it 'maps statuses to fixed integer values' do
      expect(Product.statuses).to eq('draft' => 0, 'active' => 1, 'archived' => 2)
    end

    it 'provides predicate methods' do
      expect(active_product).to be_active
      expect(active_product).not_to be_draft
      expect(active_product).not_to be_archived
    end

    it 'provides scopes' do
      product = create(:product, shop: shop, category: category, status: :active)
      expect(Product.active).to include(product)
    end

    it 'is invalid with an unknown status' do
      product = build_product(status: :modified)
      expect(product).not_to be_valid
      expect(product.errors[:status]).to include('is not included in the list')
    end
  end

  describe 'associations' do
    it 'has many product variants' do
      variant1 = create(:product_variant, product: active_product)
      variant2 = create(:product_variant, product: active_product)

      expect(active_product.product_variants).to include(variant1, variant2)
    end

    it 'belongs to a shop' do
      product = create(:product, shop: shop)
      expect(product.shop).to eq(shop)
    end

    it 'belongs to a category' do
      product = create(:product, category: category)
      expect(product.category).to eq(category)
    end
  end
end
