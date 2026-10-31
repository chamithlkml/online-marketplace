class ShopsController < ApplicationController
  respond_to :json
  before_action :authenticate_vendor!

  def create
    @shop = current_vendor.shops.build(shop_params)
    authorize @shop
    @shop.save!
    render json: ShopResource.new(@shop).serialize, status: 201
  end

  def index
    @q = current_vendor.shops.includes(:vendor).ransack(params[:q], auth_object: set_ransack_auth_object)
    @pagy, @shops = pagy(:offset, @q.result)
    authorize @shops

    render json: {
      pagy: pagy_hash(@pagy),
      data: ShopResource.new(@shops).serializable_hash
    }, status: :ok
  end

  private

  def shop_params
    params.expect(shop: [ :name ])
  end

  def set_ransack_auth_object
    vendor_signed_in? ? :vendor : nil
  end
end
