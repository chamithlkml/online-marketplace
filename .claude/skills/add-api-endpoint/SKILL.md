---
name: add-api-endpoint
description: Add a new REST API endpoint (controller, policy, Alba resource, Ransack allowlist, request spec) to rails-api following project conventions. Use when the user asks to create an API / controller / endpoint for a model.
argument-hint: <ModelName>
---

# Add an API endpoint

Argument: the model name (e.g. `ProductVariant`). Ask which role(s) can use each action if it's not clear.

## Steps

1. **Read the reference implementation first**: `rails-api/app/controllers/products_controller.rb`,
   `rails-api/app/policies/product_policy.rb`, `rails-api/app/resources/product_resource.rb`, `rails-api/spec/requests/products_spec.rb`.
   Copy their structure; do not invent new patterns.
2. **Routes**: check `rails-api/config/routes.rb`. Nest under the parent with `shallow: true`.
3. **Controller**: inherit from `VendorApplicationController` or `CustomerApplicationController` based on the user input.
   - All actions except `index` call `authorize` (Pundit `verify_authorized` is enforced).
   - `index` calls `policy_scope` (checked by `verify_policy_scoped`).
   - Scope lookups through the current user: `current_vendor.products.find(...)` /
     `current_customer.<association>.find(...)`.
   - Use `save!` / `find` and let `ApiErrorHandling` render errors. Never render errors by hand.
   - `index`: Ransack (pass `auth_object:` like `set_ransack_auth_object`, otherwise the allowlist
     is empty) + Pagy via `RansackDataHandler`, response `{ pagy:, data: }`.
4. **Policy** in `rails-api/app/policies/`, inheriting `ApplicationPolicy`.
5. **Resource** in `rails-api/app/resources/<Model>Resource`. Never render models directly.
6. **Ransack allowlist** on the model: `ransackable_attributes` / `ransackable_associations` / `ransortable_attributes`,
   gated with `vendor?` / `customer?` / `vendor_or_customer?`.
7. **Request spec** in `rails-api/spec/requests/`, covering: success, 401 (signed out),
   404 (other user's record, and a record that does not exist), 422 (invalid params),
   and index filtering + pagination.

## Verify

```bash
docker exec rails-api bundle exec rspec spec/requests/<name>_spec.rb
docker exec rails-api bundle exec rubocop <changed files>
```

Report the results. Do not commit.
