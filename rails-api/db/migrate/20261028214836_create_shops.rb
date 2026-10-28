class CreateShops < ActiveRecord::Migration[8.1]
  def change
    create_table :shops do |t|
      t.belongs_to :vendor, index: true, foreign_key: true, null: false
      t.string :name, null: false
      t.string :slug, null: false
      t.integer :status, null: false, default: 0
      t.decimal :average_rating, precision: 3, scale: 2, null: false, default: 0.0
      t.bigint :reviews_count, null: false, default: 0
      t.datetime :deleted_at
      t.timestamps
    end
  end
end
