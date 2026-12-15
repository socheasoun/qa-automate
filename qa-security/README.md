# VULN Bruno regression checks (`qa-security`)

`qa-security/` is both the **`qa-security` Agent Skill folder** ([`SKILL.md`](SKILL.md)) and the grouped Bruno security regression collection. Open `qa-security` as **one collection** in Bruno and select **Local**. Run a `VULN-*` folder on its own or run the full collection. Use a disposable local API with dummy data and test accounts. Clear saved session cookies for the host so requests marked `auth: none` stay unauthenticated.

## Agent Skill workflow ([`SKILL.md`](SKILL.md))

1. **Intake & Design** — Analyze VULN report §§3.5, 3.9, 3.10, 3.12 and author/update `VULN-NNN/` requests and `criteria.md` (`references/bru-conventions.md`, `references/criteria-template.md`).
2. **Validate & Mock-Check** — Run `scripts/validate-collection.ps1` to parse the collection, lint secret/safety rules, and exercise expected vs. incorrect mock responses.
3. **Baseline vs. Candidate Run** — Execute identical checks against disposable local baseline and candidate builds (`references/run-checklist.md`) and capture redacted HTTP evidence.
4. **Affected-Layer Verify** — Collect backend SQL-binding, fixture, write-state, cron, DB `sql_mode`, and latent model evidence (`references/layer-matrix.md`).
5. **Verdict & Sign-Off** — Produce one `PASS` / `FAIL` / `INCONCLUSIVE` remediation verdict per finding, separate from the Bruno run result (`references/verdict-rubric.md`, `references/report-template.md`).

## Set credentials once

- `customerToken`: Valid customer token. Reused for customer requests and checks that a customer cannot use admin routes.
- `adminToken`: Valid admin token. Reused for admin read requests.
- `nonCustomerToken`: Valid driver or merchant token for the VULN-001 role check. A test admin token can also be used if the API recognizes it as an authenticated non-customer on that route.

Enter the secrets in Bruno (or copy the root `../.env.example` to `../.env`, which is gitignored) without a `Bearer` prefix. Never copy secret values into `.bru` files, logs, or evidence. Set `baseUrl` to your local API without a trailing slash. Set `shopId`, `latitude`, and `longitude` for a seeded nearby shop, and `expressOrderId` and `expressOrderDetailId` for a seeded express order and its detail. Run admin-route checks from an allowed origin in the local test environment. A portal IP denial can otherwise mask role checks.

## What each report's checks cover

| Report | HTTP checks | Report behavior not exercised |
| --- | --- | --- |
| VULN-001 | Customer `GET storeByFilterCategory` with `storeFilter=nearby`: valid, omitted, and fractional `shopId`; auth denials | SQL handling and returned shop IDs |
| VULN-002 | Customer `GET storeCategory`: valid, empty, malformed, fractional, and string-element `listId`; no-token denial | SQL handling and category sort order |
| VULN-003 | Admin `GET transactionDetail`, `dispatchTransactionDetail`, and `adjustment`: valid controls and fractional `orderDetailId` on all 3 routes; customer and no-token denials | SQL handling, returned detail rows, and portal IP enforcement |
| VULN-004 | `POST promotionList`: customer and no-token denials with an empty body | Nested product ID validation and promotion creation |
| VULN-005 | `POST assignDriver`: customer and no-token denials with an empty body | Order and driver ID validation and assignment |
| VULN-006 | `POST notification`: no-token denial with an empty body | Receiver validation, notification storage, and scheduled job execution |
| VULN-007 | Admin `GET orderList`: ordinary search text and apostrophe surname search | Literal matching, conditional database behavior (`NO_BACKSLASH_ESCAPES`), and unrouted code |
| VULN-012 | `POST chatMessage` and `PUT chatMessage` / `chatMessageV2`: no-token denials with empty bodies | Delete, authenticated ownership and validation checks, and model SQL handling |
| VULN-013 | Public `GET searchProduct`: ordinary search, apostrophe search, and the reported 100-character limit | Literal matching and returned product rows |

These checks use ordinary inputs and compare HTTP status codes (and error-leakage absence) with the reports' expected behavior. They do not replay the proofs of concept or verify database parameter binding. The write-route checks contain no valid write data. Keep notification workers and external integrations disabled in the local test environment.
