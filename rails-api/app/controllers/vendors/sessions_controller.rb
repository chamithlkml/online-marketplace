# frozen_string_literal: true

class Vendors::SessionsController < Devise::SessionsController
  respond_to :json
  # before_action :configure_sign_in_params, only: [ :create ]

  private

  def respond_with(resource, _opt = {})
    render json: {
      status: {
        code: 200, message: "Logged in successfully.",
        data: {
          vendor: VendorSerializer.new(resource).serializable_hash[:data][:attributes]
        }
      }
    }, status: :ok
  end

  def respond_to_on_destroy(non_navigational_status: :no_content)
    if non_navigational_status == :no_content
      render json: {
        status: 200,
        message: "Logged out successfully."
      }, status: :ok
    else
      render json: {
        status: 401,
        message: "Couldn't find an active session."
      }, status: :unauthorized
    end
  end

  # GET /resource/sign_in
  # def new
  #   super
  # end

  # POST /resource/sign_in
  # def create
  #   super
  # end

  # DELETE /resource/sign_out
  # def destroy
  #   super
  # end

  protected

  # If you have extra params to permit, append them to the sanitizer.
  # def configure_sign_in_params
  #   devise_parameter_sanitizer.permit(:sign_in, keys: [ :first_name, :last_name ])
  # end
end
