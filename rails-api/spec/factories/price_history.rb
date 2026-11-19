FactoryBot.define do
  factory :price_history do
    product_variant
    price_cents { 200_000 }
    changed_at { Time.current }
  end
end
