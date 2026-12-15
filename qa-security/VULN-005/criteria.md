# VULN-005 sign-off criteria

Report defect: `POST /api/backend/assignDriver` validates `orderId` as `required` without `|integer` (§3.4, controller line 200), and the raw value reaches `sellOrderModel::pushAssignNewOrder()`, which interpolates it into `WHERE so.id = $orderId` on lines 1473 and 1504 while the else branch on line 1544 uses a bound `?`; line 1557 returns `$th->getMessage()`. The fix belongs in `orderListController::indexDriverDispatchAssign()` (validation) and `sellOrderModel::pushAssignNewOrder()` plus sibling `push*` methods (binding and error handling).

## What these Bruno checks verify
- `01`: a valid customer token is refused on the admin route with an empty body, matching §3.10 "Non-admin / external IP … Blocked by portal.ip / is.admin".
- `02`: an unauthenticated request is refused with 401/403. §3.10 does not list an explicit unauthenticated row; the check is added from the `auth:api` middleware in §3.4 and is treated as a middleware control, not a report case.
- Both requests assert the response carries no SQL error text or stack trace, covering the §3.4 line 1557 `$th->getMessage()` leak.
- Both send an empty JSON body `{}` only, so the collection never assigns a driver or mutates an order.

## What they cannot verify (gaps)
- Returned data correctness / matching records: no response schema is documented; field-level assertions are not written. Record as a gap.
- SQL parameter binding at the model/DB layer: HTTP status cannot show this. The §3.9 fix (`WHERE so.id = ?` with `[(int) $orderId]` in both express branches) needs code review or a model-level test.
- For admin routes: a 403 may come from the portal.ip IP allowlist, not role enforcement. Confirm the denial reason out of band.
- For write routes (004, 005): denial before the handler covers access control only. Authorized-input validation and the resulting DB state require backend regression tests (the collection deliberately sends no valid write data).
- The §3.10 positive case ("Valid assignment", 200, order assigned cleanly) and the rejection case ("Non-integer `orderId` / `driverId`", 400/422) are both unexercised here: either would require posting real assignment data and mutating an order, which this collection forbids. Cover both with backend tests over the §3.9 rules.
- `SqlValue::int($orderId)` at orderListModel line 8751 sanitizes only that local expression and does not overwrite `$orderId`, so the express path reached at line 8851 stays exposed. Reaching that path depends on the `ntf_personal_info` lookups described in §3.5 and cannot be driven from HTTP status; require model-level evidence for both the express and else branches.
- Keep notification workers and outbound integrations disabled: assignment triggers push delivery.

## Verdict rules
- PASS only if: baseline demonstrates the defect AND candidate corrects it AND all controls pass, with affected-layer evidence (before/after code review or backend test showing the id is bound, not concatenated). HTTP-green alone is not PASS.
- FAIL if: candidate evidence shows the defect remains or a required behavior regressed (for example valid driver assignment stops working).
- INCONCLUSIVE otherwise (missing baseline, IP-gate-masked role check, no backend evidence, mock-only). Name the missing evidence; with access-control checks only, this report cannot reach PASS from Bruno alone.
