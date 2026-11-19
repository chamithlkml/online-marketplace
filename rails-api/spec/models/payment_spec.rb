require 'rails_helper'

RSpec.describe Payment, type: :model do
  let(:order) { create(:order) }
  let(:visa_payment) { create(:payment, order: order, provider: :visa) }

  def build_payment(overrides = {})
    build(:payment, { order: order, provider: :visa, status: :initiated, amount_cents: 100_00, paid_at: Time.current }.merge(overrides))
  end

  describe 'validations' do
    it 'is valid with valid attributes' do
      expect(build_payment).to be_valid
    end

    it { should validate_presence_of(:provider) }
    it { should validate_presence_of(:status) }
    it { should validate_presence_of(:amount_cents) }
  end

  describe 'provider enum' do
    it 'maps providers to fixed integer values' do
      expect(Payment.providers).to eq('visa' => 0, 'master' => 1, 'banked' => 2, 'stripe' => 3)
    end

    it 'provides predicate methods' do
      expect(visa_payment).to be_visa
      expect(visa_payment).not_to be_master
      expect(visa_payment).not_to be_banked
      expect(visa_payment).not_to be_stripe
    end

    it 'provides scopes' do
      payment = create(:payment, order: order, provider: :master)
      expect(Payment.master).to include(payment)
    end

    it 'raises ArgumentError for an unknown provider' do
      expect { build_payment(provider: :cash) }.to raise_error(ArgumentError)
    end
  end

  describe 'associations' do
    it { should belong_to(:order) }
  end
end
