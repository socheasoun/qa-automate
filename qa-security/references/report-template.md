# Security QA Sign-Off Report — VULN-NNN

- **Report ID:** `VULN-NNN`
- **Baseline Build ID:** `<commit SHA / tag / N/A>`
- **Candidate Build ID:** `<commit SHA / tag>`
- **Test Revision:** `<qa-security collection commit SHA / date>`
- **Environment & DB Config:** `<disposable local API, outbound integrations disabled; for VULN-007 include @@GLOBAL.sql_mode, @@SESSION.sql_mode, charset>`
- **Fixture & Role:** `<seeded IDs (shopId, expressOrderId, etc.) and roles exercised; never include secret token values>`

## Expected Behavior

- <Summarize expected baseline defect vs. candidate fixed behavior and controls from §§3.9/3.10 and `qa-security/VULN-NNN/criteria.md`.>

## Observed Results (Before vs. After)

| Check / Layer | Evidence Type | Baseline Build | Candidate Build | Notes / Denial Reason |
| --- | --- | --- | --- | --- |
| `<01-control.bru>` | Live HTTP | `<status + sanitized summary>` | `<status + sanitized summary>` | `<e.g., clean 200, no leakage>` |
| `<02-rejection.bru>` | Live HTTP | `<status + sanitized summary>` | `<status + sanitized summary>` | `<confirm target field or role reason>` |
| `<Affected-layer check>` | Backend test / Before-after code review | `<pre-fix behavior/code>` | `<post-fix behavior/code>` | `<binding / state / cron / DB mode>` |

## Redacted Evidence References

- Collection parse & mock check (separate from API run): `<pass/fail summary or N/A>`
- Baseline Bruno run result (separate from verdict): `<X/Y requests passed; redacted file/log ref>`
- Candidate Bruno run result (separate from verdict): `<X/Y requests passed; redacted file/log ref>`
- Backend / code review evidence: `<test run ref / commit diff ref>`

## Remediation Verdict

- **Verdict:** `PASS` | `FAIL` | `INCONCLUSIVE`
- **Status:** `CLOSED` (PASS) | `FAILED` (FAIL) | `OPEN` (INCONCLUSIVE)
- **Rationale:** <1-3 concise sentences directly tied to observed evidence and rubric.>

## Remaining Gaps / Missing Evidence

- <List undocumented schemas, unrouted duplicate sinks, blocked controls, or missing affected-layer evidence.>
