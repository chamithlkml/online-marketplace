require "rails_helper"

RSpec.describe ProductPolicy do
  let(:vendor) { create(:vendor) }
  let(:other_vendor) { create(:vendor) }
  let(:own_shop) { create(:shop, vendor: vendor, status: :active) }
  let(:other_shop) { create(:shop, vendor: other_vendor, status: :active) }

  describe "permissions" do
    let(:own_product) { create(:product, shop: own_shop) }
    let(:other_product) { create(:product, shop: other_shop) }

    %i[create? show? update? destroy?].each do |action|
      it "allows #{action} for the owner vendor" do
        expect(described_class.new(vendor, own_product).public_send(action)).to be(true)
      end

      it "denies #{action} for another vendor" do
        expect(described_class.new(vendor, other_product).public_send(action)).to be(false)
      end
    end
  end

  describe ProductPolicy::Scope do
    let(:pending_shop) { create(:shop, vendor: other_vendor, status: :pending) }

    let!(:own_product) { create(:product, shop: own_shop) }
    let!(:other_active) { create(:product, shop: other_shop, status: :active) }
    let!(:other_draft) { create(:product, shop: other_shop, status: :draft) }
    let!(:in_pending_shop) { create(:product, shop: pending_shop, status: :active) }

    def resolve(user)
      described_class.new(user, Product.all).resolve
    end

    it "returns only the vendor's own products" do
      expect(resolve(vendor)).to contain_exactly(own_product)
    end

    it "returns active products in active shops for a customer" do
      expect(resolve(create(:customer))).to contain_exactly(own_product, other_active)
    end

    it "returns nothing for a guest" do
      expect(resolve(nil)).to be_empty
    end
  end
end
