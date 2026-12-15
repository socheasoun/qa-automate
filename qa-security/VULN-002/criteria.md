# VULN-002 sign-off criteria

Report defect: `listId` is `json_decode()`d and the resulting elements are `implode(',')`d straight into two `orderByRaw()` expressions in `CatalogController::getStoreCategory()` — no `intval` filter, no `SqlValue::intList()`, no `?` placeholders — so a string element becomes executable SQL inside `ORDER BY` (§3.4, §3.5).

## What these Bruno checks verify
- `01-valid-list` — customer token, `listId=[3,1,2]`: 200 control on the affected route, no leakage.
- `02-empty-list` — `listId=[]`: 200, the §3.10 fallback-to-default-ordering row at status level, no leakage.
- `03-invalid-json` — `listId=not-json`: 400/422, rejected cleanly.
- `04-fractional-id` — `listId=[1.5]`: 400/422, non-integer element rejected.
- `06-string-element` — `listId=["1abc"]`: 400/422. This is the report's own §3.10 "string element in JSON array" row, which is the case that reaches the `orderByRaw()` interpolation; the earlier files covered only fractional and malformed input.
- `05-no-token` — 401 from `auth:api`; access control only.
- Every request also asserts the body contains no `SQLSTATE`, `SQL syntax`, `PDOException`, `QueryException`, `Illuminate\Database`, stack-trace or `mysqli` text. A baseline build that interpolates `1abc` into `FIELD(id, ...)` can emit that text; a filtering or binding build cannot.

## What they cannot verify (gaps)
- Returned data correctness (which categories are returned and in what order): no response schema is documented, so field-level assertions are not written. Record as a gap, do not guess fields. The §3.10 expectation "categories sorted with IDs 1,2,3 prioritized" therefore stays unverified.
- SQL parameter binding at the model/DB layer: HTTP status cannot show this. §3.9 requires per-element integer filtering plus `?` placeholders passed as the second `orderByRaw()` argument; only code review or a backend test shows that.
- Whether a 400/422 is actually about `listId` rather than another required field (e.g. `serviceType`): the status alone does not prove the target field was validated. Capture the validation message in evidence.
- The duplicate sinks in `ecommerce/v2/homeController.php` and `ecommerce/homeController.php` (§3.9) are unrouted and must be reviewed or deleted in source separately.

## Verdict rules
- PASS only if: baseline demonstrates the defect AND candidate corrects it AND all controls pass, with affected-layer evidence (before/after code review or backend regression test showing each `listId` element is bound, not concatenated). HTTP-green alone is not PASS.
- FAIL if: candidate evidence shows the defect remains (e.g. a leakage assertion fires, or an injection-class input changes results or ordering) or a required behavior regressed (valid or empty list no longer returns 200, or ordering by prioritized IDs breaks).
- INCONCLUSIVE otherwise (missing baseline, no backend/affected-layer evidence, mock-only). Name the missing evidence.
