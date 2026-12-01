# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project

Multi-vendor marketplace (Etsy-like) built as an ActiveRecord / PostgreSQL practice project. Two apps in one repo:

- `rails-api/` — Rails 8.1 API-only app (Ruby 4.0.1, PostgreSQL 15). All routes live under `/api/v1`.
- `nuxt/` — Nuxt 4 frontend (Vuetify, vee-validate + zod) that talks to the Rails API.

The root `README.md` documents the **current** DB schema (vendors, customers, shops, categories tree, products/variants, orders, reviews and addresses (both polymorphic), coupons, price_histories, …), matching `rails-api/db/schema.rb`, plus the list of query/migration/spec exercises the project is meant to practise. Keep the README's DB section in sync when migrations change the schema. All schema tables exist (migrations, models, factories, model specs), but only shops, products, product_variants and categories have API controllers so far. Auth uses two separate Devise models, `Vendor` and `Customer`. `rails-api/db/seeds.rb` seeds the categories.

## Running (Docker)

Everything runs through `compose.yaml` (containers: `rails-api`, `nuxt`, `db`, `test_db`). Both app containers' `start-app` scripts end in `tail -f /dev/null`, so **servers are not started automatically** — start them via `docker exec`:

```bash
docker compose up -d
docker exec -it rails-api bin/rails db:migrate
docker exec -it rails-api bin/rails s -b 0.0.0.0     # API on localhost:3000
docker exec -it nuxt npm run dev                     # frontend on localhost:8000
```

## Tests, lint, typecheck

```bash
# Rails (RSpec is the real suite; rails-api/test/ is unused Minitest scaffolding)
docker exec rails-api bundle exec rspec
docker exec rails-api bundle exec rspec spec/requests/shops_spec.rb:18   # single example
docker exec rails-api bundle exec rubocop
docker exec rails-api bin/brakeman --no-pager

# Nuxt — vitest projects: unit (test/unit, node), nuxt (test/nuxt, Nuxt runtime), e2e (test/e2e)
docker exec nuxt npx vitest run
docker exec nuxt npx vitest run --project nuxt test/nuxt/useApi.test.ts   # single file
docker exec nuxt npx nuxi typecheck
docker exec nuxt npx eslint .
```

## Architecture

### Auth flow (spans both apps)

- Devise + `devise-jwt` (JTI revocation strategy on `Vendor` and `Customer`). JWTs are dispatched on sign-up (`POST /api/v1/<role>s`) and sign-in (`POST /api/v1/<role>s/sign_in`) and revoked on sign-out (`DELETE /api/v1/<role>s/sign_out`) for both `vendors` and `customers` — see `jwt.dispatch_requests` / `revocation_requests` in `config/initializers/devise.rb`. New token-issuing routes must be added there.
- The token is **not** returned to the frontend in the body. `Auth::SessionsController` / `Auth::RegistrationsController` (with the `JwtCookieAuth` concern) store it in an encrypted, httpOnly `auth_token` cookie; `Vendors::*` and `Customers::*` just subclass them. The resource is serialized by naming convention (`"#{Class}Resource"`).
- `app/middleware/auth_header_setter.rb` (registered in `config/application.rb`) decrypts that cookie on every request and injects `Authorization: Bearer <token>` so devise-jwt can authenticate. Cookies middleware is re-added manually because the app is `api_only`.
- CORS (`config/initializers/cors.rb`) allows `FRONTEND_ORIGINS` (default `http://localhost:8000`) with `credentials: true`.

### Rails conventions

