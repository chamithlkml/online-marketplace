require 'rails_helper'

RSpec.describe "Product Variants API", type: :request do
  let(:vendor) { create(:vendor) }
  let(:shop) { create(:shop, vendor: vendor) }
  let(:product) { create(:product, shop: shop) }
  before do
    sign_in vendor
  end
  let(:valid_params) do
    {
      product_variant: {
        sku: 'SKU-RED-M',
        name: 'Red / M',
        price_cents: 25_00,
        stock_quantity: 10
      }
    }
  end
  def build_params(overrides = {})
    valid_params.deep_merge(overrides)
  end

  it 'creates a variant using POST /api/v1/products/{id}/product_variants' do
    post "/api/v1/products/#{product.id}/product_variants", params: valid_params, as: :json
    expect(response).to have_http_status(:created)
    expect(response.parsed_body[:id]).to be_present
    expect(response.parsed_body[:product_id]).to eq(product.id)
    expect(response.parsed_body[:sku]).to eq('SKU-RED-M')
  end

  it 'returns 401 when the vendor is signed out' do
    sign_out vendor
    post "/api/v1/products/#{product.id}/product_variants", params: valid_params, as: :json
    expect(response).to have_http_status(:unauthorized)
  end

  it 'returns an error message when sku is absent' do
    post "/api/v1/products/#{product.id}/product_variants", params: build_params({ product_variant: { sku: nil } }), as: :json
    expect(response).to have_http_status(422)
    expect(response.parsed_body[:errors]).to include("Sku can't be blank")
  end

  it 'returns an error message when stock_quantity is negative' do
    post "/api/v1/products/#{product.id}/product_variants", params: build_params({ product_variant: { stock_quantity: -1 } }), as: :json
    expect(response).to have_http_status(422)
    expect(response.parsed_body[:errors]).to include("Stock quantity must be greater than or equal to 0")
  end

  it 'returns Name has already been taken for a duplicate name in the same product' do
    variant = create(:product_variant, product: product)
    post "/api/v1/products/#{product.id}/product_variants", params: build_params({ product_variant: { name: variant.name } }), as: :json
    expect(response).to have_http_status(422)
    expect(response.parsed_body[:errors]).to include("Name has already been taken")
  end

  it "does not create a variant for another vendor's product" do
    other_product = create(:product)
    expect do
      post "/api/v1/products/#{other_product.id}/product_variants", params: valid_params, as: :json
    end.not_to change(ProductVariant, :count)
    expect(response).to have_http_status(:not_found)
  end

  it "lists the product's variants using GET /api/v1/products/{id}/product_variants" do
    variant = create(:product_variant, product: product)
    get "/api/v1/products/#{product.id}/product_variants", as: :json
    expect(response).to have_http_status(:ok)
    expect(response.parsed_body[:pagy]).to be_present
    expect(response.parsed_body[:data]).to include(a_hash_including("id" => variant.id))
  end

  it 'filters variants by name' do
    red = create(:product_variant, product: product, name: 'Red / M')
    blue = create(:product_variant, product: product, name: 'Blue / M')
    get "/api/v1/products/#{product.id}/product_variants", params: { q: { name_cont: 'red' } }
    expect(response).to have_http_status(:ok)
    ids = response.parsed_body[:data].map { |v| v[:id] }
    expect(ids).to include(red.id)
    expect(ids).not_to include(blue.id)
  end

  it 'paginates variants' do
    create_list(:product_variant, 3, product: product)
    get "/api/v1/products/#{product.id}/product_variants", params: { page: { page: 2, limit: 2 } }
    expect(response).to have_http_status(:ok)
    expect(response.parsed_body[:data].size).to eq(1)
    expect(response.parsed_body[:pagy][:count]).to eq(3)
    expect(response.parsed_body[:pagy][:page]).to eq(2)
  end

  it "does not list variants of another vendor's product" do
    other_product = create(:product)
    get "/api/v1/products/#{other_product.id}/product_variants", as: :json
    expect(response).to have_http_status(:not_found)
  end

  it 'shows the variant using GET /api/v1/product_variants/{id}' do
    variant = create(:product_variant, product: product)
    get "/api/v1/product_variants/#{variant.id}", as: :json
    expect(response).to have_http_status(:ok)
    expect(response.parsed_body[:id]).to eq(variant.id)
  end

  it "does not show another vendor's variant" do
    variant = create(:product_variant)
    get "/api/v1/product_variants/#{variant.id}", as: :json
    expect(response).to have_http_status(:not_found)
  end

  it 'returns 404 for a variant that does not exist' do
    get "/api/v1/product_variants/0", as: :json
    expect(response).to have_http_status(:not_found)
  end

  it 'updates variant attributes using PUT /api/v1/product_variants/{id}' do
    variant = create(:product_variant, product: product, price_cents: 10_00)
    put "/api/v1/product_variants/#{variant.id}", params: { product_variant: { price_cents: 12_00, stock_quantity: 5 } }, as: :json
    expect(response).to have_http_status(:ok)
    expect(response.parsed_body[:price_cents]).to eq(12_00)
    expect(response.parsed_body[:stock_quantity]).to eq(5)
  end

  it 'returns an error message when updating with a blank name' do
    variant = create(:product_variant, product: product)
    put "/api/v1/product_variants/#{variant.id}", params: { product_variant: { name: '' } }, as: :json
    expect(response).to have_http_status(422)
    expect(response.parsed_body[:errors]).to include("Name can't be blank")
  end

  it "does not update another vendor's variant" do
    variant = create(:product_variant)
    put "/api/v1/product_variants/#{variant.id}", params: { product_variant: { name: 'Hacked' } }, as: :json
    expect(response).to have_http_status(:not_found)
    expect(variant.reload.name).not_to eq('Hacked')
  end

  it 'destroys the variant using DELETE /api/v1/product_variants/{id}' do
    variant = create(:product_variant, product: product)
    expect do
      delete "/api/v1/product_variants/#{variant.id}", as: :json
    end.to change(ProductVariant, :count).by(-1)
    expect(response).to have_http_status(204)
  end

  it "does not destroy another vendor's variant" do
    variant = create(:product_variant)
    expect do
      delete "/api/v1/product_variants/#{variant.id}", as: :json
    end.not_to change(ProductVariant, :count)
    expect(response).to have_http_status(:not_found)
  end
end
