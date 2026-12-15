# VULN-012 sign-off criteria

Report defect: the chat write path concatenates request-derived ids straight into raw SQL instead of binding them (§3.4: `storeDataChatMessage` L136-191 with `$sender`/`$recipientId`, `updateDataChatMessage` L1585/1592/1596/1603, `updateDataChatMessageV2` L1660/1685/1687/1694, `destroyDataChatMessage` L1537/1542 in `app/Models/backend/chatMessageModel.php`). The defect is at the model/data layer; it is latent because upstream guards currently keep the values integral.

## What these Bruno checks verify

- `01-no-token-create.bru` — `POST /api/backend/chatMessage`, no token, empty JSON body `{}`: unauthenticated write is refused (401/403), the §3.10 case 7 control.
- `02-no-token-update.bru` — `PUT /api/backend/chatMessageV2`, no token, empty body: same control on the V2 update sink.
- `03-no-token-legacy-update.bru` — `PUT /api/backend/chatMessage`, no token, empty body: same control on the V1 update sink.
- All three assert "No SQL error or stack trace leaks": the denial body carries no `SQLSTATE`, `SQL syntax`, `PDOException`, `QueryException`, `Illuminate\Database`, `Fatal error` or `Stack trace` text, so the rejection is a clean auth denial rather than a database error.
- Empty bodies mean no valid write data is sent, so no chat row is created or modified on either build.

## What they cannot verify (gaps)

- **These denials do not test the finding.** §3.2/§3.4 state the raw-SQL model methods are already blocked by the `own.chat` middleware (`IsOwnChat.php` L43-50, `ctype_digit()` → `abort(403)`) plus the controllers' `'id' => ['required','integer']` validation, so both builds deny the same unauthenticated/malformed request identically. An HTTP denial on both builds does **not** prove the model-layer fix; it only confirms the existing guards still stand.
- **PASS requires model-level evidence**: a unit test that calls the data methods directly with the guard removed (§3.10 case 5 — e.g. `destroyDataChatMessage($r, "1 OR 1=1")`) and shows the value is bound, not concatenated — treated as id `1` / no rows, with no injection and no SQL error. §3.9 is explicit: do not rely on the middleware alone as the fix; bind at the query (`?` placeholders with `(int)` casts, or the query builder).
- **Authenticated ownership and validation are not exercised.** §3.10 cases 1, 2, 3, 4 and 6 (authorised numeric delete of only id 123, route-id and body-id rejections, cross-conversation 403) all need a seeded member account and a conversation fixture; they cannot be reached without defeating the guards, so no request here uses a customer or admin token.
- **The delete route is not covered at all** (`DELETE /api/backend/chatMessage/{id}`), because any meaningful case for it requires an authenticated member and a real message id.
- **No response schema exists**, so nothing asserts which conversation or message a response described; §3.5's illustrative `{ "message": "" }` body is expected-outcome text derived from middleware code, not an observed runtime result, and must not be turned into a field assertion.
- Also missing: the §3.9 regression test that fails if any chat route is registered without `own.chat`.

## Verdict rules

- PASS only if: baseline demonstrates the defect AND candidate corrects it AND all controls pass, with affected-layer evidence. HTTP-green alone is not PASS.
- FAIL if: candidate evidence shows the defect remains or a required behavior regressed.
- INCONCLUSIVE otherwise. Name the missing evidence.
