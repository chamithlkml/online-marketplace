require 'rails_helper'

RSpec.describe Follow, type: :model do
  let(:customer) { create(:customer) }
  let(:shop) { create(:shop) }

  def build_follow(overrides = {})
    build(:follow, { customer: customer, shop: shop }.merge(overrides))
  end

  describe 'validations' do
    it 'is valid with valid attributes' do
      expect(build_follow).to be_valid
    end

    it 'has unique customer_id, shop_id' do
      follow1 = create(:follow, customer: customer, shop: shop)
      follow2 = build_follow(customer: follow1.customer, shop: follow1.shop)
      expect(follow2).not_to be_valid
    end
  end

  describe 'associations' do
    it { should belong_to(:customer) }
    it { should belong_to(:shop) }
  end
end
