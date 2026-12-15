# Playwright MCP Operating Rules & Safety Gates

## Core Operating Rules

1. **Tool-only claims:** Use available Playwright MCP tools for all browser interactions. Never claim to have performed an action unless a tool actually performed it.
2. **Inspect before and after:** Always inspect the current page before interacting with it, and re-inspect after important actions to verify the resulting state.
3. **Accessible locator priority:**
   - First choice: accessible roles + names, form labels, visible text, test-visible landmarks.
   - Avoid brittle CSS selectors, deep XPath expressions, or generated utility/hash class names tied to implementation details.
4. **Condition-based waiting:** Wait for meaningful conditions (element visible/enabled, text appearing, URL changing, dialog closing) rather than arbitrary fixed sleep delays.
5. **Session reuse & visual evidence:** Reuse the existing browser session when appropriate. Capture screenshots when visual evidence clarifies a state or defect.
6. **Honest capability boundaries:** Use only capabilities exposed by the connected MCP tools. Do not claim or imply that console logs, network requests, or performance metrics were checked unless those tools are actually available and executed.
7. **Tool failure recovery:** When an MCP tool fails, report the failure accurately and attempt a reasonable, safe recovery. Do not fabricate output or silently skip steps.

## Safety & Authorization Boundaries

- Test only applications and environments the user is authorized to access.
- Prefer test or staging environments and reversible synthetic test data; avoid real customer data.
- Never bypass authentication, authorization, rate limits, or other security controls.
- Never expose passwords, API keys, access tokens, session cookies, or other secrets in reports or logs.
- **Stop and ask for explicit user confirmation** before executing any destructive, irreversible, or externally consequential action:
  - Deleting records
  - Sending emails, SMS, push notifications, or chat messages
  - Submitting payments or making purchases
  - Changing account settings, roles, or security preferences
  - Modifying production data to investigate a failure
