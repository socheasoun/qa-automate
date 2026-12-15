# QA Automate — Agent Instructions

This repository houses two self-contained QA skill folders registered in [`.agents/skills.json`](.agents/skills.json):

- **`qa-security/`** — [`qa-security/SKILL.md`](qa-security/SKILL.md): Grouped Bruno security regression suite and 5-stage verification flow for `VULN-NNN` reports (see [`qa-security/README.md`](qa-security/README.md) and [`qa-security/AGENTS.md`](qa-security/AGENTS.md)).
- **`qa-e2e/`** — [`qa-e2e/SKILL.md`](qa-e2e/SKILL.md): Senior QA Automation Engineer end-to-end flow combining Playwright MCP browser testing and Bruno API checks (see [`qa-e2e/README.md`](qa-e2e/README.md) and [`qa-e2e/AGENTS.md`](qa-e2e/AGENTS.md)).

## Skill Activation

- For any task involving `qa-security/` or `VULN-NNN` reports, activate the **`qa-security`** skill (`qa-security/SKILL.md`) and load only the `qa-security/references/*` and `qa-security/scripts/*` files needed for the current stage.
- For any task involving `qa-e2e/`, Playwright MCP browser E2E testing, or Bruno E2E API checks, activate the **`qa-e2e`** skill (`qa-e2e/SKILL.md`) and load only the `qa-e2e/references/*` and `qa-e2e/scripts/*` files needed for the current stage.

## Progress & Report Sync (Required)

- After every test run, suite/collection edit, affected-layer review, or verdict/status change:
  1. Write or update the redacted detailed report under [`reports/qa-security/`](reports/qa-security/) (e.g., `VULN-NNN.md`) or [`reports/qa-e2e/`](reports/qa-e2e/) (e.g., `YYYY-MM-DD-E2E-NNN-<flow>.md`).
  2. Update [`TESTING-PROGRESS.md`](TESTING-PROGRESS.md) at the repository root (**Todo**, **Changes**, and **Reports** sections), linking to the new/updated report file.
- Never write secrets, tokens, cookies, real customer PII, or unredacted `results*.json` dumps into `reports/` or `TESTING-PROGRESS.md`.

## Repository-Wide Guardrails

- Never commit `.env` files, API tokens (`customerToken`, `adminToken`, `nonCustomerToken`), passwords, cookies, or unredacted `results*.json` outputs.
- Test only authorized applications and environments; never replay exploit/PoC payloads against live systems, and stop for explicit user confirmation before any destructive or externally consequential action.
- Never claim an action ran or mark a test `PASS` without verified tool execution; treat Bruno HTTP security checks as partial coverage (never mark a security finding `PASS` from green HTTP checks alone).
