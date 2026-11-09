# PR Review Request

## Part 1 — PR context (fill in per PR)

- **PR / branch:** [#<number> or `<branch>`](https://github.com/chamithlkml/online-marketplace/pull/10) (base: `main`)
- **Goal:** Implement a common callApi function in Nuxt app to be able to reused for other backend calls. Implement a re-usable authentication related functions (role: vendor, customer, admin etc). Implement a re-usable SignUp.vue component. Implement `vendors/sign-up` page using above component and functions.

- **Areas I'm unsure about:** I made some changes on the rails-api to allow Nuxt to authenticate API calls using auth token passed in Authorization header. The token is passed when POST /api/vendors (possibly in sign in call in future) through the response and stored in a cookie. Not sure whether the backend allows user sign up/sign in using cookie only too.
- **How I tested it:** Ran manual tests on Postman and nuxt tests using `npm run test:nuxt` on nuxt docker container
- **Review depth:** quick sanity check | normal | thorough (security + edge cases)

## Part 2 — Standing instructions (same for every PR)

### Rules
- Review only. Do not edit files, run migrations, install packages, or make git writes.
  Follow CLAUDE.md: report findings and proposed fixes, then wait for approval.
- Read the full diff against `main` and any unchanged code needed to understand it.
  Do not review files outside the diff unless the diff breaks them.
- Run the test suites (read-only) and report actual results, including failures:
  - Rails: `docker exec rails-api bundle exec rspec`
  - Nuxt:  `docker exec nuxt npx vitest run`
  - Types: `docker exec nuxt npx nuxi typecheck`
  - Lint:  `docker exec nuxt npx eslint .` and `docker exec rails-api bundle exec rubocop`
- If you cannot verify something, say so instead of guessing.

### Output format
1. **Summary** — does the PR achieve the stated goal? (2–3 sentences)
2. **Findings**, ordered by severity:
   - 🔴 Blocker — bug, security issue, data loss, broken API contract, failing tests
   - 🟠 Should fix — incorrect edge-case handling, missing tests for new behavior
   - 🟡 Suggestion — readability, naming, simplification
   For each: `file:line`, what is wrong, a concrete failure scenario, proposed fix (short snippet).
3. **Test results** — command + pass/fail counts + relevant failure output.
4. **Questions** — anything where the intent is unclear.
Skip pure style nits that linters already cover.

### Project checklist

**Rails API (`rails-api/`)**
- Every non-Devise controller action calls `authorize` (Pundit) — `verify_authorized` is enforced
  in `ApplicationController`. New policies cover owner/non-owner cases.
- `authenticate_vendor!` is not skipped unintentionally.
- Strong params / `devise_parameter_sanitizer` permit only intended fields.
- Errors go through `ApiErrorHandling` and keep the shape `{ errors: "..." }` with the correct
  HTTP status (422 validation, 401 unauthenticated, 403 forbidden, 404 not found).
- Responses use the resource serializers (e.g. `VendorResource`) — no raw model `to_json`
  that could leak fields like `encrypted_password` or `jti`.
- List endpoints: Ransack attributes/associations are explicitly allowlisted; Pagy limits are bounded.
- N+1 queries on index/list endpoints (`includes` where needed).
- devise-jwt: new auth routes are added to `dispatch_requests` / `revocation_requests` if needed.
- CORS (`config/initializers/cors.rb`): origins stay explicit (no `"*"` with `credentials: true`).

**PostgreSQL / migrations**
- Migration is reversible (`change` or `up`/`down`) and `schema.rb` matches it.
- `null: false`, defaults, foreign keys and unique indexes match model validations
  (e.g. uniqueness validation has a unique index).
- Indexes exist for new foreign keys and columns used in filters/sorting.
- No data-destructive changes (column drops/renames, type changes) without a stated plan.

**Nuxt frontend (`nuxt/`)**
- User-triggered requests (form submits, button clicks) use `$fetch` / `callApi`, not `useFetch`
  (`useFetch` caches by key and belongs in setup-time data loading).
- Refs are unwrapped in strings and logic (`baseUrl.value`, not `${baseUrl}`).
- Runtime values (enums, constants) are not declared in `.d.ts` files; types use `import type`.
- `useApi` callers handle `error` (`error.data?.errors ?? error.message`) and show feedback.
- Code that differs between SSR and client (`import.meta.server`, `useCookie`, `window`)
  works in both contexts.
- No `any` / implicit `any`; props and emits are typed; shared types live in `app/types/`.
- Vuetify/vee-validate forms: validation messages, disabled/loading state during submit.

**Tests**
- New/changed Rails endpoints have request specs covering success, validation error,
  unauthenticated and unauthorized cases.
- New composables/components have Vitest tests in the right project
  (`test/unit` pure logic, `test/nuxt` needs Nuxt runtime, `test/e2e` full flow).
- Nuxt tests: composables are called inside `test`/hooks (not at `describe` level);
  `registerEndpoint` handlers import `readBody`/`setResponseStatus` explicitly from `'h3'`
  (Nuxt auto-imports a client no-op `setResponseStatus`); async timers use `vi.useFakeTimers()`.
- Tests assert behavior, not just that mocks were called.

**Cross-cutting**
- Frontend and backend agree on the API contract: URL, method, request body shape
  (`{ vendor: { first_name, ... } }`), response shape, error shape, status codes.
- No secrets, credentials or `.env` values committed; new env vars are added to `compose.yaml`.
- Config changes that need a restart (initializers, `nuxt.config.ts`, `compose.yaml`) are called out.

**Potential Improvements**

- Check whether the edited code follows senior full-stack developer best practices. Flag any poor coding styles, patterns
- Check whether the edited code has taken the path of a poor implementation leaving the app on a security vulnerability and flag them
- Check whether the edited code is engaged in an architectural poor design. Flag if there is any flaws.
