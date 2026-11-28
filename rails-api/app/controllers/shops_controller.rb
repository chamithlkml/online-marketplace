class ShopsController < VendorApplicationController
  def create
    @shop = current_vendor.shops.build(shop_params)
    authorize @shop
    @shop.save!
    render json: ShopResource.new(@shop).serialize, status: :created
  end

  def index
    @shops = policy_scope(Shop)
    @q = @shops.ransack(params[:q], auth_object: set_ransack_auth_object)
    @q.sorts = "id desc" if @q.sorts.empty?
    @pagy, @shops = pagy(:offset, @q.result)

    render json: {
      pagy: pagy_hash(@pagy),
      data: ShopResource.new(@shops).serializable_hash
    }, status: :ok
  end

  def show
    @shop = current_vendor.shops.find(params[:id])
    authorize @shop

    render json: ShopResource.new(@shop).serialize, status: :ok
  end

  def update
    @shop = current_vendor.shops.find(params[:id])
    authorize @shop

    @shop.update!(shop_update_params)

    render json: ShopResource.new(@shop).serialize, status: :ok
  end

  def destroy
    @shop = current_vendor.shops.find(params[:id])
    authorize @shop
    @shop.destroy!

    head :no_content
  end

  private

  def shop_update_params
    params.expect(shop: [ :name, :status ])
  end

  def shop_params
    params.expect(shop: [ :name ])
  end

  def set_ransack_auth_object
    vendor_signed_in? ? :vendor : nil
  end
end
