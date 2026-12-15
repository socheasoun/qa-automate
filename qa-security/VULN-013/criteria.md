# VULN-013 sign-off criteria

Report defect: unauthenticated `search` is concatenated into a raw `LIKE '%...%'` fragment in `productByCategoryModel::getDataSearchProduct()` and executed by `paginationModel::showPage()` via `DB::select($query . ...)` with no bindings array; `str_replace(' ', '', $search)` removes spaces only and does not escape quotes (§3.4, §3.8).

## What these Bruno checks verify
- `01-ordinary-public-search` — `search=rice` without a token: 200 control on the affected public route, no leakage.
- `02-search-over-limit` — search text over 100 characters: 422, the §3.9/§3.10 `nullable|string|max:100` length guard.
- `03-apostrophe-search` — `search=O'Brien Rice`, an ordinary product name containing one apostrophe, not an injection payload: 200 and no leakage. Rationale: on a build that fails to bind or escape, the apostrophe terminates the `LIKE '%...%'` literal and yields a 500 with an SQL error that the leakage assertion catches; on a correctly parameterised build the same request returns 200 cleanly. This is the closest honest build-discriminator for the quote-break class without any exploit logic.
- Every request also asserts the body contains no `SQLSTATE`, `SQL syntax`, `PDOException`, `QueryException`, `Illuminate\Database`, stack-trace or `mysqli` text.

## What they cannot verify (gaps)
- Returned data correctness (which products match the search text): no response schema is documented, so field-level assertions are not written. Record as a gap, do not guess fields. The §3.10 expectation "treated as a literal; no cardinality change" therefore stays unverified at HTTP level.
- SQL parameter binding at the model/DB layer: HTTP status cannot show this. §3.9 requires the `whereRaw("... LIKE ?", ["%{$searchTerm}%"])` pattern and a bindings array threaded through `paginationModel::showPage()`; only code review or a backend test shows that.
- The §3.10 UNION and time-based rows are deliberately not sent. No exploit payload is placed in this collection, so neither extra-column disclosure nor response-delay behaviour is measured here.
- `showPage()` is shared by many report and search methods (§3.8); fixing this one route does not fix the helper. Review the other callers separately.
- Least-privilege DB grants (§3.9) are out of scope for these requests.

## Verdict rules
- PASS only if: baseline demonstrates the defect AND candidate corrects it AND all controls pass, with affected-layer evidence (before/after code review or backend regression test showing the search term is bound, not concatenated). HTTP-green alone is not PASS.
- FAIL if: candidate evidence shows the defect remains (e.g. the apostrophe request returns a 500 or a leakage assertion fires, or an injection-class input changes results) or a required behavior regressed (ordinary search no longer returns 200, or the 100-character guard stops rejecting).
- INCONCLUSIVE otherwise (missing baseline, no backend/affected-layer evidence, mock-only). Name the missing evidence.
