require 'rails_helper'

RSpec.describe Order, type: :model do
  let(:customer) { create(:customer) }
  let(:placed_order) { create(:order, customer: customer, status: :placed) }

  def build_order(overrides = {})
    build(:order, { customer: customer, status: :draft, total_cents: 200_000 }.merge(overrides))
  end

  describe 'validations' do
    it 'is valid with valid attributes' do
      expect(build_order).to be_valid
    end

    it { should validate_presence_of(:total_cents) }
  end

  describe 'status enum' do
    it 'maps statuses to fixed integer values' do
      expect(Order.statuses).to eq('draft' => 0, 'placed' => 1, 'cancelled' => 2, 'out_for_delivery' => 3, 'delivered' => 4)
    end

    it 'provides predicate methods' do
      expect(placed_order).to be_placed
      expect(placed_order).not_to be_draft
      expect(placed_order).not_to be_cancelled
      expect(placed_order).not_to be_out_for_delivery
      expect(placed_order).not_to be_delivered
    end

    it 'provides scopes' do
      cancelled_order = create(:order, customer: customer, status: :cancelled)
      expect(Order.cancelled).to include(cancelled_order)
    end

    it 'raises ArgumentError for unknown status' do
      expect { build_order(status: :abandoned) }.to raise_error(ArgumentError)
    end
  end

  describe 'associations' do
    it { should belong_to(:customer) }
    it { should belong_to(:coupon).optional }
    it { should have_one(:address) }
  end
end
