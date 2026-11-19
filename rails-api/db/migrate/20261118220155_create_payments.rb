class CreatePayments < ActiveRecord::Migration[8.1]
  def change
    create_table :payments do |t|
      t.belongs_to :order, index: true, foreign_key: true, null: false
      t.integer :provider, null: false
      t.integer :status, null: false
      t.integer :amount_cents, null: false
      t.datetime :paid_at
      t.datetime :deleted_at
      t.timestamps
    end
    add_index :payments, :deleted_at
  end
end
