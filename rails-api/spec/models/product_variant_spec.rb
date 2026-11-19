require 'rails_helper'

RSpec.describe ProductVariant, type: :model do
  let(:product) { create(:product) }
  let(:other_product) { create(:product) }
  let(:customer) { create(:customer) }

  def build_product_variant(overrides = {})
    build(:product_variant, { product: product, sku: 'galaxy_s5_2014', name: 'Galaxy S5 2014', price_cents: 340_000, stock_quantity: 100 }.merge(overrides))
  end

  describe 'validations' do
    it 'is valid with valid attributes' do
      expect(build_product_variant).to be_valid
    end

    it 'must have a sku' do
      expect(build_product_variant(sku: nil)).not_to be_valid
    end

    it 'must have a name' do
      expect(build_product_variant(name: nil)).not_to be_valid
    end

    it 'must have a price_cents' do
      expect(build_product_variant(price_cents: nil)).not_to be_valid
    end

    it 'sku must be unique' do
      build_product_variant(sku: 'some-sku').save!
      expect(build_product_variant(sku: 'some-sku', name: 'Other name')).not_to be_valid
    end

    it 'name must be unique for a given product' do
      build_product_variant(sku: 'test-sku1', name: 'some-name').save!

      expect(build_product_variant(name: 'some-name')).not_to be_valid
      expect(build_product_variant(sku: 'test-sku2', product: other_product, name: 'some-name')).to be_valid
    end

    it { should validate_numericality_of(:stock_quantity).only_integer.is_greater_than_or_equal_to(0) }
  end

  describe 'associations' do
    it 'has many price histories' do
      product_variant = create(:product_variant, product: product, price_cents: 10_000)
      product_variant.update!(price_cents: 12_000)
      expect(product_variant.price_histories.count).to be > 0

      expect { product_variant.update!(price_cents: 13_000) }.to change(PriceHistory, :count).by(1)
    end

    it { should have_many(:reviews) }
  end

  describe 'reviews counter_cache' do
    it 'should increment reviews_count when a review added' do
      product_variant = create(:product_variant, product: product)
      create(:review, reviewable: product_variant, customer: customer)

      expect(product_variant.reload.reviews_count).to eq(1)
    end
  end
end
