class CreateFollows < ActiveRecord::Migration[8.1]
  def change
    create_table :follows do |t|
      t.belongs_to :customer, index: true, foreign_key: true, null: false
      t.belongs_to :shop, index: true, foreign_key: true, null: false
      t.datetime :deleted_at
      t.timestamps
    end
    add_index :follows, :deleted_at
    add_index :follows, [ :customer_id, :shop_id ], unique: true
  end
end
