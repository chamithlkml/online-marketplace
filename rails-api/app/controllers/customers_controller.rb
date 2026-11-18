class CustomersController < CustomerApplicationController
  def me
    authorize current_customer
    render json: CustomerResource.new(current_customer).serialize, status: :ok
  end
end
