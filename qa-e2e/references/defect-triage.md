# E2E Failure Triage & Status Rubric

## Test Case Status Rules

| Status | When to Use | Guardrails |
| --- | --- | --- |
| **PASS** | Test case was actually executed via Playwright MCP and/or Bruno AND its expected result was directly observed and verified | Never mark `PASS` by assumption or from mock-only parse checks |
| **FAIL** | Test case was executed and observed behavior differed from expected behavior | Record exact expected vs. actual behavior and supporting evidence |
| **BLOCKED** | Test case could not be completed (e.g., environment unreachable, missing authorized test account, MCP/CLI tool failure, or awaiting confirmation for a destructive/consequential action) | Always state the exact blocker; never silently skip |

## Root-Cause Triage Categories

Before filing a **Bug Report**, classify every failure into one of these four categories:

1. **Confirmed Application Defect** — Reproducible mismatch between expected and observed application behavior verified with clean page inspection and/or Bruno API response. File a structured Bug Report.
2. **Test-Script / Locator Problem** — Stale locator, wrong assertion, or incorrect test precondition. Re-inspect page/contract, fix test step, and re-run before concluding.
3. **Tool Failure** — Playwright MCP disconnection, browser crash, or Bruno CLI runtime error. Report accurately as a blocker/limitation; do **not** file as an application bug.
4. **Environment Issue** — Target server down, missing seed data, expired test token, or upstream sandbox outage. Record under Coverage Limitations / Blockers; do **not** label as a confirmed application bug.

## Severity Guidelines (for Confirmed Application Defects)

- **Critical:** Core workflow unusable, data corruption/loss, broken auth/authz boundary, or blocking crash with no workaround.
- **High:** Major feature broken or persistent state failure affecting primary user journeys.
- **Medium:** Partial workflow defect, incorrect validation/error handling, or functional bug with a reasonable workaround.
- **Low:** Minor UI, copy, or cosmetic inconsistency with minimal workflow impact.
