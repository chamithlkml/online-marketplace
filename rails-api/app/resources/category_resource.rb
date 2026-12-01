class CategoryResource
  include Alba::Serializer

  attributes :id, :category_id, :name, :slug, :position
end
