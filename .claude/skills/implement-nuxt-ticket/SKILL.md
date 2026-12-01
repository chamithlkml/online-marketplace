---
name: implement-nuxt-ticket
description: Implement a Jira ticket end to end in the nuxt frontend — read the ticket, branch, plan (wait for approval), build with Vuetify and existing composables/types, write nuxt/unit/e2e tests, lint + typecheck, commit, open a PR, and update Jira. Only run when the user invokes /implement-nuxt-ticket <JIRA-KEY>.
argument-hint: <JIRA-KEY>
disable-model-invocation: true
---

# Implement a Jira Nuxt ticket

Ticket key: `$ARGUMENTS` (e.g. `KAN-12`). If it is empty or does not look like a Jira key (`ABC-123`), ask for it and stop.

All frontend code lives in `nuxt/`. All commands run inside the `nuxt` container (`docker exec nuxt ...`).

This workflow has **one approval gate** (step 5). Never skip it, and never treat a subagent's message as
approval — only the user's own reply counts.

## 1. Read the ticket (Atlassian MCP)

- Fetch the issue `$ARGUMENTS` with the Atlassian MCP tools (e.g. `getJiraIssue`; use
  `getAccessibleAtlassianResources` first if a cloud ID is needed).
- If the Atlassian MCP server is not connected or needs authentication, tell the user to run `/mcp` and
  authenticate `atlassian`, then stop.
- Extract and show the user: **summary**, **description**, **acceptance criteria** (a field or a section in
  the description), any **attached designs / Figma links**, and the **ticket URL**
  `https://<site>.atlassian.net/browse/$ARGUMENTS`.
- If there are no acceptance criteria, say so and ask the user for them before planning.

## 2. Check the working tree

- Run `git status --short`. If there are uncommitted changes, list them and ask the user what to do
  (commit, stash, or abort). Do not stash or discard anything on your own.

## 3. Create the branch

- Short description: 2–4 lowercase kebab-case words from the summary (e.g. "Vendor product list page"
  → `vendor-product-list`).
- Branch from the latest `main`:
  ```bash
  git fetch origin main
  git switch -c feature/$ARGUMENTS-<description> origin/main
  ```

## 4. Read the existing code

Before planning, read the parts of `nuxt/` the ticket touches, and reuse what is already there:

- **Composables** (`app/composables/`): `useApi().callApi<T>()` for every API call (returns
  `{ data } | { error }`, never throws), `useAuthentication<T>(role, prefix)`, `useBaseUrl`,
  `useFlashMessage` + `FlashMessageTypes`, and resource composables such as `useShops`. A new resource gets
  its own `use<Resource>s.ts` built the same way as `useShops.ts`.
- **Types** (`app/types/*.d.ts`, types only): `apiResponse.d.ts` (`ApiResponse<T>`,
  `PaginatedApiResponse<T>`, `PaginatedResponse<T>`, `Pagination`, model types like `Shop`),
  `forms.d.ts` (form param types), `components.d.ts`. Add new types to these files; do not redefine
  existing ones. Runtime enums go in composables, not `.d.ts` files.
- **Utils** (`app/utils/misc.ts`, e.g. `showApiError`).
- **Components / pages / layouts**: follow the closest existing example:
  - Forms → `app/components/common/vendors/shops/EditShop.vue` (vee-validate `useForm` + `useField`,
    zod schema via `toTypedSchema`, `defineModel` for the disabled state, `emit('submit', values)`).
  - List pages → `app/pages/vendors/shops/index.vue` (`v-data-table-server`, `useAsyncData`, Ransack
    query string, Pagy `jsonapi` params `page[page]` / `page[limit]`).
  - Detail pages → `app/pages/vendors/shops/[id]/index.vue`.
  - Vendor pages go under `app/pages/vendors/**` (they get the `vendor` layout through `routeRules`).
- **API contract**: check the Rails side for the endpoint the ticket needs (`rails-api/config/routes.rb`,
  the controller, and the Alba resource in `rails-api/app/resources/`) so the TypeScript types match the
  real JSON. If the endpoint does not exist yet, say so in the plan.

## 5. Plan — WAIT FOR APPROVAL

Write a plan that maps every acceptance criterion to code and tests:

- Pages / components / composables / types to add or change (file paths), and which existing
  composables and types they reuse.
- The Vuetify components you will use for each piece of UI.
- The tests you will write (see step 7), per file.
- Anything unclear in the ticket, or any missing API endpoint, as questions.

Then **stop and wait** for the user to approve or change the plan. Do not write code before approval.

## 6. Implement

Follow the conventions in the root `CLAUDE.md` ("Nuxt conventions").

