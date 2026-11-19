require 'rails_helper'

RSpec.describe Review, type: :model do
  let(:customer) { create(:customer) }
  let(:shop) { create(:shop) }

  def build_review(overrides = {})
    build(:review, { customer: customer, reviewable: shop, rating: 3, body: 'Test body' }.merge(overrides))
  end

  describe 'validations' do
    it 'is valid with valid attributes' do
      expect(build_review).to be_valid
    end

    it { should validate_presence_of(:rating) }
    it { should validate_presence_of(:body) }

    it 'should have unique customer_id, reviewable_type, reviewable_id' do
      existing = create(:review)
      review = build_review(customer: existing.customer, reviewable: existing.reviewable)
      expect(review).not_to be_valid
    end
  end

  describe 'associations' do
    it { should belong_to(:customer) }
  end
end
