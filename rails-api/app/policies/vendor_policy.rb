class VendorPolicy < ApplicationPolicy
  def me?
    user.present? && user.class == Vendor
  end
end
