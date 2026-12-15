# Pre-Run Safety & Parity Checklist

Verify every row before executing `qa-security/` against a local API build:

| Check | Requirement |
| --- | --- |
| Target environment | Disposable, isolated local API only (never production or shared live data) |
| Seeded fixtures | Dummy records seeded for `shopId`, `latitude`, `longitude`, `expressOrderId`, `expressOrderDetailId` |
| Outbound integrations | Push notifications, SMS, email, payment hooks, and cron notification workers disabled |
| Secrets hygiene | `customerToken`, `adminToken`, `nonCustomerToken` stored only in Bruno `Local` secrets or gitignored root `.env` without `Bearer ` prefix |
| Cookie isolation | Saved session cookies cleared for the local host so `auth: none` stays unauthenticated |
| Portal IP allowlist | Admin-route runs originate from an allowlisted local origin so `portal.ip` does not mask `is.admin` role checks |
| Build parity | Identical test revision, roles, environment config, and freshly reset fixtures for both baseline and candidate runs |
| Build identifiers | Record baseline build ID (commit SHA / tag), candidate build ID, and QA collection revision before starting |
| Redaction | Strip all `Authorization` headers, tokens, cookies, and personal data from saved logs and evidence artifacts |
