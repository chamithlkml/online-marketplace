class ApplicationController < ActionController::API
  include ApiErrorHandling
  include Pundit::Authorization
  include Pagy::Method
  include RansackDataHandler
  after_action :verify_authorized, unless: :devise_controller?

  def pundit_user
    current_vendor
  end
end
