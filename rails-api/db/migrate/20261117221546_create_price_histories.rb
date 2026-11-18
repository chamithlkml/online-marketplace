class CreatePriceHistories < ActiveRecord::Migration[8.1]
  def change
    create_table :price_histories do |t|
      t.belongs_to :product_variant, index: true, foreign_key: true, null: false
      t.bigint :price_cents, null: false
      t.datetime :changed_at, null: false
      t.datetime :deleted_at
      t.timestamps
    end
    add_index :price_histories, [ :product_variant_id, :changed_at ]
    add_index :price_histories, :deleted_at
  end
end
