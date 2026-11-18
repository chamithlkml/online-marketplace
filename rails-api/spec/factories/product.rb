FactoryBot.define do
  factory :product do
    shop
    category
    title { Faker::Name.unique.name }
    description { Faker::Name.name }
    status { :active }
  end
end