- `ApplicationController` runs a Pundit check on every non-Devise action: `index` must call `policy_scope` (`verify_policy_scoped`), every other action must call `authorize` (`verify_authorized`). Controllers inherit from `VendorApplicationController` or `CustomerApplicationController`, which handle `authenticate_<role>!` and set `pundit_user`.
- Routes are nested `shallow: true` (shops → products → product_variants). Scope lookups through the current vendor (`current_vendor.shops.find`, `current_vendor.products.find`, `current_vendor.product_variants.find`), so another vendor's record returns 404, not 403. Use the `add-api-endpoint` skill (`.claude/skills/`) to add a new endpoint.
- Errors are rendered by `ApiErrorHandling` as `{ errors: [...] }` (422 / 404 / 400 / 403 / 409 / 428). Raise (`save!`, `find`) rather than rendering errors by hand. `ArgumentError` is deliberately **not** rescued (it would hide real bugs as 422s): declare client-writable enums with `validate: true` so a bad value becomes a normal `RecordInvalid`.
- Policies define one method per action (`create?` / `show?` / `update?` / `destroy?`, usually via a private `owner?`), and controllers call plain `authorize @record` — don't reuse another action's method (`authorize @x, :show?`) or authorize the parent record instead. Policy specs live in `spec/policies/`.
- Serialization uses Alba resources in `app/resources/` (`ShopResource.new(record).serialize`) — never render models directly.
- List endpoints: Ransack with per-model allowlists (`ransackable_attributes`/`associations` gated on `auth_object` using the `RansackAuthenticatable` helpers `vendor?` / `customer?` / `vendor_or_customer?`) + Pagy offset pagination; response shape `{ pagy: pagy_hash(@pagy), data: [...] }` (`RansackDataHandler`, Pagy defaults in `config/initializers/pagy.rb`). Pagy runs in `jsonapi` mode, so clients paginate with `?page[page]=2&page[limit]=20`.
- `ApplicationRecord` is `acts_as_paranoid` (soft delete via `deleted_at`) for all models. Shop slugs come from the `slug` gem.
- Request specs sign in with Devise `sign_in` (IntegrationHelpers); factories in `spec/factories/`.

### Nuxt conventions

- `useBaseUrl` picks `NUXT_PUBLIC_INTERNAL_BASE_URL` (`http://web:3000/api/v1`, Docker network) on the server and `NUXT_PUBLIC_BASE_URL` (`http://localhost:3000/api/v1`) on the client.
- `useApi().callApi<T>(path, method, headers, body)` wraps `$fetch.raw` with `credentials: 'include'`, forwards the browser cookie during SSR, and returns `{ data } | { error: { status, data, message } }` instead of throwing. Use it (not `useFetch`) for user-triggered requests.
- `useAuthentication<T>(role, apiPathPrefix)` is role-generic (vendor now, customer/admin later); current user is kept in `useState('current-<role>')` and loaded once per page via `fetchCurrentUser` (`callOnce`).
- `/vendors/**` routes use the `vendor` layout via `routeRules` in `nuxt.config.ts`. Shared types live in `app/types/*.d.ts` (types only — runtime enums go in composables, e.g. `FlashMessageTypes`).
- Nuxt tests mocking endpoints use `registerEndpoint` and must import `readBody`/`setResponseStatus` from `'h3'` explicitly.

## PR reviews

`.claude/pr-review-instructions.md` contains the standing PR review rules and a project checklist; follow it when asked to review a PR. `pull_request_template.md` is the PR description template.

## Propose before changing

When the user asks a question or reports an issue (an error, a failing test, unexpected behavior), do not fix or implement anything unless they explicitly ask you to (e.g. "fix it", "implement it", "go ahead", "make the change").

Investigate as needed (reading files, running read-only commands, running tests), then reply with a proposal:

1. **Cause / reasoning**: what is happening and why, with references to the relevant code (`path/to/file.rb:42`).
2. **Proposed solution**: what you would do, and why this approach over the alternatives.
3. **Planned changes**: for each file:
   - the file location
   - the change you intend to make, shown as a short code snippet or diff
4. **Side effects**: anything else the change affects (migrations, gems, config, server restart, other callers).
5. **Source**: The websites which you referred, source code paths you refferred to compose the solution

Then stop and wait for the user to approve or adjust the plan.

- Answering a question is not permission to edit. "Why does X happen?" or "How do I do Y?" gets an explanation and a proposal, not an edit.
- Approval covers only the changes you described. If you discover during implementation that more changes are needed, describe them and ask again before making them.
- Do not run commands that change state (`bundle install`/`remove`, migrations, generators, `git` writes) without approval.

## Replying to user

- Reply in Simple English
- Always provide reference to web link or path to code library which you referred to generate a code or solution to a question raised by user.
