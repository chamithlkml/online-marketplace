class ProductResource
  include Alba::Serializer

  attributes :id, :category_id, :shop_id, :title, :description, :status

  attribute :category_name do |resource|
    resource.category.name
  end

  attribute :shop_name do |resource|
    resource.shop.name
  end
end
