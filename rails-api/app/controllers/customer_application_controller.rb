class CustomerApplicationController < ApplicationController
  before_action :authenticate_customer!

  private

  def pundit_user
    current_customer
  end
end
