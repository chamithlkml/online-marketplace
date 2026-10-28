class AddJtiToVendors < ActiveRecord::Migration[8.1]
  def change
    add_column :vendors, :jti, :string
    add_index :vendors, :jti, unique: true
  end
end
