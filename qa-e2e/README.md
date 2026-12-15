# QA End-to-End Testing (`qa-e2e`)

`qa-e2e/` is both the **`qa-e2e` Agent Skill folder** ([`SKILL.md`](SKILL.md)) and the grouped Bruno E2E API collection (`bruno.json`), paired with **Playwright MCP** browser automation for end-to-end UI, workflow, contract, and data-persistence testing.

Open the `qa-e2e` folder as **one collection** in Bruno and select **Local** when running API/workflow checks alongside Playwright MCP browser scenarios.

## Agent Skill workflow ([`SKILL.md`](SKILL.md))

1. **Plan & Author** — Clarify target app/environment, define UI + API E2E scenarios, and author `E2E-NNN-*` Bruno requests and `scenarios.md` (`references/scenario-template.md`, `references/bru-e2e-conventions.md`).
2. **Validate & Mock-Check** — Run `scripts/validate-e2e-collection.ps1` to parse the `qa-e2e` Bruno collection, lint secret hygiene, and run expected vs. incorrect mock-assertion checks.
3. **Browser UI E2E (Playwright MCP)** — Explore the web app and execute real browser UI scenarios using accessible locators and state verification (`references/playwright-mcp-rules.md`).
4. **API E2E (Bruno)** — Run paired Bruno API requests to verify endpoints, auth/authz, and UI-to-API data persistence (`references/bruno-e2e-checklist.md`).
5. **Investigate & Report** — Triage application defects vs. script/tool/environment issues (`references/defect-triage.md`) and deliver an evidence-based report (`references/e2e-report-template.md`).

## Environment & credentials setup

- `appUrl`: Target web application base URL for Playwright MCP browser sessions (without a trailing slash).
- `baseUrl`: Target API base URL for Bruno requests (without a trailing slash).
- `customerToken`, `adminToken`: Authorized test account tokens stored only in Bruno `Local` secrets or the gitignored root `../.env` (see `../.env.example`). Enter tokens without a `Bearer ` prefix. Never commit secrets or include credentials, cookies, or tokens in reports.

## Folder conventions

Organize E2E suites as one folder per workflow or feature area:

```text
qa-e2e/
├── SKILL.md
├── bruno.json
├── environments/
│   └── Local.bru
├── references/
├── scripts/
└── E2E-001-<flow-name>/
    ├── scenarios.md          # Acceptance criteria, UI steps, API assertions, preconditions
    ├── 01-<check>.bru        # Bruno API/state check
    └── 02-<check>.bru
```

## Suite coverage

| Suite | UI Scope (Playwright MCP) | API Scope (Bruno) | Notes |
| --- | --- | --- | --- |
| *(None added yet)* | Use `qa-e2e` (`SKILL.md` Stage 1) to onboard `E2E-001-*` | Validate with `scripts/validate-e2e-collection.ps1` | Add a row whenever a suite is created or updated |

## Safety & authorization

- Test only applications and environments the user is authorized to access.
- Prefer test or staging environments and reversible test data; never use real customer data.
- Stop and ask for explicit user authorization before destructive actions, deleting records, sending messages, submitting payments, making purchases, or changing account settings.
