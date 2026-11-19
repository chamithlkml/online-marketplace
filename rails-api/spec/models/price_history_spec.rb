require 'rails_helper'

RSpec.describe PriceHistory, type: :model do
  let(:product_variant) { create(:product_variant) }

  def build_price_history(overrides = {})
    build(:price_history, { product_variant: product_variant }.merge(overrides))
  end

  describe 'validations' do
    it 'is valid with valid attributes' do
      expect(build_price_history).to be_valid
    end

    it 'must have a price_cents' do
      expect(build_price_history(price_cents: nil)).not_to be_valid
    end
  end

  describe 'associations' do
    it 'belongs to product variant' do
      price_history = create(:price_history, product_variant: product_variant, price_cents: 123_000)
      expect(price_history.product_variant).to eq(product_variant)
    end
  end
end
