# QA Automate

Repository housing self-contained **QA Agent Skill** folders registered via [`.agents/skills.json`](.agents/skills.json).

## Repository Layout

| Path | Purpose |
| --- | --- |
| `qa-security/` | **Security QA skill** ([`SKILL.md`](qa-security/SKILL.md)) + grouped Bruno `VULN-*` collection, `references/`, `scripts/`, and per-finding `criteria.md` |
| `qa-e2e/` | **E2E QA skill** ([`SKILL.md`](qa-e2e/SKILL.md)) + Playwright MCP & Bruno `E2E-*` collection, `references/`, and `scripts/` |
| `reports/` | Redacted per-finding and per-run QA reports ([`reports/qa-security/`](reports/qa-security/), [`reports/qa-e2e/`](reports/qa-e2e/)) synced after every test run |
| `TESTING-PROGRESS.md` | Live root testing progress tracker (Snapshot, Todo, Changes, Reports) |
| `.agents/skills.json` | Registers `qa-security` and `qa-e2e` for automatic skill discovery |
| `.env.example` | Safe placeholder template for the gitignored root `.env` secrets |
| `AGENTS.md` / `CLAUDE.md` | Always-on workspace rules and skill entry points |

## Skills Overview

### `qa-security` ([`qa-security/SKILL.md`](qa-security/SKILL.md))
5-stage security regression flow for `VULN-NNN` reports:
1. **Intake & Design** — Read report §§3.5, 3.9, 3.10, 3.12; author benign `.bru` checks + `criteria.md`.
2. **Validate & Mock-Check** — Run `qa-security/scripts/validate-collection.ps1` to parse `.bru` files, lint safety/secrets, and test assertions against expected vs. incorrect mocks.
3. **Run Baseline vs. Candidate** — Execute identical checks against disposable local baseline and candidate builds with redacted evidence.
4. **Verify Affected Layer** — Collect mandatory SQL-binding, fixture, write-state, cron, DB `sql_mode`, or model-level evidence.
5. **Issue Verdict & Sign-Off** — Emit one `PASS`, `FAIL`, or `INCONCLUSIVE` remediation verdict per finding, separate from the Bruno run result.

### `qa-e2e` ([`qa-e2e/SKILL.md`](qa-e2e/SKILL.md))
5-stage Playwright MCP + Bruno end-to-end QA flow:
1. **Plan & Author** — Clarify target app, environment, and acceptance criteria; author `E2E-NNN-*` `scenarios.md` and `.bru` checks.
2. **Validate & Mock-Check** — Run `qa-e2e/scripts/validate-e2e-collection.ps1` to parse `.bru` files, lint secret hygiene, and test assertions against mocks.
3. **Browser E2E (Playwright MCP)** — Explore the web app and execute real browser UI workflows using accessible locators and state verification.
4. **API E2E (Bruno)** — Run paired Bruno requests to verify endpoints, auth/authz, contracts, and UI-to-API persistence.
5. **Investigate & Report** — Triage application defects vs. script/tool/environment failures and deliver structured `PASS` / `FAIL` / `BLOCKED` and bug reports.

See [`qa-security/README.md`](qa-security/README.md) and [`qa-e2e/README.md`](qa-e2e/README.md) for collection setup and coverage tables.
