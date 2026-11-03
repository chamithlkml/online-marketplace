class VendorPolicy < ApplicationPolicy
  def me?
    record.class == Vendor
  end
end
