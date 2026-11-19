class AddColumnsToCustomers < ActiveRecord::Migration[8.1]
  def change
    add_column :customers, :first_name, :string, null: false
    add_column :customers, :last_name, :string, null: false
    add_column :customers, :deleted_at, :datetime
    add_index :customers, :deleted_at
  end
end
