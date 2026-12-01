class ApplicationRecord < ActiveRecord::Base
  include RansackAuthenticatable

  primary_abstract_class
  acts_as_paranoid
end
