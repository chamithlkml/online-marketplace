# Soft-deleted variants (deleted_at set) must not block reusing their SKU or name.
# The model's uniqueness validations already ignore soft-deleted rows (the paranoia gem
# prepends UniquenessParanoiaValidator, which adds `deleted_at IS NULL` to the check),
# so the DB indexes must ignore them too.
class MakeProductVariantUniqueIndexesPartial < ActiveRecord::Migration[8.1]
  disable_ddl_transaction!

  def change
    remove_index :product_variants, :sku, unique: true, algorithm: :concurrently
    add_index :product_variants, :sku, unique: true, where: "deleted_at IS NULL", algorithm: :concurrently

    remove_index :product_variants, [ :product_id, :name ], unique: true, algorithm: :concurrently
    add_index :product_variants, [ :product_id, :name ], unique: true, where: "deleted_at IS NULL",
                                                         algorithm: :concurrently
  end
end
