# ClickUp + Playwright MCP QA Automation Pipeline

This workspace is configured with a project-scoped ClickUp + Playwright MCP QA automation pipeline.

## Usage

Run the QA pipeline against any ClickUp ticket:

```text
run-qa [TICKET]
```

Examples:
- `run-qa 14yhyvne5nn`
- `run-qa https://app.clickup.com/t/90161745971/14yhyvne5nn`

### What Happens When You Run `run-qa [TICKET]`
1. **Ticket Intake & Confirmation:** Reads the ClickUp ticket (title, description, comments, checklists, attachments), prints a 3-line summary + test plan, confirms staging/local vs. live environment, and waits for **`"go"`**.
2. **Live Chrome Crawl:** Opens the ticket's target URL in visible Chrome via Playwright MCP (`.agents/plugins/playwright/`) and crawls up to 20 same-domain pages at a watchable pace, dynamically discovering forms, inputs, filters, tables, and auth gates.
3. **Prioritized Execution:** Runs (1) ticket-specific feature tests, (2) functionality tests for every discovered feature (using `AUTOTEST-` prefixed test data that is cleaned up afterward), and (3) Desktop (`1280x800`), Tablet (`768x1024`), and Mobile (`375x812`) UI/responsive checks.
4. **Reporting:** Saves defect screenshots to `screenshots/`, writes `report.md` ordered by severity, and posts a short summary comment on the ClickUp ticket without changing its status.

## Environment Variables

Configure these environment variables as needed (never commit or print secrets):

| Variable | Purpose |
| --- | --- |
| `CLICKUP_TOKEN` | Optional ClickUp API token fallback if ClickUp MCP is unavailable |
| `TEST_EMAIL_[SITENAME]` | Test account username/email for `[SITENAME]` (e.g., `TEST_EMAIL_BLOGPOST`) |
| `TEST_PASSWORD_[SITENAME]` | Test account password for `[SITENAME]` (e.g., `TEST_PASSWORD_BLOGPOST`) |

## Workspace Structure

- `.agents/plugins/playwright/` — Local Playwright MCP plugin (`plugin.json`, `mcp_config.json`)
- `.agents/skills/qa-pipeline/SKILL.md` — 7-step QA pipeline skill
- `AGENTS.md` — Workspace guardrails and safety rules
- `generated-tests/` — Directory for generated Playwright test artifacts
- `screenshots/` — Directory for defect screenshots captured during QA runs
