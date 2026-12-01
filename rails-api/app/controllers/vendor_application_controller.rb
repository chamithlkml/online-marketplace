class VendorApplicationController < ApplicationController
  before_action :authenticate_vendor!

  private

  def pundit_user
    current_vendor
  end
end
