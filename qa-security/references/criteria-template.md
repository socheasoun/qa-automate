# VULN-NNN sign-off criteria

Report defect: <Concise summary of the root defect from §§3.4/3.5, exact route/controller/model/command location, and where the fix belongs per §3.9.>

## What these Bruno checks verify

- `01-<control>` — <Role, route, benign input, expected HTTP status, and §3.10 mapping.>
- `02-<rejection>` — <Role, route, benign invalid input, expected 400/422 or 401/403 status, and §3.10 mapping.>
- Every request also asserts "No SQL error or stack trace leaks": the response body carries no `SQLSTATE`, `SQL syntax`, `PDOException`, `QueryException`, `Illuminate\Database`, `Fatal error`, `Stack trace`, `ORA-*`, or `mysqli` text.

## What they cannot verify (gaps)

- Returned data correctness / matching records: <State whether response schema is documented; if unavailable, record the gap and do not guess fields.>
- Affected-layer remediation (e.g., SQL parameter binding, model/cron/DB config): <Specify exact §3.9 backend fix and required code review or backend test evidence.>
- Denial-reason ambiguity (if applicable): <Note `portal.ip` vs role `403`, or unrelated required-field `422`.>
- Unrouted/latent duplicate sinks (if any): <List exact file paths/methods from §3.3/§3.9 that require separate source review.>

## Verdict rules

- **PASS** only if: baseline demonstrates the defect AND candidate corrects it AND all controls pass, with affected-layer evidence. HTTP-green alone is not PASS.
- **FAIL** if: candidate evidence shows the defect remains or a required behavior regressed.
- **INCONCLUSIVE** otherwise (missing baseline, blocked controls, IP-masked denial, mock-only results, or missing affected-layer evidence). Name the missing evidence and leave the finding open.
