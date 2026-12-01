class ShopPolicy < ApplicationPolicy
  class Scope < ApplicationPolicy::Scope
    def resolve
      case user
      when Vendor
        scope.where(vendor: user)
      when Customer
        scope.where(status: :active)
      else
        raise Pundit::NotAuthorizedError, "Not allowed to perform this action"
      end
    end
  end

  def create?
    record.vendor == user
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
