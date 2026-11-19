class ApplicationController < ActionController::API
  include ActionController::Cookies
  include ApiErrorHandling
  include Pundit::Authorization
  include Pagy::Method
  include RansackDataHandler
  include ActionController::MimeResponds

  after_action :verify_authorized, unless: :devise_controller?
  respond_to :json
end
