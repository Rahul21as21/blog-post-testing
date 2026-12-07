# Workspace Guardrails — ClickUp + Playwright MCP QA Pipeline

These rules govern all QA automation runs in this workspace.

## 1. MCP-Only Execution
- Prefer **Playwright MCP** (`@playwright/mcp` with visible Chrome) for all browser automation and **ClickUp MCP** for reading tickets and posting summary comments.
- If ClickUp MCP is unavailable, fall back to the `CLICKUP_TOKEN` environment variable via ClickUp's REST API.
- **Never install npm packages** without explicit user approval.

## 2. `browser_run_code_unsafe` Restriction
- Allow `browser_run_code_unsafe` **only** for `await page.bringToFront()` and live visual QA navigation.
- Do not use `browser_run_code_unsafe` for arbitrary scripts, bypassing UI, or modifying state outside visual QA navigation.

## 3. Strict Same-Domain Scope
- Use **only** the base URL `http://blogpost.local/` (or a single target URL explicitly provided in the ClickUp ticket if different).
- If a ticket contains multiple conflicting URLs, **stop and ask the user** before proceeding.
- Never navigate to or test external/third-party domains.

## 4. Environment & Test Data Safety
- **Always ask** whether the target site is **staging/local** or **live/production** before creating or editing any data.
- **Strictly NO Delete Operations:** Never perform any delete operations (posts, categories, comments, users, or any records) during Playwright or AI access. Only the user may manually delete items. (You may click Delete to verify a confirmation modal opens, then click **Cancel**, but never confirm/execute a delete.)
- Prefix all created test items with `AUTOTEST-`.
- Only edit `AUTOTEST-` items, and list all created `AUTOTEST-` items in `report.md` so the user can delete them manually if desired.

## 5. Safe Interaction Boundaries
- Only use `fill`, `click`, `select`, text checks, and URL checks.
- **Never** touch payment flows, real email addresses, or real customer data.

## 6. Credentials & Secrets Hygiene
- Read login credentials from environment variables `TEST_EMAIL_[SITENAME]` and `TEST_PASSWORD_[SITENAME]` (or single-run credentials provided in chat).
- **Never** print, echo, or save secrets/passwords in logs, `report.md`, `generated-tests/`, or ClickUp comments.

## 7. Pre-Run Confirmation & ClickUp Status
- Before running any tests, present a **3-line ticket summary and test plan**, and **wait for `"go"`** from the user.
- **Never change the ClickUp ticket status** unless explicitly asked by the user.

## 8. Project Module & Dependency Map (`project-map`)
- Before scanning files or running regression tests, read `.agents/skills/project-map/SKILL.md` and **only** the matching module file in `.agents/skills/project-map/references/` to see shared functions, exact routes, and directly related regression pages.
- Do **not** test or scan unrelated modules. Use `find_impact.ps1` only as a fallback when a feature is not yet documented in `project-map`.
