class CategoryPolicy < ApplicationPolicy
  def index?
    [ Vendor, Customer ].include?(user.class)
  end
end
