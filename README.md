# Multi Vendor Marketplace

## DB architecture

All tables have `created_at`, `updated_at` and `deleted_at` (soft delete via `acts_as_paranoid`).

vendors                             ← Devise (devise-jwt)
  id, email (unique), first_name, last_name, encrypted_password, jti (unique),
  reset_password_token (unique)

customers                           ← Devise (devise-jwt)
  id, email (unique, citext), first_name, last_name, encrypted_password, jti (unique),
  reset_password_token (unique)

shops
  id, vendor_id (FK), name, slug, status (enum: pending/active/disabled),
  average_rating (decimal 3,2), reviews_count (counter cache)

categories                          ← self-referential tree
  id, category_id (FK → categories, nullable = root), name, slug (unique), position

products
  id, shop_id (FK), category_id (FK), title (citext), description,
  status (enum: draft/active/archived), metadata (jsonb, GIN index),
  lock_version, published_at
  unique index: (shop_id, title)

product_variants
  id, product_id (FK), sku (citext), name (citext), price_cents,
  stock_quantity (CHECK >= 0), reviews_count (counter cache),
  lock_version (optimistic locking)
  partial unique index: (sku) WHERE deleted_at IS NULL
  partial unique index: (product_id, name) WHERE deleted_at IS NULL

price_histories                     ← time-series
  id, product_variant_id (FK), price_cents, changed_at
  index: (product_variant_id, changed_at)

addresses                           ← polymorphic
  id, addressable_type, addressable_id, house_no, street, city, postcode,
  country_code, is_default
  partial unique index: (addressable_type, addressable_id) WHERE is_default
<- customer (has_many)
<- order (has_one, shipping address)

coupons
  id, code (unique, citext), discount_type (enum: percent/fixed), value (decimal 5,2),
  valid_from, valid_until, usage_limit, usage_count (CHECK usage_count <= usage_limit),
  lock_version

orders
  id, customer_id (FK), status (enum: draft/placed/cancelled/out_for_delivery/delivered),
  total_cents, coupon_id (FK, nullable), placed_at, lock_version

order_items                         ← join table with data
  id, order_id (FK), product_variant_id (FK), shop_id (FK, denormalised),
  quantity (CHECK > 0), unit_price_cents (snapshot at purchase time)

payments
  id, order_id (FK), provider (enum: visa/master/banked/stripe),
  status (enum: initiated/paid/rejected), amount_cents, paid_at

reviews                             ← polymorphic
  id, customer_id (FK), reviewable_type, reviewable_id, rating (CHECK 1..5), body
  unique index: (reviewable_type, reviewable_id, customer_id)
<- shop
<- product_variant

wishlist_items
  id, customer_id (FK), product_variant_id (FK)
  unique index: (customer_id, product_variant_id)

follows
  id, customer_id (FK), shop_id (FK)
  unique index: (customer_id, shop_id)


A Multi-vendor Marketplace (like Etsy) is one of the best applications to practise with. In this domain, money, inventory, time-based data, hierarchies and polymorphism all come up naturally. So you can practise everything from easy queries up to window functions and CTEs.

About the application
Vendors create shops and sell products.
Customers add products to a cart and place orders. One order can have items from several vendors.
Products have variants (size, colour) and stock.
There are reviews, coupons, wishlists and price history.

ActiveRecord queries to practise (by difficulty)

Level 1: Basics

Chaining scope :active / scope :published_since(date).
includes vs preload vs eager_load: detect N+1 queries and fix them (use the bullet gem).
joins(:category).where(categories: { slug: "books" })

Level 2: Aggregations

Revenue of each shop for this month: joins + group + sum.
Products with an average rating above 4: having("AVG(reviews.rating) > ?", 4).
Customers with no orders: left_joins(:orders).where(orders: { id: nil }) or where.missing(:orders).
Categories with more than 10 products.

Level 3: Subqueries and advanced

The latest order of every customer: DISTINCT ON or a subquery.
Top 3 selling products in each category: window function (ROW_NUMBER() OVER (PARTITION BY ...)).
All descendants in the category tree: recursive CTE (Rails 7.1+ with_recursive).
The variant's price on the day the order was placed: correlated subquery on price_histories.
Monthly revenue and the % change from the previous month: LAG() window function.
Filtering by the products.metadata jsonb field: where("metadata ->> 'material' = ?", "cotton").
Comparing the performance of exists? / where(id: subquery) vs joins (use explain).

Level 4: Concurrency and transactions

Checkout: reduce stock inside a transaction, lock (pessimistic) vs lock_version (optimistic).
Coupon usage_count race condition: update_counters or an atomic UPDATE ... WHERE usage_count < usage_limit.
Migrations to practise
DB-level constraints: add_check_constraint, null: false, foreign_key: true.
Partial index: enforce that a user has only one default address.
Composite unique index: reviews, wishlists.
Postgres enums (create_enum) vs integer enums.
jsonb + GIN index.
Reversible migrations: up/down for things that change cannot reverse.
Data migration: convert the price_cents integer to a decimal, or backfill shop_id into order_items (in batches with in_batches).
Zero-downtime changes: rename a column in several steps, add an index with algorithm: :concurrently. (Check the warnings from the strong_migrations gem.)
Tests (RSpec)
Model specs: validations, associations (shoulda-matchers), scopes.
Query specs: for every complex query, build a data set with edge cases using FactoryBot and assert that exactly the expected records are returned (empty results, ties, nulls, soft-deleted records).
Query objects: put complex queries like TopProductsPerCategoryQuery in app/queries and test them separately.
Constraint tests: skip validations (update_column) and check that the DB constraint raises ActiveRecord::StatementInvalid.
N+1 tests: with the n_plus_one_control gem.
Concurrency test: try to buy the same stock from two threads and check whether it oversells.
Migration tests: for data migrations, check the data before and after migrating.
Suggested order
Build the schema with migrations (with constraints).
Seeds: use faker to create thousands of records (enough to see performance).
Write the Level 1 → 4 queries, with a spec for each one, TDD style.
Use explain(:analyze) to see the effect of indexes.


[![Rails Style Guide](https://img.shields.io/badge/code_style-rubocop-brightgreen.svg)](https://github.com/rubocop/rubocop-rails)

[![Rails Style Guide](https://img.shields.io/badge/code_style-community-brightgreen.svg)](https://rails.rubystyle.guide)

## Checklist

- [ ] First build db migrations and models, then write specs.
- [ ] Specs - Validations, Associations, Scope, Enum
- [ ] GIN index for jsonb fields (Fast query on jsonb).
- [ ] counter_cache for counters (Reduce N+1 query patterns).

## Important

- Devise :confirmable is not enabled since it's a demo application which doesn't need email confirmation to sign up.
