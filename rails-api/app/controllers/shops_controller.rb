class ShopsController < ApplicationController
  respond_to :json
  before_action :authenticate_vendor!

  def create
    render json: {
      message: "Thank you"
    }
  end
end
