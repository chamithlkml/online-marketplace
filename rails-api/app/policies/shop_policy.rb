class ShopPolicy < ApplicationPolicy
  def create?
    !user.nil?
  end
end
