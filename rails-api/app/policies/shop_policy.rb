class ShopPolicy < ApplicationPolicy
  def create?
    record.vendor == user
  end

  def index?
    user.present? && user.class == Vendor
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
