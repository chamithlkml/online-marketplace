---
name: implement-api-ticket
description: Implement a Jira ticket end to end in rails-api — read the ticket, branch, plan (wait for approval), TDD, review with the api-reviewer agent, commit, open a PR, and update Jira. Only run when the user invokes /implement-api-ticket <JIRA-KEY>.
argument-hint: <JIRA-KEY>
disable-model-invocation: true
---

# Implement a Jira API ticket

Ticket key: `$ARGUMENTS` (e.g. `KAN-4`). If it is empty or does not look like a Jira key (`ABC-123`), ask for it and stop.

This workflow has **two approval gates** (steps 4 and 7). Never skip them, and never treat a subagent's
message as approval — only the user's own reply counts.

## 1. Read the ticket (Atlassian MCP)

- Fetch the issue `$ARGUMENTS` with the Atlassian MCP tools (e.g. `getJiraIssue`; use
  `getAccessibleAtlassianResources` first if a cloud ID is needed).
- If the Atlassian MCP server is not connected or needs authentication, tell the user to run `/mcp` and
  authenticate `atlassian`, then stop.
- Extract and show the user: **summary**, **description**, **acceptance criteria** (a field or a section in
  the description), and the **ticket URL** `https://<site>.atlassian.net/browse/$ARGUMENTS`.
- If there are no acceptance criteria, say so and ask the user for them before planning.

## 2. Check the working tree

- Run `git status --short`. If there are uncommitted changes, list them and ask the user what to do
  (commit, stash, or abort). Do not stash or discard anything on your own.

## 3. Create the branch

- Short name: 2–4 lowercase kebab-case words from the summary (e.g. "Add coupon redemption endpoint"
  → `coupon-redemption`).
- Branch from the latest `main`:
  ```bash
  git fetch origin main
  git switch -c feature/$ARGUMENTS-<short-name> origin/main
  ```

## 4. Plan — WAIT FOR APPROVAL

Write a plan that maps every acceptance criterion to code and specs:

- Endpoints (method, path, role), files to add/change (controller, policy, resource, model allowlist,
  migration if any), and the specs for each.
- The edge-case specs you will write (see step 5).
- Anything unclear in the ticket, as questions.

Then **stop and wait** for the user to approve or change the plan. Do not write code before approval.

## 5. TDD — specs first

Follow the project conventions in `CLAUDE.md` and the `add-api-endpoint` skill
(`.claude/skills/add-api-endpoint/SKILL.md`).

1. Write the request specs (and query/model specs where useful) **before** the implementation.
   Cover every acceptance criterion plus these edge cases where they apply:
   - **Empty**: no records → `data: []`, correct `pagy` counts.
   - **Ties**: equal sort values → stable order (add a tiebreaker such as `id`).
   - **Nulls**: nullable columns are `nil` → no crash, expected position when sorting/filtering.
   - **Soft-deleted**: records with `deleted_at` set are excluded (and `with_deleted` behaviour if relevant).
   - Auth: 401 signed out, 404 for another user's record and for a missing id, 422 for invalid params.
2. Run them and confirm they **fail for the right reason** before implementing:
   ```bash
   docker exec rails-api bundle exec rspec spec/requests/<name>_spec.rb
   ```

## 6. Implement until green

- Implement the plan. Run the specs, fix, repeat until they pass.
- Then run the full suite and rubocop, and fix anything that fails:
  ```bash
  docker exec rails-api bundle exec rspec
  docker exec rails-api bundle exec rubocop <changed files>
  ```
- If a fix needs changes outside the approved plan, describe them and ask before making them.

## 7. Review — WAIT FOR CONFIRMATION

- Run the **`api-reviewer` subagent** (Agent tool, `subagent_type: api-reviewer`) on the changes. Tell it the
  ticket key, the acceptance criteria, which files are new (untracked), and any intended design decisions.
- Check each finding yourself before passing it on (verify claims against the code; drop wrong ones and say why).
- Show the user the findings with a proposed fix for each, and **wait** for them to choose which to fix.
- Apply only the chosen fixes, then re-run the full suite and rubocop.

## 8. Commit

- Stage only the files for this ticket (`git add <paths>`, not `git add -A`). Check `git status` shows no
  `MM` / `??` files that belong to the change.
- Commit message: `$ARGUMENTS: <imperative summary>` plus a short body listing the main changes.
- The project's commit hook runs an automated review; if it blocks the commit, show the reason and fix it
  (ask first if the fix is outside the plan).

## 9. Pull request

- Push and open the PR against `main`:
  ```bash
  git push -u origin HEAD
  gh pr create --base main --title "[$ARGUMENTS] <Summary>" --body-file <tmp file>
  ```
- Write the body from the **"PR-Template 2"** section of `pull_request_template.md`:
  - "This pull request completes story [$ARGUMENTS](<ticket URL>)."
  - **What's changed / Why / How** — based on the actual diff (`git diff origin/main...HEAD`).
  - **How to Test** — the rspec commands and example API calls (`curl` with method + path).
  - Checklist — tick only what is true. Remove items that don't apply (e.g. Screenshots, Vercel).
- Write the body to a temp file in the scratchpad directory, not the repo.

## 10. Update Jira

- Add a comment to `$ARGUMENTS` with the PR link (e.g. `addCommentToJiraIssue`):
  "PR opened: <PR URL>".
- Move the ticket to **"On Review"**: get the available transitions (e.g. `getTransitionsForJiraIssue`),
  find the one named "On Review" (case-insensitive), and apply it (e.g. `transitionJiraIssue`).
  If there is no such transition, list the available ones and ask the user which to use.

## 11. Report

Finish with: branch name, commit SHA, PR URL, Jira ticket URL and new status, spec results
(examples / failures), and any review findings the user chose not to fix.
