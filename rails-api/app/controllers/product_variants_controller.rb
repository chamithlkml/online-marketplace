class ProductVariantsController < VendorApplicationController
  def create
    @product = current_vendor.products.find(params.expect(:product_id))
    @product_variant = @product.product_variants.build(product_variant_params)
    authorize @product_variant
    @product_variant.save!

    render json: ProductVariantResource.new(@product_variant).serialize, status: :created
  end

  def index
    @product = current_vendor.products.find(params.expect(:product_id))
    @product_variants = policy_scope(@product.product_variants)
    @q = @product_variants.ransack(params[:q], auth_object: set_ransack_auth_object)
    @q.sorts = "id desc" if @q.sorts.empty?

    @pagy, @product_variants = pagy(:offset, @q.result(distinct: true))

    render json: {
      pagy: pagy_hash(@pagy),
      data: ProductVariantResource.new(@product_variants).serializable_hash
    }, status: :ok
  end

  def show
    @product_variant = current_vendor.product_variants.find(params.expect(:id))
    authorize @product_variant

    render json: ProductVariantResource.new(@product_variant).serialize, status: :ok
  end

  def update
    @product_variant = current_vendor.product_variants.find(params.expect(:id))
    authorize @product_variant

    @product_variant.update!(product_variant_params)

    render json: ProductVariantResource.new(@product_variant).serialize, status: :ok
  end

  def destroy
    @product_variant = current_vendor.product_variants.find(params.expect(:id))
    authorize @product_variant

    @product_variant.destroy!

    head :no_content
  end

  private

  def product_variant_params
    params.expect(product_variant: [ :sku, :name, :price_cents, :stock_quantity ])
  end

  def set_ransack_auth_object
    vendor_signed_in? ? :vendor : nil
  end
end
