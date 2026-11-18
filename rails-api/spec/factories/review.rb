FactoryBot.define do
  factory :review do
    for_shop
    customer

    trait :for_shop do
      association :reviewable, factory: :shop
    end

    trait :for_product_variant do
      association :reviewble, factory: :product_variant
    end
  end
end
