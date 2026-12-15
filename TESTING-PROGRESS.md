# QA Testing Progress Report

- **Repository:** `qa-automate`
- **Last Updated:** `2026-12-15`
- **Scope:** `qa-security/` (Bruno VULN regression skill), `qa-e2e/` (Playwright MCP + Bruno E2E skill), and `reports/` (`reports/qa-security/`, `reports/qa-e2e/`)

---

## Snapshot

| Area | Skill Status | Collection Validation (Test Check) | Live Execution Status | Sign-Off Status |
| --- | --- | --- | --- | --- |
| `qa-security/` | Ready (`qa-security/SKILL.md`) | **PASS** (`9/9` folders, `32/32` requests & mock checks) | Prior single run had `9/32` passed (`20` `401` auth failures, `3` `404` on `VULN-013`); no baseline vs. candidate pair yet | **0 PASS / 0 FAIL / 9 INCONCLUSIVE (OPEN)** |
| `qa-e2e/` | Ready (`qa-e2e/SKILL.md`) | **PASS** (valid Bruno scaffold; `0` suites onboarded yet) | Not started (`0` UI / API cases executed) | **Pending first `E2E-NNN-*` suite** |

---

## 1. Todo

### Environment & Hygiene
- [ ] Point `qa-security/environments/Local.bru` `baseUrl` to a **disposable, isolated local API** with seeded dummy fixtures and outbound integrations / notification workers disabled (currently configured to `https://preprod-api.red-ant.app`).
- [ ] Refresh valid test tokens (`customerToken`, `adminToken`, `nonCustomerToken`) in Bruno `Local` secrets or gitignored root `.env` (no `Bearer ` prefix) and verify authenticated controls stop returning `401`.
- [ ] Confirm `qa-e2e/environments/Local.bru` (`appUrl`, `baseUrl`) and authorized synthetic test accounts for E2E runs.
- [ ] Review and remove `qa-security/.bruno-local-inspect.cjs` if no longer needed locally (currently gitignored).

### `qa-security` (VULN Regression & Remediation Sign-Off)
- [ ] Investigate why `VULN-013` (`GET /api/searchProduct`) returned `404` in the prior run (verify route prefix / build version).
- [ ] Run identical `qa-security/` checks against **baseline** and **candidate** local builds (same test revision, roles, config, reset fixtures) and record both build IDs + denial reasons (`403` role vs. `portal.ip`; `422` target field vs. unrelated field).
- [ ] Collect mandatory **affected-layer backend evidence** (per `qa-security/references/layer-matrix.md` and each `VULN-NNN/criteria.md`):
  - [ ] `VULN-001`, `VULN-002`, `VULN-003`, `VULN-013`: SQL parameter binding code/test evidence + fixture-verified returned rows/order per affected route + review of unrouted duplicates (`homeController.php`, `paginationModel::showPage()`).
  - [ ] `VULN-004`, `VULN-005`: Backend regression tests for authorized validation and resulting DB state (`promotion_code_detail`, express driver assignment, sibling `push*` methods).
  - [ ] `VULN-006`: Backend evidence for both `receiver` allowlist validation and scheduled `autoscript:notification` processing using a fake delivery service (plus `sendNotificationFirebaseToken()`).
  - [ ] `VULN-007`: Record `SELECT @@GLOBAL.sql_mode, @@SESSION.sql_mode;` and client charset on baseline & candidate (including `NO_BACKSLASH_ESCAPES`), verify Query Builder binding / zero `addslashes(` in SQL, and review the 11 unrouted raw-SQL sinks.
  - [ ] `VULN-012`: Direct model-level unit test proving `chatMessageModel` binds IDs without `own.chat` middleware + authenticated ownership/delete tests (`DELETE /api/backend/chatMessage/{id}`).
- [ ] Update per-finding verdicts below once baseline, candidate, and affected-layer evidence are complete.

### `qa-e2e` (Playwright MCP + Bruno E2E)
- [ ] Onboard the first E2E workflow suite (`qa-e2e/E2E-001-<flow>/scenarios.md` + paired `.bru` files) using `qa-e2e/SKILL.md` Stage 1.
- [ ] Run `qa-e2e/scripts/validate-e2e-collection.ps1` after authoring `.bru` files.
- [ ] Execute Playwright MCP browser UI scenarios and paired Bruno API persistence checks against an authorized test/staging environment.
- [ ] Record observed `PASS` / `FAIL` / `BLOCKED` test cases and confirmed bug reports using `qa-e2e/references/e2e-report-template.md`.

---

## 2. Changes

### `2026-12-15` — Repository Restructure & Agent Skills Upgrade
- **Relocated security Bruno project into `qa-security/`:**
  - Moved `bruno.json`, `environments/`, `VULN-001`–`VULN-007`, `VULN-012`, `VULN-013`, `README.md`, `results.json`, and `.bruno-local-inspect.cjs` into `qa-security/`.
  - Kept `.env` and added `.env.example` at the repository root; added `.gitignore` to block `.env`, `results*.json`, and `.bruno-local-inspect.cjs` from being committed.
