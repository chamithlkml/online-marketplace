require 'rails_helper'

RSpec.describe Address, type: :model do
  let(:customer) { create(:customer) }
  def build_address(overrides = {})
    build(:address, { addressable: customer }.merge(overrides))
  end

  describe 'validations' do
    subject { build_address }
    it { should validate_presence_of(:house_no) }
    it { should validate_presence_of(:street) }
    it { should validate_presence_of(:city) }
    it { should validate_presence_of(:postcode) }
    it { should validate_presence_of(:country_code) }
    it 'should have only one default address per customer' do
      address = build_address(is_default: true)
      address.save!
      expect(address).to be_default
      address2 = build_address(is_default: true)
      address2.save!
      expect(address2).to be_default
      address.reload
      expect(address).to be_non_default
    end
  end

  describe 'associations' do
    subject { build_address }
    it { should belong_to(:addressable) }
  end
end
