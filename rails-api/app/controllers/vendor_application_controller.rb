class VendorApplicationController < ApplicationController
  before_action :authenticate_vendor!

  def pundit_user
    current_vendor
  end
end
