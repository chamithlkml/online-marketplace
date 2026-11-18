FactoryBot.define do
  factory :customer do
    first_name { Faker::Name.first_name }
    last_name { Faker::Name.last_name }
    sequence(:email) { |n| "customer#{n}@example.com" }
    password { '1a2s3d4f' }
  end
end
