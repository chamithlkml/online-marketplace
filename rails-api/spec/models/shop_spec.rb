require 'rails_helper'

RSpec.describe Shop, type: :model do
  let(:vendor) { create(:vendor) }
  let(:customer) { create(:customer) }
  let(:category) { create(:category) }
  let(:active_shop) { create(:shop, status: :active) }

  def build_shop(overrides = {})
    build(:shop, { vendor: vendor, name: 'Shop A' }.merge(overrides))
  end

  describe 'validations' do
    it 'is valid with valid attributes' do
      expect(build_shop).to be_valid
    end

    it 'is invalid without a name' do
      shop = build_shop(name: nil)
      expect(shop).not_to be_valid
      expect(shop.errors.details[:name]).to include(error: :blank)
    end

    it 'is invalid without a vendor' do
      shop = build_shop(vendor: nil)
      expect(shop).not_to be_valid
      expect(shop.errors.details[:vendor]).to include(error: :blank)
    end

    it 'is invalid when name is taken' do
      expect(build_shop(name: active_shop.name)).not_to be_valid
    end

    it 'slug must be unique' do
      expect(build_shop(slug: active_shop.slug)).not_to be_valid
    end
  end

  describe 'status enum' do
    it 'maps statuses to fixed integer values' do
      expect(Shop.statuses).to eq('pending' => 0, 'active' => 1, 'disabled' => 2)
    end

    it 'provides predicate methods' do
      expect(active_shop).to be_active
      expect(active_shop).not_to be_pending
      expect(active_shop).not_to be_disabled
    end

    it 'provides scopes' do
      expect(Shop.active).to include(active_shop)
    end

    it 'is invalid with an unknown status' do
      shop = build_shop(status: :archived)
      expect(shop).not_to be_valid
      expect(shop.errors[:status]).to include('is not included in the list')
    end
  end

  describe 'associations' do
    it { should belong_to(:vendor) }

    it 'can have many products' do
      product1 = create(:product, shop: active_shop, category: category)
      product2 = create(:product, shop: active_shop, category: category)

      expect(active_shop.products).to include(product1, product2)
    end

    it 'destroys products when the shop is destroyed' do
      shop = create(:shop, vendor: vendor)
      create_list(:product, 2, shop: shop, category: category)

      expect { shop.destroy }.to change(Product, :count).by(-2)
    end

    it { should have_many(:reviews) }
  end

  describe 'reviews counter_cache' do
    it 'should increment reviews_count when a review added' do
      shop = create(:shop, vendor: vendor)
      create(:review, reviewable: shop, customer: customer)

      expect(shop.reload.reviews_count).to eq(1)
    end
  end
end
