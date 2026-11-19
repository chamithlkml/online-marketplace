class AddValidFromToCoupons < ActiveRecord::Migration[8.1]
  def change
    add_column :coupons, :valid_from, :datetime, null: false
  end
end
