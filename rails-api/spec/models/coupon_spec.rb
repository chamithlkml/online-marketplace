require 'rails_helper'

RSpec.describe Coupon, type: :model do
  def build_coupon(overrides = {})
    build(:coupon, overrides)
  end

  describe 'validations' do
    subject { build_coupon }

    it 'should be valid with valid attributes' do
      expect(build_coupon).to be_valid
    end

    it { should validate_presence_of(:code) }
    it { should validate_presence_of(:discount_type) }
    it { should validate_presence_of(:value) }
    it { should validate_presence_of(:valid_from) }
    it { should validate_presence_of(:valid_until) }
    it { should validate_presence_of(:usage_limit) }
    it { should validate_presence_of(:usage_count) }

    it 'should have a unique code' do
      create(:coupon, code: 'TESTCODE')
      expect(build_coupon(code: 'TESTCODE')).not_to be_valid
      expect(build_coupon(code: 'testcode')).not_to be_valid
    end
  end
end
