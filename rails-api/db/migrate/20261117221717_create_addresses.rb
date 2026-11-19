class CreateAddresses < ActiveRecord::Migration[8.1]
  def change
    create_table :addresses do |t|
      t.string :house_no, null: false
      t.boolean :is_default, null: false, default: false
      t.string :street, null: false
      t.string :city, null: false
      t.string :postcode, null: false
      t.string :country_code, null: false
      t.belongs_to :addressable, polymorphic: true, null: false
      t.datetime :deleted_at
      t.timestamps
    end
    add_index :addresses, :deleted_at
    add_index :addresses, [ :addressable_type, :addressable_id ], where: "is_default", unique: true, name: "index_addresses_one_default_per_addressable"
  end
end
