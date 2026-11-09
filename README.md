# Multi Vendor Marketplace

## DB architecture

users
  id, email (unique, citext), name, role (enum: customer/vendor/admin),
  created_at, deleted_at (soft delete)

shops
  id, user_id (FK, unique), name, slug (unique), status (enum), rating_cache

categories                          ← self-referential tree
  id, parent_id (FK → categories), name, slug, position

products
  id, shop_id (FK), category_id (FK), title, description,
  status (enum: draft/active/archived), metadata (jsonb),
  reviews_count (counter cache), published_at

product_variants
  id, product_id (FK), sku (unique), name, price_cents,
  stock_quantity (CHECK >= 0), lock_version (optimistic locking)

price_histories                     ← time-series
  id, product_variant_id (FK), price_cents, changed_at

addresses
  id, user_id (FK), house_no, street, city, postcode, country_code, is_default
  partial unique index: (user_id) WHERE is_default = true
->user
->order

coupons
  id, code (unique), discount_type (enum: percent/fixed), value,
  valid_from, valid_until, usage_limit, usage_count

orders
  id, user_id (FK), shipping_address_id (FK), status (enum),
  total_cents, coupon_id (FK, nullable), placed_at

order_items                         ← join table with data
  id, order_id (FK), product_variant_id (FK), shop_id (FK, denormalised),
  quantity (CHECK > 0), unit_price_cents (snapshot at purchase time)

payments
  id, order_id (FK), provider, status (enum), amount_cents, paid_at

reviews                             ← polymorphic
  id, user_id (FK), reviewable_type, reviewable_id, rating (CHECK 1..5),
  body, created_at
  unique index: (user_id, reviewable_type, reviewable_id)
<- shop
<- product_variant

wishlist_items
  id, user_id (FK), product_id (FK), unique (user_id, product_id)

follows
  id, follower_id/user_id (FK → users), shop_id (FK)


Practice කරන්න හොඳම application එකක් තමයි Multi-vendor Marketplace එකක් (Etsy වගේ). මේ domain එකේ money, inventory, time-based data, hierarchies, polymorphism ඔක්කොම ස්වාභාවිකව එනවා. ඒ නිසා easy queries වල සිට window functions සහ CTEs දක්වා practice කරන්න පුළුවන්.

Application එකේ ස්වභාවය
Vendors ලා shops හදලා products විකුණනවා.
Customers ලා products cart එකට දාලා order කරනවා. එක order එකක vendors කිහිප දෙනෙකුගේ items තියෙන්න පුළුවන්.
Products වලට variants (size, colour) සහ stock තියෙනවා.
Reviews, coupons, wishlists, price history තියෙනවා.
DB Architecture
users
  id, email (unique, citext), name, role (enum: customer/vendor/admin),
  created_at, deleted_at (soft delete)

shops
  id, user_id (FK, unique), name, slug (unique), status (enum), rating_cache

categories                          ← self-referential tree
  id, parent_id (FK → categories), name, slug, position

products
  id, shop_id (FK), category_id (FK), title, description,
  status (enum: draft/active/archived), metadata (jsonb),
  reviews_count (counter cache), published_at

product_variants
  id, product_id (FK), sku (unique), name, price_cents,
  stock_quantity (CHECK >= 0), lock_version (optimistic locking)

price_histories                     ← time-series
  id, product_variant_id (FK), price_cents, changed_at

addresses
  id, user_id (FK), line1, city, postcode, country_code, is_default
  partial unique index: (user_id) WHERE is_default = true

orders
  id, user_id (FK), shipping_address_id (FK), status (enum),
  total_cents, coupon_id (FK, nullable), placed_at

order_items                         ← join table with data
  id, order_id (FK), product_variant_id (FK), shop_id (FK, denormalised),
  quantity (CHECK > 0), unit_price_cents (snapshot at purchase time)

payments
  id, order_id (FK), provider, status (enum), amount_cents, paid_at

coupons
  id, code (unique), discount_type (enum: percent/fixed), value,
  valid_from, valid_until, usage_limit, usage_count

reviews                             ← polymorphic
  id, user_id (FK), reviewable_type, reviewable_id, rating (CHECK 1..5),
  body, created_at
  unique index: (user_id, reviewable_type, reviewable_id)

wishlist_items
  id, user_id (FK), product_variant_id (FK), unique (user_id, product_id)

follows                             ← self-referential many-to-many
  id, follower_id (FK → users), shop_id (FK)
Practice කරන්න පුළුවන් ActiveRecord queries (අමාරුකම අනුව)

