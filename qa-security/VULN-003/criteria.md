# VULN-003 sign-off criteria

Report defect: Three admin routes (`transactionDetail`, `dispatchTransactionDetail`, `adjustment`) pass an unvalidated `orderDetailId` into `driverModel::indexOrderDetail()`, where §3.4 shows it concatenated raw into `$condition2 = "AND sod.id = $orderDetailId"` while `$sellOrderId` is bound with `?`, and the `catch` returns `$ex->getMessage()` to the client — so the fix belongs in the three controllers (validation) and the model (binding plus error handling).

## What these Bruno checks verify
- `01`, `06`, `07`: valid positive control with a seeded express order on each of the three affected routes; a fixed build must still return 200 and not regress the success path (§3.10 "Valid express order detail").
- `02`, `03`, `04`: a fractional `orderDetailId` is rejected with 400/422 on each route, matching §3.10 "Non-integer orderDetailId … Rejected by validator on all 3 endpoints".
- `05`: a valid customer token is refused on the admin route (§3.10 "Non-admin role").
- `08`: an unauthenticated request is refused with 401/403 (§3.10 "Unauthenticated").
- Every request additionally asserts the response carries no SQL error text or stack trace, covering the §3.4 `$ex->getMessage()` leak and §3.10 "no SQL error leaked".

## What they cannot verify (gaps)
- Returned data correctness / matching records: no response schema is documented; field-level assertions are not written. Record as a gap. §3.10 expects "Returns matching order detail row" — confirm the detail rows against fixtures out of band.
- SQL parameter binding at the model/DB layer: HTTP status cannot show this. The §3.9 fix (`$bindings[]` with an `AND sod.id = ?` placeholder) needs code review or a model-level test.
- For admin routes: a 403 may come from the portal.ip IP allowlist, not role enforcement. Confirm the denial reason out of band. §3.10 lists separate "Non-allowlisted IP" and "Non-admin role" cases that both return 403 and are indistinguishable by status alone; the IP case is not exercised here.
- A 400/422 may be raised for a different missing or malformed field rather than for `orderDetailId` itself; check the validation message, not just the status.
- The leakage regex is a fixed denylist over a schema-independent string dump. It can miss a reworded driver error and cannot prove errors are handled correctly, only that these markers are absent.

## Verdict rules
- PASS only if: baseline demonstrates the defect AND candidate corrects it AND all controls pass, with affected-layer evidence (before/after code review or backend test showing the id is bound, not concatenated). HTTP-green alone is not PASS.
- FAIL if: candidate evidence shows the defect remains or a required behavior regressed (for example a valid control on any of the three routes stops returning 200).
- INCONCLUSIVE otherwise (missing baseline, IP-gate-masked role check, no backend evidence, mock-only). Name the missing evidence.
