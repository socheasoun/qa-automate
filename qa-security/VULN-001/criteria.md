# VULN-001 sign-off criteria

Report defect: raw `shopId` is concatenated into a `DB::select()` SQL string (`'AND shp.id = ' . $shopId`) in `CatalogController::getStoreByFilterCategory()` when `storeFilter=nearby`, with no integer validation and no PDO binding (§3.4).

## What these Bruno checks verify
- `01-valid-shop` — customer token, `storeFilter=nearby&shopId={{shopId}}`: 200 control on the affected route, no SQL error or stack trace leaked.
- `02-omitted-shop` — the optional `shopId` may be omitted: 200, no leakage. Pairs the rejection cases with a valid control.
- `03-fractional-shop` — `shopId=1.5` is rejected with 400/422, which is the §3.10 "non-integer `shopId`" row reduced to a benign value, and nothing leaks.
- `04-no-token` — 401 from `auth:api`; `05-wrong-role` — 403 from `is.customer`. Both are access-control controls only.
- Every request also asserts the response body contains no `SQLSTATE`, `SQL syntax`, `PDOException`, `QueryException`, `Illuminate\Database`, stack-trace or `mysqli` text. On a baseline build a malformed `shopId` reaching the concatenated query can surface exactly this text; a validating or binding build cannot.

## What they cannot verify (gaps)
- Returned data correctness (which shops are returned for the seeded coordinates and `shopId`): no response schema is documented, so field-level assertions are not written. Record as a gap, do not guess fields.
- SQL parameter binding at the model/DB layer: HTTP status cannot show this. §3.9 requires `AND shp.id = ?` with `(int) $request->shopId` appended to the bindings array; only code review or a backend test shows that.
- The §3.10 "SQL syntax characters in `shopId`" row is deliberately not sent as a request. No exploit payload is placed in this collection; the leakage assertion plus the 400/422 integer check are the benign substitutes.
- The unrouted duplicates `ecommerce/v2/homeController.php:480-494` and `ecommerce/homeController.php:577-590` (§3.3) are unreachable over HTTP and must be reviewed in source separately.
- `own.account` and least-privilege MySQL grants (§3.9 defence-in-depth) are out of scope for these requests.

## Verdict rules
- PASS only if: baseline demonstrates the defect AND candidate corrects it AND all controls pass, with affected-layer evidence (before/after code review or backend regression test showing `shopId` is bound, not concatenated). HTTP-green alone is not PASS.
- FAIL if: candidate evidence shows the defect remains (e.g. a leakage assertion fires, or an injection-class input changes results) or a required behavior regressed (valid shop or omitted-`shopId` control no longer returns 200, or the auth/role denials weaken).
- INCONCLUSIVE otherwise (missing baseline, no backend/affected-layer evidence, mock-only). Name the missing evidence.
