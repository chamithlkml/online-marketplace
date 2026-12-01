require "rails_helper"

RSpec.describe CategoryPolicy do
  let(:vendor) { create(:vendor) }
  let(:customer) { create(:customer) }
  let(:category) { create(:category) }

  describe "#show?" do
    it "allows a vendor" do
      expect(described_class.new(vendor, category).show?).to be(true)
    end

    it "allows a customer" do
      expect(described_class.new(customer, category).show?).to be(true)
    end

    it "denies a guest" do
      expect(described_class.new(nil, category).show?).to be(false)
    end
  end

  describe CategoryPolicy::Scope do
    let!(:categories) { create_list(:category, 2) }

    def resolve(user)
      described_class.new(user, Category.all).resolve
    end

    it "returns all categories for a vendor" do
      expect(resolve(vendor)).to match_array(categories)
    end

    it "returns all categories for a customer" do
      expect(resolve(customer)).to match_array(categories)
    end

    it "returns none for a guest" do
      expect(resolve(nil)).to be_empty
    end
  end
end
