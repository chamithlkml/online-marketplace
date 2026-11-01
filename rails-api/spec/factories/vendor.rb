FactoryBot.define do
  factory :vendor do
    first_name { Faker::Name.first_name }
    last_name { Faker::Name.last_name }
    sequence(:email) { |n| "vendor#{n}@example.com" }
    password { '1q2w3e4r5t' }

    trait :with_shops do
      after(:create) { |vendor| create_list(:shop, 2, vendor: vendor) }
    end
  end
end
