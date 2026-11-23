class ProductPolicy < ApplicationPolicy
  def create?
    record.shop.vendor == user
  end

  def show?
    record.shop.vendor == user
  end
end
