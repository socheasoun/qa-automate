# Bruno Request Conventions (`qa-security`)

## Folder & File Naming

- One folder per finding: `qa-security/VULN-NNN/` matching `VULN-NNN.html`.
- Request files: zero-padded sequence prefix + concise kebab-case name, e.g. `01-valid-shop.bru`, `02-omitted-shop.bru`.
- Every `VULN-NNN/` folder must contain a `criteria.md` file alongside its `.bru` requests.

## Required Request Structure

```bru
meta {
  name: Human-readable request name
  type: http
  seq: 1
}

get {
  url: {{baseUrl}}/api/...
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
  test("Expected status check", () => {
    expect(res.getStatus()).to.equal(200);
  });
  test("No SQL error or stack trace leaks", () => {
    const b = res.getBody();
    const text = typeof b === "string" ? b : JSON.stringify(b == null ? "" : b);
    expect(text).to.not.match(/SQLSTATE|SQL syntax|syntax error|PDOException|QueryException|Illuminate\\Database|Fatal error|Stack trace|ORA-[0-9]|mysqli|supplied argument is not a valid/i);
  });
}
```

## Safety & Design Rules

- **Credentials:** Use only `{{customerToken}}`, `{{adminToken}}`, or `{{nonCustomerToken}}` in `auth:bearer`. Never embed raw tokens or `Bearer ` prefixes.
- **Unauthenticated controls:** Use `auth: none` and remind operators to clear host session cookies before running.
- **No redirects:** Always set `followRedirects: false` so auth redirects do not mask status codes.
- **Write routes (`POST`/`PUT`/`DELETE`):** Send empty body `{}` for access-control checks so no records are created or mutated. Do not send valid write payloads in this collection.
- **Benign inputs only:** Never include SQLi/PoC payloads (`UNION SELECT`, `OR 1=1`, `SLEEP(`, `BENCHMARK(`, stacked queries, etc.). Use benign validation or literal-quoting inputs instead.
- **Schema discipline:** Do not assert undocumented response body field names. Record missing response schemas as gaps in `criteria.md`.
