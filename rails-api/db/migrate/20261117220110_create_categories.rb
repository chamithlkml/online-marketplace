class CreateCategories < ActiveRecord::Migration[8.1]
  def change
    create_table :categories do |t|
      t.belongs_to :category, foreign_key: { to_table: :categories }
      t.string :name, null: false
      t.string :slug, null: false
      t.integer :position
      t.datetime :deleted_at
      t.timestamps
    end
    add_index :categories, :deleted_at
    add_index :categories, :slug, unique: true
  end
end
