class ShopResource
  include Alba::Serializer

  attributes :id, :name, :slug, :status, :average_rating, :reviews_count
end
