# VULN-006 sign-off criteria

Report defect: `POST /api/backend/notification` stores a `receiver` validated only as `required` (no role allowlist), and the data layer later interpolates those stored values raw into `AND UPPER(user_role) IN ('$receiverRoles')` — a second-order (stored) SQL injection in `notificationModel::indexDataNotificationAutomate()` (§3.4: `app/Models/backend/notificationModel.php:43-81`, reached from `app/Console/Commands/automateNotification.php:41`).

## What these Bruno checks verify

- `01-no-token.bru` — `POST /api/backend/notification` with no token and an empty JSON body `{}`: confirms the route still refuses unauthenticated callers (401/403), matching §3.10's unauthenticated control. The empty body guarantees no notification row is created even if the denial regresses.
- Every request also asserts "No SQL error or stack trace leaks": the response body carries no `SQLSTATE`, `SQL syntax`, `PDOException`, `QueryException`, `Illuminate\Database`, `Fatal error` or `Stack trace` text. This catches a build that answers with a raw database error instead of a clean rejection.
- Status-only evidence: §3.5 records that this finding is static source analysis only — no live request or cron run was performed, so the Bruno run is a control, not a reproduction.

## What they cannot verify (gaps)

- **The injection does not fire at the HTTP response.** The sink runs later, in the scheduled `autoscript:notification` cron job (§3.4), after the row is stored. Nothing observable at `POST /notification` distinguishes a vulnerable build from a fixed one.
- **No allowlist check is exercised.** §3.10 expects `receiver` outside the allowlist to be rejected with 400/422 and a valid `receiver=CUSTOMER` to return 200. Both need an admin token on an IP-allowlisted portal and send real write data, which these checks deliberately do not do.
- **No storage or processing evidence.** The §3.10 case "cron with special characters in DB row" requires seeding a synthetic `notification` row and running the job; it cannot be reached over HTTP.
- **No response schema exists**, so no assertion can confirm which users or tokens the job selected, or that a stored row was rejected rather than silently accepted.
- PASS therefore requires backend evidence that `receiver` is validated against the allowlist in `storeNotificaiton()`/`updateNotification()` (§3.9: `in:CUSTOMER,DRIVER,MERCHANT,ADMIN,ALL`) **and** bound in the notification model (`whereIn()`/`?` placeholders, including the currently uncalled `sendNotificationFirebaseToken()`), exercised end to end with a fake delivery service and outbound integrations disabled. HTTP checks cannot reach that layer.

## Verdict rules

- PASS only if: baseline demonstrates the defect AND candidate corrects it AND all controls pass, with affected-layer evidence. HTTP-green alone is not PASS.
- FAIL if: candidate evidence shows the defect remains or a required behavior regressed.
- INCONCLUSIVE otherwise. Name the missing evidence.
