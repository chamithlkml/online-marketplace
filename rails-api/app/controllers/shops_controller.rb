class ShopsController < ApplicationController
  respond_to :json
  before_action :authenticate_vendor!

  def create
    @shop = current_vendor.shops.build(shop_params)
    authorize @shop
    @shop.save!
    render json: ShopResource.new(@shop).serialize, status: 201
  end

  private

  def shop_params
    params.expect(shop: [ :name ])
  end
end
