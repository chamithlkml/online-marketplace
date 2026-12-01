module RansackAuthenticatable
  extend ActiveSupport::Concern

  class_methods do
    private

    def vendor?(auth_object = nil)
      :vendor == auth_object
    end

    def customer?(auth_object = nil)
      :customer == auth_object
    end

    def vendor_or_customer?(auth_object = nil)
      [ :vendor, :customer ].include?(auth_object)
    end
  end
end
