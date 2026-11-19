class AddMetadataIndexOnProducts < ActiveRecord::Migration[8.1]
  def up
    enable_extension("pg_trgm")
    add_index :products, :metadata, using: :gin
  end

  def down
    remove_index :products, :metadata
  end
end
