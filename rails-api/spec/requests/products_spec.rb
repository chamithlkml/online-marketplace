require 'rails_helper'

RSpec.describe "Products API", type: :request do
  let(:vendor) { create(:vendor) }
  let(:shop) { create(:shop, vendor: vendor) }
  let(:category) { create(:category) }
  before do
    sign_in vendor
  end
  let(:valid_params) do
    {
      product: {
        category_id: category.id,
        title: Faker::Name.name
      }
    }
  end
  def build_params(overrides = {})
    valid_params.deep_merge(overrides)
  end

  it 'creates a product using POST /api/v1/shops/{id}/products' do
    post "/api/v1/shops/#{shop.id}/products", params: valid_params, as: :json
    expect(response).to have_http_status(:created)
    expect(response.parsed_body[:id]).to be_present
  end

  it 'returns an error message when category_id is missing' do
    post "/api/v1/shops/#{shop.id}/products", params: build_params({ product: { category_id: nil } }), as: :json
    expect(response).to have_http_status(422)
    expect(response.parsed_body[:errors]).to be_present
    expect(response.parsed_body[:errors]).to include("Category must exist")
  end

  it 'returns 422 (not 404) when category_id does not exist' do
    post "/api/v1/shops/#{shop.id}/products", params: build_params({ product: { category_id: 0 } }), as: :json
    expect(response).to have_http_status(422)
    expect(response.parsed_body[:errors]).to include("Category must exist")
  end

  it 'returns an error message when title is absent' do
    post "/api/v1/shops/#{shop.id}/products", params: build_params({ product: { title: nil } }), as: :json
    expect(response).to have_http_status(422)
    expect(response.parsed_body[:errors]).to include("Title can't be blank")
  end

  it 'returns Title has already been taken for duplicate title in the same shop' do
    product = create(:product, shop: shop, category: category)
    post "/api/v1/shops/#{shop.id}/products", params: build_params({ product: { title: product.title } }), as: :json
    expect(response).to have_http_status(422)
    expect(response.parsed_body[:errors]).to include("Title has already been taken")
  end

  it "lists the shop's products using GET /api/v1/shops/{id}/products" do
    product = create(:product, shop: shop, category: category)
    get "/api/v1/shops/#{shop.id}/products", as: :json
    expect(response).to have_http_status(:ok)
    expect(response.parsed_body[:pagy]).to be_present
    expect(response.parsed_body[:data]).to include(a_hash_including("id" => product.id))
  end

  it "does not list products of another vendor's shop" do
    other_shop = create(:shop)
    get "/api/v1/shops/#{other_shop.id}/products", as: :json
    expect(response).to have_http_status(:not_found)
  end

  it 'shows the product using GET /api/v1/products/{id}' do
    product = create(:product, shop: shop, category: category)
    get "/api/v1/products/#{product.id}", as: :json
    expect(response).to have_http_status(:ok)
    expect(response.parsed_body[:id]).to eq(product.id)
    expect(response.parsed_body[:shop_name]).to eq(shop.name)
    expect(response.parsed_body[:category_name]).to eq(category.name)
  end

  it "does not show another vendor's product" do
    product = create(:product)
    get "/api/v1/products/#{product.id}", as: :json
    expect(response).to have_http_status(:not_found)
  end

  it 'updates product attributes using PUT /api/v1/products/{id}' do
    product = create(:product, shop: shop, category: category, title: 'Test 1', status: :draft)
    put "/api/v1/products/#{product.id}", params: { product: { title: 'Test 2', status: 'active' } }, as: :json
    expect(response).to have_http_status(:ok)
    expect(response.parsed_body[:title]).to eq('Test 2')
    expect(response.parsed_body[:status]).to eq('active')
  end

  it 'returns an error message when updating with an unknown status' do
    product = create(:product, shop: shop, category: category)
    put "/api/v1/products/#{product.id}", params: { product: { status: 'modified' } }, as: :json
    expect(response).to have_http_status(422)
    expect(response.parsed_body[:errors]).to include('Status is not included in the list')
  end

  it 'destroys the product using DELETE /api/v1/products/{id}' do
    product = create(:product, shop: shop, category: category)
    expect do
      delete "/api/v1/products/#{product.id}", as: :json
    end.to change(Product, :count).by(-1)
    expect(response).to have_http_status(204)
  end

  it 'does not destroy a product whose variant has order items' do
    product = create(:product, shop: shop, category: category)
    variant = create(:product_variant, product: product)
    create(:order_item, product_variant: variant)
    expect do
      delete "/api/v1/products/#{product.id}", as: :json
    end.not_to change(Product, :count)
    expect(response).to have_http_status(422)
    expect(response.parsed_body[:errors]).to include("Cannot delete record because dependent order items exist")
    expect(variant.reload).to be_present
  end

  it "does not destroy another vendor's product" do
    product = create(:product)
    expect do
      delete "/api/v1/products/#{product.id}", as: :json
    end.not_to change(Product, :count)
    expect(response).to have_http_status(:not_found)
  end
end
