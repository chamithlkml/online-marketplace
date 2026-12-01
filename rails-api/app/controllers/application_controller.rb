class ApplicationController < ActionController::API
  include ActionController::Cookies
  include ApiErrorHandling
  include Pundit::Authorization
  include Pagy::Method
  include RansackDataHandler
  include ActionController::MimeResponds

  after_action :verify_pundit_authorization, unless: :devise_controller?
  respond_to :json

  def pundit_user
    current_vendor || current_customer
  end

  private

  def verify_pundit_authorization
    if action_name == "index"
      verify_policy_scoped
    else
      verify_authorized
    end
  end
end
