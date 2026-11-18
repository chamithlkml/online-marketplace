class CreateCoupons < ActiveRecord::Migration[8.1]
  def change
    create_table :coupons do |t|
      t.citext :code, null: false
      t.integer :discount_type, null: false
      t.decimal :value, null: false, precision: 5, scale: 2
      t.datetime :valid_until, null: false
      t.integer :usage_limit, null: false
      t.integer :usage_count, default: 0, null: false
      t.integer :lock_version, null: false, default: 0
      t.datetime :deleted_at
      t.timestamps
    end
    add_index :coupons, :deleted_at
    add_index :coupons, :code, unique: true
  end
end
