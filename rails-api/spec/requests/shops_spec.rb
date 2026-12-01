require "rails_helper"

RSpec.describe "POST /api/v1/shops", type: :request do
  let(:vendor) { create(:vendor) }
  before do
    sign_in vendor
  end
  let(:valid_params) do
    {
      shop: {
        name: Faker::Name.name
      }
    }
  end
  def build_params(overrides = {})
    valid_params.deep_merge(overrides)
  end
  it "creates a shop" do
    post "/api/v1/shops", params: valid_params, as: :json
    expect(response).to have_http_status(:created)
    expect(response.parsed_body[:id]).to be_present
  end

  it "returns an error message when name is absent" do
    post "/api/v1/shops", params: build_params({ shop: { name: nil } }), as: :json
    expect(response).to have_http_status(422)
    expect(response.parsed_body[:errors]).to be_present
    expect(response.parsed_body[:errors]).to include("Name can't be blank")
  end

  it "returns Name has already been taken for duplicate name requests" do
    shop = create(:shop, vendor: vendor)
    post "/api/v1/shops", params: build_params({ shop: { name: shop.name } }), as: :json
    expect(response).to have_http_status(422)
    expect(response.parsed_body[:errors]).to be_present
    expect(response.parsed_body[:errors]).to include("Name has already been taken")
  end

  it "lists the vendor's shop" do
    shop = create(:shop, vendor: vendor)
    get "/api/v1/shops", as: :json
    expect(response).to have_http_status(200)
    expect(response.parsed_body[:data]).to include(a_hash_including("id" => shop.id))
  end

  it "shows the shop by id" do
    shop = create(:shop, vendor: vendor)

    get "/api/v1/shops/#{shop.id}", as: :json
    expect(response).to have_http_status(200)
    expect(response.parsed_body[:id]).to eq(shop.id)
  end

  it "updates shop attributes" do
    shop = create(:shop, vendor: vendor, name: 'Test 1')
    expect(shop.name).to eq('Test 1')
    expect(shop.status).to eq('pending')
    update_params = {
      shop: {
        name: 'Test 2',
        status: 'active'
      }
    }
    put "/api/v1/shops/#{shop.id}", params: update_params, as: :json
    expect(response).to have_http_status(200)
    expect(response.parsed_body[:name]).to eq('Test 2')
    expect(response.parsed_body[:status]).to eq('active')
  end

  it "returns 422 when updating with an unknown status" do
    shop = create(:shop, vendor: vendor)
    put "/api/v1/shops/#{shop.id}", params: { shop: { status: 'bogus' } }, as: :json
    expect(response).to have_http_status(422)
    expect(response.parsed_body[:errors]).to include('Status is not included in the list')
    expect(shop.reload.status).to eq('pending')
  end

  it "destroys the shop by id" do
    shop = create(:shop, vendor: vendor)

    delete "/api/v1/shops/#{shop.id}", as: :json
    expect(response).to have_http_status(204)
  end

  it "returns vendor shops" do
    shop = create(:shop, vendor: vendor)

    get "/api/v1/shops", as: :json
    expect(response).to have_http_status(:ok)
    expect(response.parsed_body[:data]).not_to be_empty
    expect(response.parsed_body[:data].first[:id]).to eq(shop.id)
  end

  it "returns vendor shop" do
    shop = create(:shop, vendor: vendor)
    get "/api/v1/shops/#{shop.id}", as: :json
    expect(response).to have_http_status(:ok)
    expect(response.parsed_body[:id]).to eq(shop.id)
  end

  it "updates shop" do
    shop = create(:shop, vendor: vendor, name: "Test Shop")
    get "/api/v1/shops/#{shop.id}", as: :json
    expect(response).to have_http_status(:ok)
    expect(response.parsed_body[:name]).to eq("Test Shop")
    sign_in vendor
    put "/api/v1/shops/#{shop.id}", params: { shop: { name: "Changed Name" } }, as: :json
    expect(response).to have_http_status(:ok)
    sign_in vendor
    expect(response).to have_http_status(:ok)
    expect(response.parsed_body[:name]).to eq("Changed Name")
  end

  it "destroys shop" do
    shop = create(:shop, vendor: vendor)
    expect do
      delete "/api/v1/shops/#{shop.id}", as: :json
    end.to change(Shop, :count).by(-1)
  end
end
