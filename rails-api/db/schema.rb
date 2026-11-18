# This file is auto-generated from the current state of the database. Instead
# of editing this file, please use the migrations feature of Active Record to
# incrementally modify your database, and then regenerate this schema definition.
#
# This file is the source Rails uses to define your schema when running `bin/rails
# db:schema:load`. When creating a new database, `bin/rails db:schema:load` tends to
# be faster and is potentially less error prone than running all of your
# migrations from scratch. Old migrations may fail to apply correctly if those
# migrations use external dependencies or application code.
#
# It's strongly recommended that you check this file into your version control system.

ActiveRecord::Schema[8.1].define(version: 2026_11_17_234207) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "citext"
  enable_extension "pg_catalog.plpgsql"

  create_table "addresses", force: :cascade do |t|
    t.string "house_no", null: false
    t.boolean "is_default", default: false, null: false
    t.string "street", null: false
    t.string "city", null: false
    t.string "postcode", null: false
    t.string "country_code", null: false
    t.string "addressable_type", null: false
    t.bigint "addressable_id", null: false
    t.datetime "deleted_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["addressable_type", "addressable_id"], name: "index_addresses_on_addressable"
    t.index ["addressable_type", "addressable_id"], name: "index_addresses_one_default_per_addressable", unique: true, where: "is_default"
    t.index ["deleted_at"], name: "index_addresses_on_deleted_at"
  end

  create_table "categories", force: :cascade do |t|
    t.bigint "category_id"
    t.string "name", null: false
    t.string "slug", null: false
    t.integer "position"
    t.datetime "deleted_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["category_id"], name: "index_categories_on_category_id"
    t.index ["deleted_at"], name: "index_categories_on_deleted_at"
    t.index ["slug"], name: "index_categories_on_slug", unique: true
  end

  create_table "coupons", force: :cascade do |t|
    t.citext "code", null: false
    t.integer "discount_type", null: false
    t.decimal "value", precision: 5, scale: 2, null: false
    t.datetime "valid_until", null: false
    t.integer "usage_limit", null: false
    t.integer "usage_count", default: 0, null: false
    t.integer "lock_version", default: 0, null: false
    t.datetime "deleted_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["code"], name: "index_coupons_on_code", unique: true
    t.index ["deleted_at"], name: "index_coupons_on_deleted_at"
  end

  create_table "customers", force: :cascade do |t|
    t.citext "email", default: "", null: false
    t.string "encrypted_password", default: "", null: false
    t.string "reset_password_token"
    t.datetime "reset_password_sent_at"
    t.datetime "remember_created_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "first_name", null: false
    t.string "last_name", null: false
    t.datetime "deleted_at"
    t.string "jti"
    t.index ["deleted_at"], name: "index_customers_on_deleted_at"
    t.index ["email"], name: "index_customers_on_email", unique: true
    t.index ["jti"], name: "index_customers_on_jti", unique: true
    t.index ["reset_password_token"], name: "index_customers_on_reset_password_token", unique: true
  end

  create_table "price_histories", force: :cascade do |t|
    t.bigint "product_variant_id", null: false
    t.bigint "price_cents", null: false
    t.datetime "changed_at", null: false
    t.datetime "deleted_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["deleted_at"], name: "index_price_histories_on_deleted_at"
    t.index ["product_variant_id", "changed_at"], name: "index_price_histories_on_product_variant_id_and_changed_at"
    t.index ["product_variant_id"], name: "index_price_histories_on_product_variant_id"
  end

  create_table "product_variants", force: :cascade do |t|
    t.bigint "product_id", null: false
    t.citext "sku", null: false
    t.citext "name", null: false
    t.bigint "price_cents", null: false
    t.integer "stock_quantity", null: false
    t.bigint "reviews_count", default: 0, null: false
    t.integer "lock_version", default: 0, null: false
    t.datetime "deleted_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["deleted_at"], name: "index_product_variants_on_deleted_at"
    t.index ["product_id", "name"], name: "index_product_variants_on_product_id_and_name", unique: true
    t.index ["product_id"], name: "index_product_variants_on_product_id"
    t.index ["sku"], name: "index_product_variants_on_sku", unique: true
  end

  create_table "products", force: :cascade do |t|
    t.bigint "shop_id", null: false
    t.bigint "category_id", null: false
    t.citext "title", null: false
    t.text "description"
    t.integer "status", default: 0, null: false
    t.jsonb "metadata"
    t.integer "lock_version", default: 0, null: false
    t.datetime "deleted_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["category_id"], name: "index_products_on_category_id"
    t.index ["deleted_at"], name: "index_products_on_deleted_at"
    t.index ["shop_id", "title"], name: "index_products_on_shop_id_and_title", unique: true
    t.index ["shop_id"], name: "index_products_on_shop_id"
  end

  create_table "shops", force: :cascade do |t|
    t.bigint "vendor_id", null: false
    t.string "name", null: false
    t.string "slug", null: false
    t.integer "status", default: 0, null: false
    t.decimal "average_rating", precision: 3, scale: 2, default: "0.0", null: false
    t.bigint "reviews_count", default: 0, null: false
    t.datetime "deleted_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["vendor_id"], name: "index_shops_on_vendor_id"
  end

  create_table "vendors", force: :cascade do |t|
    t.string "email", default: "", null: false
    t.string "encrypted_password", default: "", null: false
    t.string "reset_password_token"
    t.datetime "reset_password_sent_at"
    t.datetime "remember_created_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "first_name", null: false
    t.string "last_name", null: false
    t.datetime "deleted_at"
    t.string "jti"
    t.index ["deleted_at"], name: "index_vendors_on_deleted_at"
    t.index ["email"], name: "index_vendors_on_email", unique: true
    t.index ["jti"], name: "index_vendors_on_jti", unique: true
    t.index ["reset_password_token"], name: "index_vendors_on_reset_password_token", unique: true
  end

  add_foreign_key "categories", "categories"
  add_foreign_key "price_histories", "product_variants"
  add_foreign_key "product_variants", "products"
  add_foreign_key "products", "categories"
  add_foreign_key "products", "shops"
  add_foreign_key "shops", "vendors"
end
