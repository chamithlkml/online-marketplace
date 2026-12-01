require "rails_helper"

RSpec.describe "GET /api/v1/categories", type: :request do
  let(:vendor) { create(:vendor) }
  let!(:parent) { create(:category, name: "Clothing") }
  let!(:child) { create(:category, name: "Shirts", category: parent) }
  let!(:other) { create(:category, name: "Books") }

  before do
    sign_in vendor
  end

  def names
    response.parsed_body[:data].map { |category| category[:name] }
  end

  it "lists all categories with pagination" do
    get "/api/v1/categories", as: :json
    expect(response).to have_http_status(:ok)
    expect(response.parsed_body[:pagy]).to include(:page, :count)
    expect(names).to contain_exactly("Clothing", "Shirts", "Books")
  end

  it "returns 401 when the vendor is signed out" do
    sign_out vendor
    get "/api/v1/categories", as: :json
    expect(response).to have_http_status(:unauthorized)
  end

  it "filters by name" do
    get "/api/v1/categories", params: { q: { name_i_cont: "shir" } }
    expect(response).to have_http_status(:ok)
    expect(names).to eq([ "Shirts" ])
  end

  it "filters through the parent category association" do
    get "/api/v1/categories", params: { q: { category_name_eq: "Clothing" } }
    expect(response).to have_http_status(:ok)
    expect(names).to eq([ "Shirts" ])
  end

  it "does not list soft-deleted categories" do
    other.destroy
    get "/api/v1/categories", as: :json
    expect(names).to contain_exactly("Clothing", "Shirts")
  end
end
