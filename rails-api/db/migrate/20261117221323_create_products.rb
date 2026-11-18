class CreateProducts < ActiveRecord::Migration[8.1]
  def change
    enable_extension "citext"
    create_table :products do |t|
      t.belongs_to :shop, index: true, foreign_key: true, null: false
      t.belongs_to :category, index: true, foreign_key: true, null: false
      t.citext :title, null: false
      t.text :description
      t.integer :status, null: false, default: 0
      t.jsonb :metadata
      t.integer :lock_version, null: false, default: 0
      t.datetime :deleted_at
      t.timestamps
    end

    add_index :products, :deleted_at
    add_index :products, [ :shop_id, :title ], unique: true
  end
end
