class CategoriesController < VendorApplicationController
  def index
    @q = Category.includes(:category).ransack(params[:q], auth_object: set_ransack_auth_object)
    @pagy, @categories = pagy(:offset, @q.result)
    authorize @categories

    render json: {
      pagy: pagy_hash(@pagy),
      data: CategoryResource.new(@categories).serializable_hash
    }, status: :ok
  end

  private

  def set_ransack_auth_object
    vendor_signed_in? ? :vendor : nil
  end
end
