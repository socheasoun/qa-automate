# VULN-007 sign-off criteria

Report defect: `GET /api/backend/orderList` builds raw SQL with PHP `addslashes()` across 28 filter clauses instead of PDO bindings (§3.4: `app/Models/backend/orderListModel.php:1089-1253`, route `routes/admin/backend.php:144`), which fails entirely when MySQL runs with `NO_BACKSLASH_ESCAPES`; the report also inventories 11 unrouted/latent raw-SQL methods in `app/` (§3.3).

## What these Bruno checks verify

- `01-ordinary-order-search.bru` — admin `GET /orderList?search=TESTORDER`: the route still answers 200 for ordinary search text, so the endpoint is reachable and the later apostrophe result is comparable.
- `02-apostrophe-search.bru` — admin `GET /orderList?search=O%27Brien`: an ordinary surname containing one apostrophe, not an injection payload. This is the closest honest build-discriminator without exploit logic. Under a broken build with `NO_BACKSLASH_ESCAPES` enabled, `addslashes()` leaves the quote able to close the literal, so a plain name can produce a 500 with a SQL error; a parameterised build returns 200 and treats the apostrophe as literal text. The check asserts `200` and the leakage assertion catches the error text.
- Both requests assert "No SQL error or stack trace leaks": the body carries no `SQLSTATE`, `SQL syntax`, `PDOException`, `QueryException`, `Illuminate\Database`, `Fatal error` or `Stack trace` text. §3.10 expects "HTTP 200; literal match only, zero SQL syntax errors even with `NO_BACKSLASH_ESCAPES` enabled in test DB".

## What they cannot verify (gaps)

- **Runtime impact is conditional on database configuration.** §3.1/§3.5 make exploitability depend on MySQL `NO_BACKSLASH_ESCAPES` (or a non-UTF8 multibyte client charset); `config/database.php:55-59` sets `utf8mb4` with `strict => false` and no explicit mode override. Record the DB config used for both runs — `SELECT @@GLOBAL.sql_mode, @@SESSION.sql_mode;` and the client charset. A 200 under default `sql_mode` proves nothing about the defect, because `addslashes()` happens to hold there.
- **The report also lists many unrouted/latent raw-SQL sinks** (§3.3: `User::loginCashier`, `groceryModel::getDataViewAllPromotion`/`getDataProductByCategory`/`getDataPromotionPageV2`, `shopModel::getDataShop`, `commissionModel::filterDataMerchant`, `Promotion::indexDataPromotion`, `ecommerce\v2\responseController::pagination`, `pusherController::updateNotification`, `homeModel::getDataSearchProduct`, `StoreService::getProductBySubCategory`). These have no route, so Bruno cannot reach them; review them in source separately. The Bruno check only touches the one routed endpoint.
- **No parameter-binding evidence.** A 200 does not show that values stay separate from SQL text. §3.9 requires the refactor to Query Builder bindings (matching the already-parameterised `indexDataOrderListV2()`) or `SqlValue::str()`, plus the CI static-analysis rule that finds zero `addslashes(` in SQL construction.
- **No response schema exists**, so nothing asserts that `O'Brien` matched literally and returned the expected seeded orders rather than an empty or over-broad result set. Record that gap instead of guessing field names.
- The admin portal IP allowlist (`portal.ip`) can mask the result: a denial from the wrong origin is not evidence about SQL handling.

## Verdict rules

- PASS only if: baseline demonstrates the defect AND candidate corrects it AND all controls pass, with affected-layer evidence. HTTP-green alone is not PASS.
- FAIL if: candidate evidence shows the defect remains or a required behavior regressed.
- INCONCLUSIVE otherwise. Name the missing evidence.
