# frozen_string_literal: true

class Vendors::SessionsController < Devise::SessionsController
  # before_action :configure_sign_in_params, only: [ :create ]

  private

  def respond_with(resource, _opt = {})
    cookies.delete :auth_token
    token = request.env["warden-jwt_auth.token"]

    cookies.encrypted[:auth_token] = {
      value: token,
      expires: 1.day.from_now,
      httponly: true,
      secure: Rails.env.production?,
      same_site: :strict
    }

    render json: VendorResource.new(resource).serialize, status: :ok
  end

  def respond_to_on_destroy(non_navigational_status: :no_content)
    cookies.delete :auth_token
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
  
  private

  def all_signed_out?
    Devise.mappings.keys.none? { |scope| warden.authenticate(scope: scope) }
  end
end
