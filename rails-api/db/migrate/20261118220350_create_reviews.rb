class CreateReviews < ActiveRecord::Migration[8.1]
  def change
    create_table :reviews do |t|
      t.belongs_to :customer, index: true, foreign_key: true, null: false
      t.belongs_to :reviewable, polymorphic: true
      t.integer :rating, null: false
      t.text :body, null: false
      t.datetime :deleted_at
      t.timestamps
    end
    add_index :reviews, :deleted_at
    add_index :reviews, [ :reviewable_type, :reviewable_id, :customer_id ], unique: true
  end
end
