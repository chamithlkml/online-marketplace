class CreateWishlistItems < ActiveRecord::Migration[8.1]
  def change
    create_table :wishlist_items do |t|
      t.belongs_to :customer, index: true, foreign_key: true, null: false
      t.belongs_to :product_variant, index: true, foreign_key: true, null: false
      t.datetime :deleted_at
      t.timestamps
    end
    add_index :wishlist_items, :deleted_at
    add_index :wishlist_items, [ :customer_id, :product_variant_id ], unique: true
  end
end
