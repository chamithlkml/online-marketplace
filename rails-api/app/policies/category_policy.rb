class CategoryPolicy < ApplicationPolicy
  class Scope < ApplicationPolicy::Scope
    # Categories are a global list, so any signed-in vendor or customer sees all of them.
    def resolve
      scope.all
    end
  end
end
