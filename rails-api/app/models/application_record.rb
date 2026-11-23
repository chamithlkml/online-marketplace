class ApplicationRecord < ActiveRecord::Base
  include RansackAuthenticable

  primary_abstract_class
  acts_as_paranoid
end
