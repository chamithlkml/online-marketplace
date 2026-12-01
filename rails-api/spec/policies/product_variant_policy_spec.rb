require "rails_helper"

RSpec.describe ProductVariantPolicy::Scope do
  let(:vendor) { create(:vendor) }
  let(:other_vendor) { create(:vendor) }
  let(:own_shop) { create(:shop, vendor: vendor, status: :active) }
  let(:other_shop) { create(:shop, vendor: other_vendor, status: :active) }
  let(:pending_shop) { create(:shop, vendor: other_vendor, status: :pending) }

  let!(:own_variant) { create(:product_variant, product: create(:product, shop: own_shop)) }
  let!(:other_active) { create(:product_variant, product: create(:product, shop: other_shop, status: :active)) }
  let!(:other_draft) { create(:product_variant, product: create(:product, shop: other_shop, status: :draft)) }
  let!(:in_pending_shop) { create(:product_variant, product: create(:product, shop: pending_shop, status: :active)) }

  def resolve(user)
    described_class.new(user, ProductVariant.all).resolve
  end

  it "returns only the vendor's own variants" do
    expect(resolve(vendor)).to contain_exactly(own_variant)
  end

  it "returns variants of active products in active shops for a customer" do
    expect(resolve(create(:customer))).to contain_exactly(own_variant, other_active)
  end

  it "returns nothing for a guest" do
    expect(resolve(nil)).to be_empty
  end
end
