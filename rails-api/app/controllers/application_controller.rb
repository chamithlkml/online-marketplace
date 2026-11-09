class ApplicationController < ActionController::API
  include ActionController::Cookies
  include ApiErrorHandling
  include Pundit::Authorization
  include Pagy::Method
  include RansackDataHandler
  include ActionController::MimeResponds

  before_action :authenticate_vendor!, unless: :devise_controller?
  after_action :verify_authorized, unless: :devise_controller?
  respond_to :json

  def pundit_user
    current_vendor
  end
end
