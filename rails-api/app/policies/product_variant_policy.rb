class ProductVariantPolicy < ApplicationPolicy
  class Scope < ApplicationPolicy::Scope
    def resolve
      case user
      when Vendor
        scope.joins(product: :shop).where(shops: { vendor_id: user.id })
      when Customer
        scope.joins(product: :shop).where(shops: { status: :active }, products: { status: :active })
      else
        scope.none
      end
    end
  end

  def create?
    owner?
  end

  def show?
    owner?
  end

  def update?
    owner?
  end

  def destroy?
    owner?
  end

  private

  def owner?
    record.product.shop.vendor_id == user.id
  end
end
