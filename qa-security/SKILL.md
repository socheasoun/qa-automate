---
name: qa-security
description: >-
  End-to-end QA security regression testing skill for VULN-NNN reports using
  the grouped Bruno collection in qa-security/. Use when onboarding or updating
  VULN-NNN checks and criteria.md, parsing and mock-checking the collection,
  running baseline vs. candidate regression checks on a disposable local API,
  verifying affected-layer backend/SQL/cron/DB/model fixes, or issuing PASS,
  FAIL, or INCONCLUSIVE sign-off verdicts.
---

# QA Security Regression Testing (`qa-security`)

Use the grouped Bruno collection in `qa-security/` (never earlier standalone copies). Keep one `qa-security/VULN-NNN/` folder per matching `VULN-NNN.html` report. Treat the HTTP collection as **partial coverage only** — a passing request never establishes that a vulnerability is fixed.

## 5-Stage Security QA Flow

Execute only the stages needed for the current task, loading each reference file on demand:

### Stage 1 — Report Intake & Test Design
1. Read **§§3.5, 3.9, 3.10, and 3.12** of `VULN-NNN.html`. Preserve the original report untouched.
2. Separate static source analysis and illustrative/expected responses from observed runtime results. Never guess undocumented response schema fields.
3. Identify what went wrong, where the fix belongs, what observable behavior distinguishes baseline vs. candidate builds, and what HTTP checks cannot verify.
4. Define expected results before testing. Pair every rejection with a valid control on the same route (read routes). Use benign inputs only — never turn report PoC payloads into runnable exploits. Keep write routes (`POST`/`PUT`/`DELETE`) on empty JSON bodies `{}`.
5. Author or update `qa-security/VULN-NNN/*.bru` using [references/bru-conventions.md](./references/bru-conventions.md) and `qa-security/VULN-NNN/criteria.md` using [references/criteria-template.md](./references/criteria-template.md).
6. Update the coverage table in [README.md](./README.md) whenever requests or behavior change.

### Stage 2 — Collection Parse & Mock-Assertion Check
Run after any `.bru`, environment, or `criteria.md` edit:
```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\qa-security\scripts\validate-collection.ps1 -CollectionPath .\qa-security
```
(Pass `-Folder VULN-NNN` to target one folder.)
- Verifies `bruno.json`, `environments/*.bru`, syntax/braces, `criteria.md`, `README.md` coverage, secret hygiene, benign-input safety, empty-body write routes, and exercises parsed assertions against **expected**, **wrong-status**, and **SQL-leakage** mock responses.
- Always report parse and mock results as **test checks**, separate from live API runs.

### Stage 3 — Baseline vs. Candidate Execution
Follow [references/run-checklist.md](./references/run-checklist.md) before sending requests:
1. Run only against a **disposable, isolated local API** with seeded dummy records and outbound integrations / notification workers disabled.
2. Keep `customerToken`, `adminToken`, and `nonCustomerToken` in Bruno `Local` secrets or the gitignored root `.env` (no `Bearer ` prefix). Never copy secret values into requests, logs, or evidence.
3. Clear host session cookies so `auth: none` stays unauthenticated, and run admin routes from an allowlisted local origin so `portal.ip` does not mask role checks.
4. Run the identical `VULN-NNN` folder (or full collection) against **baseline** and **candidate** builds with the same test revision, roles, config, and reset fixtures:
   ```powershell
   bru run VULN-001 --env Local --output results-baseline-VULN-001.json
   bru run VULN-001 --env Local --output results-candidate-VULN-001.json
   ```
5. Record both build IDs and inspect **denial reasons**, not just HTTP status codes (`403` portal IP vs. `is.admin` role; `422` target field vs. unrelated required field; absence of protected data, DB errors, and stack traces).

### Stage 4 — Affected-Layer Verification
Consult `qa-security/VULN-NNN/criteria.md` and [references/layer-matrix.md](./references/layer-matrix.md):
- **All SQL findings:** Require backend code review or backend tests proving values stay separate from SQL text.
- **VULN-001, 002, 003, 013:** Verify expected shops, category ordering, transaction details, or products against fixtures per affected route (record missing schema gaps rather than guessing fields).
- **VULN-004, 005:** Require backend tests for authorized validation and resulting DB state (pre-handler denials prove access control only).
- **VULN-006:** Require evidence for both storage allowlist validation and scheduled processing with a fake delivery service.
- **VULN-007:** Record `SELECT @@GLOBAL.sql_mode, @@SESSION.sql_mode;` and client charset on both runs, and review unrouted/latent raw-SQL methods separately.
- **VULN-012:** Distinguish existing HTTP middleware (`own.chat`) from the model-layer fix; require direct model-level evidence even when both builds reject the same HTTP request.

### Stage 5 — Verdict & Sign-Off Report
Apply [references/verdict-rubric.md](./references/verdict-rubric.md) and format using [references/report-template.md](./references/report-template.md):
- Issue **one** verdict per finding: `PASS`, `FAIL`, or `INCONCLUSIVE`.
- Keep the **Bruno run result** strictly separate from the **remediation verdict**.
- `PASS` requires baseline defect demonstration, candidate fix, passing controls, and affected-layer evidence (or comparable before/after code review / backend test for source-only findings, labeled accurately).
- Otherwise report `INCONCLUSIVE`, explicitly name missing evidence, and leave the finding open.
- **Save & sync progress:** Write or update the redacted sign-off report under `reports/qa-security/` (e.g., `reports/qa-security/VULN-NNN.md`) and update the root `TESTING-PROGRESS.md` (**Todo**, **Changes**, and **Reports** sections) after every test run, collection edit, or verdict update.
