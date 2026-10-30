require "rails_helper"

RSpec.describe "POST /api/v1/shops", type: :request do
  login_vendor

  let(:vendor) { create(:vendor) }
  let(:shop) { create(:shop) }
  let(:valid_params) do
    {
      shop: {
        name: Faker::Name.name
      }
    }
  end
  def build_params(overrides)
    valid_params.deep_merge(overrides)
  end
  it "creates a shop" do
    post "/api/v1/shops", params: valid_params, as: :json
    expect(response).to have_http_status(:created)
    expect(response.parsed_body[:id]).to be_present
  end

  it "returns an error message when name is absent" do
    post "/api/v1/shops", params: build_params({ shop: { name: nil } }), as: :json
    expect(response).to have_http_status(:unprocessable_entity)
    expect(response.parsed_body[:errors]).to be_present
    expect(response.parsed_body[:errors]).to include("Name can't be blank")
  end

  it "returns Name has already been taken for duplicate name requests" do
    post "/api/v1/shops", params: build_params({ shop: { name: shop.name } }), as: :json
    expect(response).to have_http_status(:unprocessable_entity)
    expect(response.parsed_body[:errors]).to be_present
    expect(response.parsed_body[:errors]).to include("Name has already been taken")
  end
end
