require "rails_helper"

RSpec.describe "Categories API", type: :request do
  let(:vendor) { create(:vendor) }
  let(:customer) { create(:customer) }
  let!(:parent) { create(:category, name: "Clothing") }
  let!(:child) { create(:category, name: "Shirts", category: parent) }
  let!(:other) { create(:category, name: "Books") }

  def names
    response.parsed_body[:data].map { |category| category[:name] }
  end

  describe "GET /api/v1/categories" do
    context "as a vendor" do
      before { sign_in vendor }

      it "lists all categories with pagination" do
        get "/api/v1/categories", as: :json
        expect(response).to have_http_status(:ok)
        expect(response.parsed_body[:pagy]).to include(:page, :count)
        expect(names).to contain_exactly("Clothing", "Shirts", "Books")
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

      it "returns 400 for an invalid page limit" do
        get "/api/v1/categories", params: { page: { limit: -1 } }
        expect(response).to have_http_status(:bad_request)
        expect(response.parsed_body[:errors]).to be_present
      end
    end

    context "as a customer" do
      before { sign_in customer }

      it "lists all categories" do
        get "/api/v1/categories", as: :json
        expect(response).to have_http_status(:ok)
        expect(names).to contain_exactly("Clothing", "Shirts", "Books")
      end

      it "filters by name" do
        get "/api/v1/categories", params: { q: { name_i_cont: "shir" } }
        expect(response).to have_http_status(:ok)
        expect(names).to eq([ "Shirts" ])
      end
    end

    it "returns 401 when nobody is signed in" do
      get "/api/v1/categories", as: :json
      expect(response).to have_http_status(:unauthorized)
      expect(response.parsed_body[:errors]).to eq([ "You need to sign in or sign up before continuing." ])
    end
  end

  describe "GET /api/v1/categories/:id" do
    it "shows the category to a vendor" do
      sign_in vendor
      get "/api/v1/categories/#{child.id}", as: :json
      expect(response).to have_http_status(:ok)
      expect(response.parsed_body).to include(name: "Shirts", slug: child.slug, category_id: parent.id)
    end

    it "shows the category to a customer" do
      sign_in customer
      get "/api/v1/categories/#{child.id}", as: :json
      expect(response).to have_http_status(:ok)
      expect(response.parsed_body[:name]).to eq("Shirts")
    end

    it "returns 404 for an unknown id" do
      sign_in vendor
      get "/api/v1/categories/0", as: :json
      expect(response).to have_http_status(:not_found)
    end

    it "returns 404 for a soft-deleted category" do
      sign_in vendor
      other.destroy
      get "/api/v1/categories/#{other.id}", as: :json
      expect(response).to have_http_status(:not_found)
    end

    it "returns 401 when nobody is signed in" do
      get "/api/v1/categories/#{child.id}", as: :json
      expect(response).to have_http_status(:unauthorized)
    end
  end
end
