class CustomerPolicy < ApplicationPolicy
  def me?
    record == user
  end
end
