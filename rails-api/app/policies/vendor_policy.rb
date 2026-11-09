class VendorPolicy < ApplicationPolicy
  def me?
    record == user
  end
end
