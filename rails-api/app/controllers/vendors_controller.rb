class VendorsController < ApplicationController
  def me
    authorize current_vendor
    render json: VendorResource.new(current_vendor).serialize, status: :created
  end
end
