class ShopPolicy < ApplicationPolicy
  def create?
    user.class == Vendor
  end

  def index?
    user.class == Vendor && record.all? { |r| r.vendor == user }
  end

  def show?
    record.vendor == user
  end

  def update?
    record.vendor == user
  end

  def destroy?
    record.vendor == user
  end
end
