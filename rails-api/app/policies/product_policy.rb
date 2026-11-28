class ProductPolicy < ApplicationPolicy
  class Scope < ApplicationPolicy::Scope
    def resolve
      case user
      when Vendor
        scope.joins(:shop).where(shops: { vendor_id: user.id })
      when Customer
        scope.joins(:shop).where(shops: { status: :active }, products: { status: :active })
      else
        scope.none
      end
    end
  end

  def create?
    record.shop.vendor == user
  end

  def show?
    record.shop.vendor == user
  end
end
