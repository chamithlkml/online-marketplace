class ShopPolicy < ApplicationPolicy
  def create?
    user.class == Vendor
  end

  def index?
    user.class == Vendor && record.all? { |r| r.vendor == user }
  end
end
