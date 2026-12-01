class ProductVariantResource
  include Alba::Serializer

  attributes :id, :product_id, :sku, :name, :price_cents, :stock_quantity, :reviews_count, :lock_version
end
