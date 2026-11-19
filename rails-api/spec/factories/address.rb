FactoryBot.define do
  factory :address do
    for_customer
    # { addressable_type: 'User', addressable_id: customer.id, house_no: '12B', is_default: true, street: 'Absolute Road', city: 'Boomarang', postcode: 'AB12DBE', country_code: 'GB' }

    house_no { Faker::Name.first_name }
    is_default { true }
    street { Faker::Address.city }
    city { Faker::Address.city }
    postcode { 'AB12DBE' }
    country_code { 'GB' }

    trait :for_customer do
      association :addressable, factory: :customer
    end

    trait :for_vendor do
      association :addressable, factory: :vendor
    end

    trait :for_shop do
      association :addressable, factory: :shop
    end

    trait :for_order do
      association :addressable, factory: :order
    end
  end
end
