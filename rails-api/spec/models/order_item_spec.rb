require 'rails_helper'

RSpec.describe OrderItem, type: :model do
  def build_order_item(overrides = {})
    build(:order_item, overrides)
  end

  describe 'validations' do
    subject { build_order_item }

    it 'is valid with valid attributes' do
      expect(build_order_item).to be_valid
    end

    it { should validate_presence_of(:quantity) }
    it { should validate_presence_of(:unit_price_cents) }
    it { should validate_numericality_of(:quantity).only_integer.is_greater_than(0) }
  end

  describe 'associations' do
    it { should belong_to(:order) }
    it { should belong_to(:product_variant) }
    it { should belong_to(:shop) }
  end
end
