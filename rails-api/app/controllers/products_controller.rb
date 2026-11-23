class ProductsController < VendorApplicationController
  def create
    @shop = current_vendor.shops.find(params.expect(:shop_id))
    @product = @shop.products.build(product_params)
    authorize @shop
    @product.save!

    render json: ProductResource.new(@product).serialize, status: :created
  end

  def index
    @shop = current_vendor.shops.find(params.expect(:shop_id))
    authorize @shop, :show?, policy_class: ShopPolicy
    @q = @shop.products.includes(:category).ransack(params[:q], auth_object: set_ransack_auth_object)
    @q.sorts = "id desc" if @q.sorts.empty?

    @pagy, @products = pagy(:offset, @q.result(distinct: true))

    render json: {
      pagy: pagy_hash(@pagy),
      data: ProductResource.new(@products).serializable_hash
    }, status: :ok
  end

  def show
    @product = current_vendor.products.find(params.expect(:id))
    authorize @product

    render json: ProductResource.new(@product).serialize, status: :created
  end

  def update
    @product = current_vendor.products.find(params.expect(:id))
    authorize @product, :show?

    @product.update!(product_update_params)

    render json: ProductResource.new(@product).serialize, status: :created
  end

  def destroy
    @product = current_vendor.products.find(params.expect(:id))
    authorize @product, :show?

    @product.destroy!

    head :no_content
  end

  private

  def product_params
    params.expect(product: [ :category_id, :title, :description ])
  end

  def product_update_params
    params.expect(product: [ :category_id, :title, :description, :status ])
  end

  def set_ransack_auth_object
    vendor_signed_in? ? :vendor : nil
  end
end
