FactoryBot.define do
  factory :product_variant do
    product
    sku { Faker::Name.unique.name }
    name { Faker::Name.unique.name }
    price_cents { 100_00 }
    stock_quantity { 200 }
  end
end
