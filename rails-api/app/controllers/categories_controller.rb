class CategoriesController < ApplicationController
  before_action :authenticate_vendor_or_customer!

  def index
    @q = policy_scope(Category).includes(:category).ransack(params[:q], auth_object: set_ransack_auth_object)
    @pagy, @categories = pagy(:offset, @q.result)

    render json: {
      pagy: pagy_hash(@pagy),
      data: CategoryResource.new(@categories).serializable_hash
    }, status: :ok
  end

  def show
    @category = Category.find(params.expect(:id))
    authorize @category

    render json: CategoryResource.new(@category).serialize, status: :ok
  end

  private

  def authenticate_vendor_or_customer!
    return if vendor_signed_in? || customer_signed_in?

    render json: { errors: [ "You need to sign in or sign up before continuing." ] }, status: :unauthorized
  end

  def set_ransack_auth_object
    if vendor_signed_in?
      :vendor
    elsif customer_signed_in?
      :customer
    end
  end
end
