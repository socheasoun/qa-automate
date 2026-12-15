# QA Test Reports (`reports/`)

This directory stores redacted, evidence-based QA test reports produced during `qa-security/` and `qa-e2e/` runs, synchronized with the root tracker [`../TESTING-PROGRESS.md`](../TESTING-PROGRESS.md).

## Directory Layout

| Path | Contents | Naming Convention |
| --- | --- | --- |
| `reports/qa-security/` | Redacted VULN sign-off reports and baseline/candidate comparison summaries (from `qa-security/references/report-template.md`) | `VULN-NNN.md` or `YYYY-MM-DD-VULN-NNN.md` |
| `reports/qa-e2e/` | Redacted Playwright MCP + Bruno E2E test and bug reports (from `qa-e2e/references/e2e-report-template.md`) | `YYYY-MM-DD-E2E-NNN-<flow>.md` |

## Agent Reporting Rules

1. **Always update both locations:** Whenever tests are executed, collections/suites change, backend evidence is collected, or verdicts change, write/update the redacted report in `reports/qa-security/` or `reports/qa-e2e/` **and** update [`../TESTING-PROGRESS.md`](../TESTING-PROGRESS.md) (**Todo**, **Changes**, and **Reports**).
2. **Strict redaction:** Never write passwords, API tokens (`customerToken`, `adminToken`, `nonCustomerToken`), cookies, `Authorization` headers, real customer PII, or raw `results*.json` dumps into `reports/`.
3. **Separate evidence types:** Keep Collection Parse & Mock Checks separate from Live Bruno/Playwright Runs, and keep Bruno Run Results separate from `qa-security` Remediation Verdicts (`PASS` / `FAIL` / `INCONCLUSIVE`).
