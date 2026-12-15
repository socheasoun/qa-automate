# VULN-004 sign-off criteria

Report defect: `POST /api/backend/promotionList` accepts unvalidated nested `merchantId.*.product.*.id` values, and §3.4 shows `promotionModel::storeDataPromotionList()` interpolating `$productId` straight into `SELECT insert_promotion_code_detail($promotion_code_id, $productId, $createBy)` even though the sibling `insert_promotion_code_` call on line 585 binds all 23 parameters — so the fix belongs in the controller (nested array validation) and the model (positional bindings).

## What these Bruno checks verify
- `01`: a valid customer token is refused on the admin route with an empty body, matching §3.10 "Non-allowlisted IP / non-admin … Blocked by portal.ip / is.admin".
- `02`: an unauthenticated request is refused with 401/403. §3.10 does not list an explicit unauthenticated row for this report; the check is added from the `auth:api` middleware in §3.4 and is treated as a middleware control, not a report case.
- Both requests assert the response carries no SQL error text or stack trace.
- Both send an empty JSON body `{}` only, so the collection never creates a promotion or promotion-code detail row.

## What they cannot verify (gaps)
- Returned data correctness / matching records: no response schema is documented; field-level assertions are not written. Record as a gap.
- SQL parameter binding at the model/DB layer: HTTP status cannot show this. The §3.9 fix (`insert_promotion_code_detail(?, ?, ?)` with `(int)` casts) needs code review or a model-level test.
- For admin routes: a 403 may come from the portal.ip IP allowlist, not role enforcement. Confirm the denial reason out of band.
- For write routes (004, 005): denial before the handler covers access control only. Authorized-input validation and the resulting DB state require backend regression tests (the collection deliberately sends no valid write data).
- The §3.10 positive case ("Valid item-scoped promotion", 200, details created cleanly) and the nested rejection case ("Non-integer `product[].id`", 400/422) are both unexercised here: either would require posting real promotion data and creating records, which this collection forbids. Cover both with backend tests over the §3.9 rules, including `merchantId.*.product.*.id`.
- The MySQL routine `insert_promotion_code_detail` and the `promotion_code_detail` table are not inspected; confirm no row is written on a rejected request.

## Verdict rules
- PASS only if: baseline demonstrates the defect AND candidate corrects it AND all controls pass, with affected-layer evidence (before/after code review or backend test showing the id is bound, not concatenated). HTTP-green alone is not PASS.
- FAIL if: candidate evidence shows the defect remains or a required behavior regressed (for example valid item-scoped promotion creation stops working).
- INCONCLUSIVE otherwise (missing baseline, IP-gate-masked role check, no backend evidence, mock-only). Name the missing evidence; with access-control checks only, this report cannot reach PASS from Bruno alone.
