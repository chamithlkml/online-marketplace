class AddColumnsToVendors < ActiveRecord::Migration[8.1]
  def change
    add_column :vendors, :first_name, :string, null: false
    add_column :vendors, :last_name, :string, null: false
    add_column :vendors, :deleted_at, :datetime
    add_index :vendors, :deleted_at
  end
end
