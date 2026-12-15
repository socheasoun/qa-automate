# Bruno E2E Request Conventions (`qa-e2e`)

## Folder & File Naming

- One folder per workflow or feature area: `qa-e2e/E2E-NNN-<kebab-name>/` (e.g., `E2E-001-checkout-flow/`).
- Request files: zero-padded sequence prefix + concise kebab-case name, e.g. `01-get-profile.bru`, `02-verify-order-created.bru`.
- Every `E2E-NNN-*` folder must include a `scenarios.md` file documenting UI + API acceptance criteria.

## Required Request Structure

```bru
meta {
  name: Verify order appears in customer history
  type: http
  seq: 1
}

get {
  url: {{baseUrl}}/api/orders
  body: none
  auth: bearer
}

headers {
  Accept: application/json
}

auth:bearer {
  token: {{customerToken}}
}

settings {
  followRedirects: false
}

tests {
  test("Returns 200 OK", () => {
    expect(res.getStatus()).to.equal(200);
  });
  test("Response does not leak unhandled server or SQL errors", () => {
    const b = res.getBody();
    const text = typeof b === "string" ? b : JSON.stringify(b == null ? "" : b);
    expect(text).to.not.match(/SQLSTATE|PDOException|QueryException|Fatal error|Stack trace|UnhandledPromiseRejection/i);
  });
}
```

## Safety & Hygiene Rules

- **Credentials:** Reference tokens via Bruno environment secret variables (`{{customerToken}}`, `{{adminToken}}`, etc.). Never embed raw tokens, passwords, API keys, or `Bearer ` prefixes in `.bru` files.
- **No redirects by default:** Set `followRedirects: false` so unexpected auth redirects do not mask HTTP status codes.
- **Reversible test data:** Clearly mark synthetic test data (e.g., `qa-e2e-test@...`). Never put real customer PII in `.bru` files.
- **State-changing requests (`POST`/`PUT`/`PATCH`/`DELETE`):** Keep them targeting disposable/test environments only, and require explicit user authorization before executing any destructive, payment, messaging, or account-altering action.
- **Schema discipline:** Assert documented response fields or verified contract properties only; do not guess undocumented fields.
