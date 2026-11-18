class AddCheckConstraints < ActiveRecord::Migration[8.1]
  def change
    add_check_constraint :product_variants, "stock_quantity >= 0", name: "stock_quantity_non_negative"
    add_check_constraint :order_items, "quantity > 0", name: "quantity_positive"
    add_check_constraint :reviews, "rating BETWEEN 1 AND 5", name: "rating_0_to_5"
    add_check_constraint :coupons, "usage_count <= usage_limit"
  end
end