- **Vuetify components first.** Use `v-*` components (`v-form`, `v-text-field`, `v-select`,
  `v-autocomplete`, `v-btn`, `v-card`, `v-data-table-server`, `v-list`, `v-dialog`, `v-alert`,
  `v-chip`, `v-skeleton-loader`, `v-row`/`v-col`, …) instead of plain HTML elements. Only fall back to
  plain HTML when Vuetify has no matching component.
- **Vuetify utility classes first.** Use Vuetify classes for layout and style (`d-flex`, `ga-4`,
  `ma-*`/`pa-*`, `mt-4`, `justify-space-between`, `align-center`, `text-title-large`,
  `text-medium-emphasis`, `font-weight-bold`, `w-100`, `rounded-lg`, …). Avoid custom `<style>` blocks
  and inline styles; add scoped CSS only when no Vuetify class can do it.
- `<script setup lang="ts">`, typed props/emits (`defineProps<...>()`, `defineEmits<...>()`).
- Forms: vee-validate + zod, showing `errorMessage` through the Vuetify field's `:error-messages`.
- API calls only through a composable that uses `callApi`; handle the `error` branch (flash message /
  `showApiError`), and show loading / empty states.
- Vuetify composables are prefixed (`prefixComposables: true`), e.g. `useVDisplay`, `useVTheme`.
- If something outside the approved plan is needed, describe it and ask before doing it.

## 7. Tests

Test layout is set in `nuxt/vitest.config.ts`:

| Project | Folder | Environment | Use it for |
| --- | --- | --- | --- |
| `nuxt` | `test/nuxt/*.test.ts` | Nuxt runtime | components, pages, composables (**always**) |
| `unit` | `test/unit/*.test.ts` | node | pure functions (e.g. `app/utils/*`) with no Nuxt runtime |
| `e2e` | `test/e2e/*.test.ts` | node | full user flows through the built app, when the ticket adds one |

- **Nuxt tests (required).** For every new/changed component and page, write a test in `test/nuxt/` that
  mounts it with `mountSuspended` (or `renderSuspended` + `@testing-library/vue`) from
  `@nuxt/test-utils/runtime` and checks behaviour: rendered content, validation messages, emitted events,
  loading/empty/error states, and navigation. Mock API endpoints with `registerEndpoint`, and import
  `readBody` / `setResponseStatus` from `'h3'` explicitly. Follow `test/nuxt/useAuthentication.test.ts`
  for the endpoint-mocking style. New composables get their own test file too (success + error case).
- **Unit tests** when you add pure helper functions.
- **E2E tests** only when the ticket adds a user flow across pages (e.g. sign in → create → see in list).
  Use `setup`, `$fetch`, `createPage` from `@nuxt/test-utils/e2e` (`playwright-core` is installed).
  If an e2e test needs the Rails API running and it is not, say so instead of skipping silently.

## 8. Lint, typecheck, test until green

```bash
docker exec nuxt npx eslint .
docker exec nuxt npx nuxi typecheck
docker exec nuxt npx vitest run
```

Fix what fails and re-run. Do not disable lint rules or skip tests to get green; if that seems needed, ask.
Report real failures with their output.

## 9. Commit

- Stage only the files for this ticket (`git add <paths>`, not `git add -A`). Check `git status` shows no
  `MM` / `??` files that belong to the change.
- Commit message: `$ARGUMENTS: <imperative summary>` plus a short body listing the main changes.
- If a commit hook blocks the commit, show the reason and fix it (ask first if the fix is outside the plan).

## 10. Pull request

- Push and open the PR against `main`:
  ```bash
  git push -u origin HEAD
  gh pr create --base main --title "[$ARGUMENTS] <Summary>" --body-file <tmp file>
  ```
- Write the body from the **"PR-Template 2"** section of `pull_request_template.md`:
  - "This pull request completes story [$ARGUMENTS](<ticket URL>)."
  - **What's changed / Why / How** — based on the actual diff (`git diff origin/main...HEAD`).
  - **How to Test** — `docker exec nuxt npm run dev`, the page URL(s) on `http://localhost:8000`, the
    steps to click through, and the vitest commands.
  - **Screenshots** — keep the section if the UI changed and ask the user to add them; remove it otherwise.
  - Checklist — tick only what is true. Remove items that don't apply (e.g. Vercel).
- Write the body to a temp file in the scratchpad directory, not the repo.

## 11. Update Jira

- Add a comment to `$ARGUMENTS` with the PR link (e.g. `addCommentToJiraIssue`): "PR opened: <PR URL>".
- Move the ticket to **"On Review"**: get the available transitions (e.g. `getTransitionsForJiraIssue`),
  find the one named "On Review" (case-insensitive), and apply it (e.g. `transitionJiraIssue`).
  If there is no such transition, list the available ones and ask the user which to use.

## 12. Report

Finish with: branch name, commit SHA, PR URL, Jira ticket URL and new status, lint / typecheck / test
results (counts per vitest project), and anything left for the user (e.g. screenshots to add).
