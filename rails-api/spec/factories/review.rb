FactoryBot.define do
  factory :review do
    for_shop
    customer
    rating { 4 }
    body { Faker::Lorem.sentence }

    trait :for_shop do
      association :reviewable, factory: :shop
    end

    trait :for_product_variant do
      association :reviewable, factory: :product_variant
    end
  end
end
