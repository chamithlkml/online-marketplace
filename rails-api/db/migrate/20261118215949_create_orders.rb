class CreateOrders < ActiveRecord::Migration[8.1]
  def change
    create_table :orders do |t|
      t.belongs_to :customer, index: true, foreign_key: true, null: false
      t.integer :status, null: false, default: 0
      t.bigint :total_cents, null: false
      t.belongs_to :coupon, index: true, foreign_key: true
      t.datetime :placed_at
      t.integer :lock_version, null: false, default: 0
      t.datetime :deleted_at
      t.timestamps
    end
    add_index :orders, :deleted_at
  end
end
