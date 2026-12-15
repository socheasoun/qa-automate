# Bruno E2E Pre-Run Checklist

| Check | Requirement |
| --- | --- |
| Authorized environment | Target `baseUrl` is an authorized local, development, or staging environment (never run unapproved mutating tests against production) |
| Collection validated | Any new or modified `.bru` requests passed `qa-e2e/scripts/validate-e2e-collection.ps1` before live execution |
| Secrets hygiene | Tokens stored only in Bruno `Local` `vars:secret` or gitignored root `.env` (no `Bearer ` prefix); never printed in logs or reports |
| Cookie isolation | Clear saved host session cookies when executing unauthenticated (`auth: none`) checks |
| Synthetic test data | All test inputs are clearly marked synthetic/reversible data; never use real customer data |
| Consequential action gate | Explicit user authorization obtained before running requests that delete records, send messages, submit payments, make purchases, or alter account settings |
| UI-to-API correlation | Record exact synthetic IDs/timestamps created during Playwright MCP UI steps so Bruno checks verify the right records |
| Evidence redaction | Strip `Authorization` headers, tokens, session cookies, and sensitive payloads from saved `results*.json` excerpts before reporting |