Level 1: Basics

scope :active / scope :published_since(date) chain කිරීම.
includes vs preload vs eager_load: N+1 detect කරලා fix කරන්න (bullet gem use කරන්න).
joins(:category).where(categories: { slug: "books" })

Level 2: Aggregations

එක් එක් shop එකේ මේ මාසයේ revenue: joins + group + sum.
Average rating 4 ට වැඩි products: having("AVG(reviews.rating) > ?", 4).
කිසිම order එකක් නැති customers: left_joins(:orders).where(orders: { id: nil }) හෝ where.missing(:orders).
Products 10 කට වඩා තියෙන categories.

Level 3: Subqueries සහ advanced

හැම customer කෙනෙකුගේම අන්තිම order එක: DISTINCT ON හෝ subquery.
එක් එක් category එකේ top 3 selling products: window function (ROW_NUMBER() OVER (PARTITION BY ...)).
Category tree එකේ සියලු descendants: recursive CTE (Rails 7.1+ with_recursive).
Order එකක් දාපු දවසේ variant එකේ price එක: price_histories එකෙන් correlated subquery.
Monthly revenue එක සහ ඊට කලින් මාසයට වඩා % වෙනස: LAG() window function.
products.metadata jsonb field එකෙන් filter කිරීම: where("metadata ->> 'material' = ?", "cotton").
exists? / where(id: subquery) vs joins performance compare කිරීම (explain use කරන්න).

Level 4: Concurrency සහ transactions

Checkout: transaction එකක් ඇතුළේ stock අඩු කිරීම, lock (pessimistic) vs lock_version (optimistic).
Coupon usage_count race condition: update_counters හෝ atomic UPDATE ... WHERE usage_count < usage_limit.
Practice කරන්න පුළුවන් Migrations
DB-level constraints: add_check_constraint, null: false, foreign_key: true.
Partial index: default address එකක් එකයි කියලා enforce කරන්න.
Composite unique index: reviews, wishlists.
Postgres enums (create_enum) vs integer enums.
jsonb + GIN index.
Reversible migrations: change එකේ reverse වෙන්නේ නැති දේවල් සඳහා up/down.
Data migration: price_cents integer එකක් decimal වලින් convert කිරීම, හෝ shop_id order_items වලට backfill කිරීම (batches වලින් in_batches).
Zero-downtime changes: column එකක් rename කිරීම පියවර කිහිපයකින්, algorithm: :concurrently index එකක්. (strong_migrations gem එකෙන් warnings බලන්න.)
Tests (RSpec)
Model specs: validations, associations (shoulda-matchers), scopes.
Query specs: හැම complex query එකකටම, edge cases තියෙන data set එකක් FactoryBot වලින් හදලා, හරියටම බලාපොරොත්තු වෙන records ටික එනවද කියලා assert කරන්න (empty results, ties, nulls, soft-deleted records).
Query objects: TopProductsPerCategoryQuery වගේ complex queries app/queries එකට දාලා වෙනම test කරන්න.
Constraint tests: validation skip කරලා (update_column) DB constraint එක ActiveRecord::StatementInvalid raise කරනවද කියලා බලන්න.
N+1 tests: n_plus_one_control gem එකෙන්.
Concurrency test: threads දෙකකින් එකම stock එක මිලදී ගන්න උත්සාහ කරලා oversell වෙනවද කියලා බලන්න.
Migration tests: data migrations සඳහා, migrate කරන්න කලින් සහ පසු data check කරන්න.
යෝජිත අනුපිළිවෙළ
Schema එක migrations වලින් හදන්න (constraints සමග).
Seeds: faker use කරලා records දහස් ගණනක් (performance බලන්න ඇති වෙන්න).
Level 1 → 4 queries ලියන්න, හැම එකකටම spec එකක් ලියලා TDD විදියට.
explain(:analyze) use කරලා indexes වල බලපෑම බලන්න.


[![Rails Style Guide](https://img.shields.io/badge/code_style-rubocop-brightgreen.svg)](https://github.com/rubocop/rubocop-rails)

[![Rails Style Guide](https://img.shields.io/badge/code_style-community-brightgreen.svg)](https://rails.rubystyle.guide)

## Checklist

- [ ] First build db migrations and models, then write specs.
- [ ] Specs - Validations, Associations, Scope, Enum
- [ ] GIN index for jsonb fields (Fast query on jsonb).
- [ ] counter_cache for counters (Reduce N+1 query patterns).

## Important

- Devise :confirmable is not enabled since it's a demo application which doesn't need email confirmation to sign up.
