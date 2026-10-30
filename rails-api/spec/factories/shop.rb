FactoryBot.define do
  factory :shop do
    vendor
    name { Faker::Name.name }
  end
end
