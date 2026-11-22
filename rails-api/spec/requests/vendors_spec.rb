require "rails_helper"

RSpec.describe "POST /api/v1/vendors", type: :request do
  let(:vendor) { create(:vendor) }
  let(:password) { Faker::Internet.password(min_length: 8) }
  let(:valid_params) do
    {
      vendor: {
        first_name: Faker::Name.first_name,
        last_name: Faker::Name.last_name,
        email: Faker::Internet.email,
        password: password,
        password_confirmation: password
      }
    }
  end
  
  def build_params(overrides = {})
    valid_params.deep_merge(overrides)
  end
  
  def sign_in_via_api
    post "/api/v1/vendors/sign_in", params: { vendor: { email: vendor.email, password: '1q2w3e4r5t' } }, as: :json
    expect(response).to have_http_status(:ok)

  end

  it "creates a vendor" do
    post "/api/v1/vendors", params: valid_params, as: :json
    expect(response).to have_http_status(:created)
    expect(response.parsed_body[:id]).to be_present
  end

  it "persists the vendor" do
    expect {
      post "/api/v1/vendors", params: valid_params, as: :json
    }.to change(Vendor, :count).by(1)
  end

  it "Returns an error message when required param is missing" do
    required_params = [ :first_name, :last_name, :email, :password ]
    required_params.each do |req_param|
      post "/api/v1/vendors", params: build_params({ vendor: { req_param => nil } }), as: :json
      expect(response).to have_http_status(:unprocessable_content)
      expect(response.parsed_body[:errors]).to be_present
    end
  end

  it "returns an error message when password confirmation does not match" do
    post "/api/v1/vendors", params: build_params({ vendor: { password_confirmation: 'somethingelse' } }), as: :json
    expect(response).to have_http_status(:unprocessable_content)
    expect(response.parsed_body[:errors]).to include("Password confirmation doesn't match")
  end

  it "signs out with a valid cookie and revokes the token" do
    sign_in_via_api
    get "/api/v1/vendors/me", as: :json
    expect(response).to have_http_status(:ok)
    expect { delete "/api/v1/vendors/sign_out", as: :json }.to change { vendor.reload.jti }
    expect(response).to have_http_status(:ok)
    get "/api/v1/vendors/me", as: :json
    expect(response).to have_http_status(:unauthorized)
  end
end