- **Upgraded `qa-security/` into a self-contained QA Skill folder:**
  - Created `qa-security/SKILL.md` (`name: qa-security`) implementing the 5-stage progressive-disclosure workflow (Intake -> Validate -> Run -> Affected-Layer Verify -> Verdict).
  - Added `qa-security/references/` (`bru-conventions.md`, `criteria-template.md`, `run-checklist.md`, `layer-matrix.md`, `verdict-rubric.md`, `report-template.md`).
  - Added `qa-security/scripts/validate-collection.ps1` for Bruno collection parsing, secret/safety linting, and expected vs. incorrect mock-response assertion checks.
  - Updated `qa-security/bruno.json` to ignore `references` and `scripts`, and updated `qa-security/AGENTS.md`, `qa-security/CLAUDE.md`, and `qa-security/README.md`.
- **Created `qa-e2e/` self-contained QA Skill folder & Bruno workspace:**
  - Created `qa-e2e/SKILL.md` (`name: qa-e2e`) combining the Senior QA Automation Engineer Playwright MCP rules and Bruno API E2E testing across 5 stages.
  - Added `qa-e2e/bruno.json`, `qa-e2e/environments/Local.bru`, `qa-e2e/AGENTS.md`, `qa-e2e/CLAUDE.md`, and `qa-e2e/README.md`.
  - Added `qa-e2e/references/` (`bru-e2e-conventions.md`, `scenario-template.md`, `playwright-mcp-rules.md`, `bruno-e2e-checklist.md`, `defect-triage.md`, `e2e-report-template.md`) and `qa-e2e/scripts/validate-e2e-collection.ps1`.
- **Registered skills & updated root documentation:**
  - Created `.agents/skills.json` registering `qa-security` and `qa-e2e` from `.` (`include_only: ["qa-security", "qa-e2e"]`).
  - Updated root `AGENTS.md` and `README.md` to reference both skill folders and repository-wide guardrails.
- **Added root `reports/` folder & automatic progress-sync rules:**
  - Created `reports/README.md`, `reports/qa-security/`, and `reports/qa-e2e/` for redacted per-finding and per-run QA reports.
  - Updated root `AGENTS.md`, `qa-security/AGENTS.md`, `qa-security/SKILL.md`, `qa-e2e/AGENTS.md`, and `qa-e2e/SKILL.md` so agents automatically write/update redacted reports in `reports/` and sync `TESTING-PROGRESS.md` after every test run, collection change, or verdict update.
- **Added `qa-e2e/.gitignore` & updated root `.gitignore`:**
  - Created `qa-e2e/.gitignore` covering Playwright MCP/test artifacts (`.playwright-mcp/`, `playwright-report/`, `test-results/`, `*.trace.zip`, `playwright/.auth/`), auth/cookie/HAR files, Bruno run outputs (`results*.json`), and `.env` overrides, and mirrored Playwright MCP/HAR/auth ignores in the root `.gitignore`.

---

## 3. Reports

### A. Collection Parse & Mock-Assertion Test Checks *(NOT Live API Runs)*

| Check | Script | Result | Summary |
| --- | --- | --- | --- |
| `qa-security` parse & mock check | `qa-security/scripts/validate-collection.ps1` | **PASS** | `9/9` VULN folders, `32/32` requests parsed, `32/32` expected mocks passed, `32/32` wrong-status mocks caught, `32/32` SQL-leakage mocks caught |
| `qa-e2e` scaffold check | `qa-e2e/scripts/validate-e2e-collection.ps1` | **PASS** | Valid `bruno.json`, `environments/Local.bru`, `README.md`, `AGENTS.md` (`0` `E2E-NNN*` suites yet) |
| `qa-e2e` validator self-test (scratch fixture) | `qa-e2e/scripts/validate-e2e-collection.ps1` | **PASS** | `1/1` sample suite parsed, `1/1` expected mock passed, `1/1` wrong-status caught, `1/1` leakage mock caught |
| Skill manifest & link audit | `.agents/skills.json` check | **PASS** | Both `qa-security/SKILL.md` and `qa-e2e/SKILL.md` verified (`matchesDir=True`, valid frontmatter); `0` stale path references |

---

### B. Prior Bruno HTTP Run Summary (`qa-security/results.json`, redacted)

> **Important:** Captured locally on `2026-12-15` prior to baseline/candidate parity setup. Recorded here separately from remediation verdicts; no secrets or response bodies are included.

- **Requests:** `32` total — **`9` passed**, **`23` failed**, `0` errored
- **Assertions:** `64` total — **`41` passed**, **`23` failed** (`32/32` SQL/stack-trace leakage checks passed; `23` status assertions failed)
- **Key Failure Patterns:**
  - **20 authenticated requests (`VULN-001`–`005`, `VULN-007`) returned HTTP `401`**, blocking all valid controls, role checks, and input-validation checks (tokens expired, invalid, or not loaded in the run environment).
  - **9 unauthenticated `no-token` controls (`VULN-001`–`006`, `VULN-012`) passed** with HTTP `401` and no SQL/stack-trace leakage.
  - **3 public requests (`VULN-013`: `GET /api/searchProduct`) returned HTTP `404`** instead of `200`/`422`.

