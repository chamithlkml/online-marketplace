# frozen_string_literal: true

class Auth::SessionsController < Devise::SessionsController
  include JwtCookieAuth

  private

  def respond_with(resource, _opt = {})
    clear_auth_cookie
    set_auth_cookie

    render json: serialize_resource(resource), status: :ok
  end

  def respond_to_on_destroy(non_navigational_status: :no_content)
    clear_auth_cookie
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

  def all_signed_out?
    Devise.mappings.keys.none? { |scope| warden.authenticate(scope: scope) }
  end
end
