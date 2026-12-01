# frozen_string_literal: true

class Auth::RegistrationsController < Devise::RegistrationsController
  include JwtCookieAuth

  before_action :configure_sign_up_params, only: [ :create ]

  protected

  def sign_up(resource_name, resource)
    sign_in(resource_name, resource, store: false)
  end

  def respond_with(resource, _opts = {})
    if resource.persisted?
      clear_auth_cookie
      set_auth_cookie

      render json: serialize_resource(resource), status: :created
    else
      render json: {
        errors: "User couldn't be created successfully. #{resource.errors.full_messages.to_sentence}"
      }, status: :unprocessable_content
    end
  end

  # If you have extra params to permit, append them to the sanitizer.
  def configure_sign_up_params
    devise_parameter_sanitizer.permit(:sign_up, keys: [ :first_name, :last_name ])
  end
end
