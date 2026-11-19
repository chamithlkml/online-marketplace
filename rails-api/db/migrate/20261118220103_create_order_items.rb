class CreateOrderItems < ActiveRecord::Migration[8.1]
  def change
    create_table :order_items do |t|
      t.belongs_to :order, index: true, foreign_key: true, null: false
      t.belongs_to :product_variant, index: true, foreign_key: true, null: false
      t.belongs_to :shop, index: true, foreign_key: true, null: false
      t.integer :quantity, null: false
      t.bigint :unit_price_cents, null: false
      t.datetime :deleted_at
      t.timestamps
    end
    add_index :order_items, :deleted_at
  end
end
