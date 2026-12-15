# E2E Test Report — <Suite / Objective>

## Test summary

- **Application:** `<Name or URL>`
- **Environment:** `Local` | `Development` | `Staging` | `Production` | `Unknown`
- **Objective:** `<What was tested across UI (Playwright MCP) and/or API (Bruno)>`
- **Execution status:** `Completed` | `Partially completed` | `Blocked`

## Test cases

| Test Case ID | Scenario | Expected Result | Actual Result | Status | Evidence |
| --- | --- | --- | --- | --- | --- |
| `E2E-001-01` | `<What was tested>` | `<Expected behavior>` | `<Observed behavior>` | `PASS` / `FAIL` / `BLOCKED` | `<Screenshot path or concise redacted Playwright/Bruno details>` |

*(If Bruno collection parse/mock checks were run after editing `.bru` files, note them separately here as **Collection Parse & Mock Check** — never count them as live PASS test cases.)*

## Bug reports

*(Include one block per confirmed or reproducible application issue. Do not label an issue as a confirmed application bug when evidence points only to an automation or environment failure.)*

### Bug 1: `<Short description of the problem>`

- **Title:** `<Short description of the problem>`
- **Severity:** `Critical` | `High` | `Medium` | `Low` — `<brief basis>`
- **Environment:** `<Where it occurred>`
- **Preconditions:** `<Required setup or account state>`
- **Steps to reproduce:**
  1. `<Step 1>`
  2. `<Step 2>`
- **Expected result:** `<What should happen>`
- **Actual result:** `<What happened>`
- **Evidence:** `<Screenshot or relevant tool-observed details (redacted)>`

## Final result

- **Total test cases:** `<N>`
- **Passed:** `<N>`
- **Failed:** `<N>`
- **Blocked:** `<N>`
- **Important defects:** `<Concise list or None>`
- **Coverage limitations:** `<Untested scopes, environmental limits, unsupported telemetry, or unapproved consequential steps>`
- **Recommended next steps:** `<Concrete actions>`
