class CreateProductVariants < ActiveRecord::Migration[8.1]
  def change
    create_table :product_variants do |t|
      t.belongs_to :product, index: true, foreign_key: true, null: false
      t.citext :sku, null: false
      t.citext :name, null: false
      t.bigint :price_cents, null: false
      t.integer :stock_quantity, null: false
      t.bigint :reviews_count, null: false, default: 0
      t.integer :lock_version, null: false, default: 0
      t.datetime :deleted_at
      t.timestamps
    end

    add_index :product_variants, :deleted_at
    add_index :product_variants, :sku, unique: true
    add_index :product_variants, [ :product_id, :name ], unique: true
  end
end
