# Verdict Decision Rubric

Every finding receives **one** remediation verdict: `FAIL`, `PASS`, or `INCONCLUSIVE`.

## Decision Gate

| Condition | Verdict | Notes |
| --- | --- | --- |
| Reliable candidate evidence shows the reported defect still occurs (e.g., SQL error leaks, unescaped/concatenated query remains, invalid input accepted) OR a required positive control/auth behavior regressed | **FAIL** | State the exact behavior that failed. An unrelated error (e.g., broken local env or missing fixture) is NOT a vulnerability — resolve or mark `INCONCLUSIVE`. |
| Baseline demonstrates the relevant defect (or comparable pre-fix source/test defect for source-only findings) AND candidate corrects it AND all required HTTP controls pass AND required affected-layer evidence is present | **PASS** | Label source-only / backend-test / live-HTTP evidence accurately. Green Bruno HTTP checks alone can **never** yield `PASS`. |
| Missing baseline run, blocked controls, `403` masked by `portal.ip`, `422` caused by an unrelated required field, mock-only results, missing response schema without fixture verification where required, or missing backend/affected-layer evidence | **INCONCLUSIVE** | Explicitly name every missing piece of evidence and leave the finding **OPEN**. |

## Separation Rules

1. **Test checks vs. API runs:** Collection parse and mock-assertion results prove only that `.bru` files and assertions work as written — never count them as API evidence.
2. **Bruno run result vs. Remediation verdict:** Always report the Bruno HTTP pass/fail summary in its own field, separate from the finding's `PASS` / `FAIL` / `INCONCLUSIVE` remediation verdict.
3. **No guessing:** If a response schema is undocumented, record the missing field verification as a gap rather than asserting guessed field names.
