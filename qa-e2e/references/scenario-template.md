# E2E-NNN — <Workflow Name>

- **Application:** `<App Name / {{appUrl}}>`
- **API Base:** `<{{baseUrl}}>`
- **Target Environment:** `Local` | `Development` | `Staging`
- **Authorization & Safety Notes:** `<State whether any step mutates data, requires reversible test records, or needs explicit user confirmation>`

## Preconditions & Test Data

- Authorized test account role(s): `<e.g., synthetic QA customer account>`
- Seeded / reversible fixtures: `<clearly identified synthetic test data; no real customer data>`
- Required capabilities: `<Playwright MCP browser tools + Bruno collection qa-e2e/E2E-NNN-...>`

## Test Scenarios

| Test Case ID | Layer | Scenario | Expected Result | Bruno File (if API) |
| --- | --- | --- | --- | --- |
| `E2E-NNN-01` | UI (Playwright MCP) | `<Happy path user journey>` | `<Expected navigation, visible state, success message, persistence after refresh>` | — |
| `E2E-NNN-02` | UI (Playwright MCP) | `<Validation / error state>` | `<Expected field validation error, no unintended state mutation>` | — |
| `E2E-NNN-03` | API (Bruno) | `<API contract / persistence check>` | `<Expected HTTP status, persisted state, no server error leakage>` | `01-<check>.bru` |

## Coverage Limitations & Out of Scope

- <List any flows intentionally excluded (e.g., real payment submission, outbound email/SMS, unsupported browser telemetry).>
