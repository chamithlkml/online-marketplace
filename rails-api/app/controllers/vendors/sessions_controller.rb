# frozen_string_literal: true

class Vendors::SessionsController < Devise::SessionsController
  respond_to :json
  # before_action :configure_sign_in_params, only: [ :create ]

  private

  def respond_with(resource, _opt = {})
    @token = request.env["warden-jwt_auth.token"]

    render json: {
      status: {
        code: 200, message: "Logged in successfully.",
        token: @token,
        data: {
          vendor: VendorSerializer.new(resource).serializable_hash[:data][:attributes]
        }
      }
    }, status: :ok
  end

  def respond_to_on_destroy
    if request.headers["Authorization"].present?
      jwt_payload = JWT.decode(request.headers["Authorization"].split.last,
                               Rails.application.credentials.devise_jwt_secret_key!).first

      current_vendor = Vendor.find(jwt_payload["sub"])
    end

    if current_vendor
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
