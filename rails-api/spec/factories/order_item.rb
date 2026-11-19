FactoryBot.define do
  factory :order_item do
    order
    product_variant
    shop { product_variant.product.shop }
    quantity { 1 }
    unit_price_cents { product_variant.price_cents }
  end
end