| Folder | Bruno Run Result (Prior Single Run) | Observed HTTP Statuses (Redacted) |
| --- | --- | --- |
| `VULN-001` | `1/5` requests passed (`04-no-token` passed) | All 5 returned `401` (4 authenticated checks failed) |
| `VULN-002` | `1/6` requests passed (`05-no-token` passed) | All 6 returned `401` (5 authenticated checks failed) |
| `VULN-003` | `1/8` requests passed (`08-no-token` passed) | All 8 returned `401` (7 authenticated checks failed) |
| `VULN-004` | `1/2` requests passed (`02-no-token` passed) | Both returned `401` (`01-customer-denied` expected `403`, got `401`) |
| `VULN-005` | `1/2` requests passed (`02-no-token` passed) | Both returned `401` (`01-customer-denied` expected `403`, got `401`) |
| `VULN-006` | `1/1` requests passed (`01-no-token` passed) | Returned `401` (unauthenticated control only) |
| `VULN-007` | `0/2` requests passed | Both returned `401` (admin token rejected) |
| `VULN-012` | `3/3` requests passed (`no-token` create/update/legacy) | All 3 returned `401` (unauthenticated controls only) |
| `VULN-013` | `0/3` requests passed | All 3 returned `404` (route unreachable/missing on tested host) |

---

### C. `qa-security` Per-Finding Remediation Verdicts

*(Kept strictly separate from the Bruno run results above per `qa-security/references/verdict-rubric.md`.)*

| Report ID | Baseline Build | Candidate Build | Bruno Run Result | Remediation Verdict | Status | Missing Evidence / Remaining Gaps |
| --- | --- | --- | --- | --- | --- | --- |
| `VULN-001` | Not recorded | Not recorded | `1/5` pass (auth `401`) | **INCONCLUSIVE** | `OPEN` | Valid baseline/candidate runs with working tokens; SQL binding evidence; fixture shop verification; unrouted `homeController.php` review |
| `VULN-002` | Not recorded | Not recorded | `1/6` pass (auth `401`) | **INCONCLUSIVE** | `OPEN` | Valid baseline/candidate runs; `orderByRaw()` `?` binding & `listId` validation message; fixture category ordering; unrouted duplicates review |
| `VULN-003` | Not recorded | Not recorded | `1/8` pass (auth `401`) | **INCONCLUSIVE** | `OPEN` | Valid baseline/candidate runs on all 3 admin routes; `driverModel` binding & `$ex->getMessage()` fix; `portal.ip` vs. role confirmation; fixture detail rows |
| `VULN-004` | Not recorded | Not recorded | `1/2` pass (auth `401`) | **INCONCLUSIVE** | `OPEN` | Baseline/candidate comparison; backend tests for authorized valid promotion & nested `merchantId.*.product.*.id` rejection; positional binding in `insert_promotion_code_detail` |
| `VULN-005` | Not recorded | Not recorded | `1/2` pass (auth `401`) | **INCONCLUSIVE** | `OPEN` | Baseline/candidate comparison; backend tests for authorized assignment & `orderId`/`driverId` validation; binding in both express branches & sibling `push*` methods |
| `VULN-006` | Not recorded | Not recorded | `1/1` pass (`no-token` only) | **INCONCLUSIVE** | `OPEN` | Backend allowlist validation (`receiver`) + scheduled `autoscript:notification` execution with fake delivery service + `sendNotificationFirebaseToken()` review |
| `VULN-007` | Not recorded | Not recorded | `0/2` pass (auth `401`) | **INCONCLUSIVE** | `OPEN` | Baseline/candidate runs with valid admin token; recorded `@@GLOBAL.sql_mode`/`@@SESSION.sql_mode`/charset under `NO_BACKSLASH_ESCAPES`; Query Builder refactor & 11 unrouted sinks review |
| `VULN-012` | Not recorded | Not recorded | `3/3` pass (`no-token` only) | **INCONCLUSIVE** | `OPEN` | Direct model-level unit test proving `chatMessageModel` binds IDs without `own.chat`; authenticated ownership/delete tests; route-guard regression test |
| `VULN-013` | Not recorded | Not recorded | `0/3` pass (`404`) | **INCONCLUSIVE** | `OPEN` | Route resolution (`404` investigation); baseline/candidate runs; `whereRaw` + `paginationModel::showPage()` binding evidence; fixture product verification; shared caller review |

---

### D. `qa-e2e` Execution Report

- **Execution status:** `Not started` (`0` total test cases — `0` Passed, `0` Failed, `0` Blocked)
- **Confirmed bugs:** `None`
- **Coverage limitations:** No `E2E-NNN-*` suites or Playwright MCP browser sessions have been executed yet. Follow `qa-e2e/SKILL.md` to onboard and execute the first E2E suite.
