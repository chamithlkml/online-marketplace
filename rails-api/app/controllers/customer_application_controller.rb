class CustomerApplicationController < ApplicationController
  before_action :authenticate_customer!

  def pundit_user
    current_customer
  end
end
