class VendorsController < VendorApplicationController
  def me
    authorize current_vendor
    render json: VendorResource.new(current_vendor).serialize, status: :ok
  end
end
