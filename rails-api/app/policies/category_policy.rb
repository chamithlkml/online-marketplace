class CategoryPolicy < ApplicationPolicy
  class Scope < ApplicationPolicy::Scope
    # Categories are a global list, so any signed-in vendor or customer sees all of them.
    def resolve
      (user.is_a? Customer) || (user.is_a? Vendor) ? scope.all : scope.none
    end
  end

  def show?
    (user.is_a? Customer) || (user.is_a? Vendor)
  end
end
