VERDICT: CHANGES_REQUIRED

C1: resolved
C2: resolved
C3: resolved
C4: resolved
C5: resolved
C6: resolved
C7: resolved
C8: resolved
C9: resolved
C10: resolved
C11: resolved

CR1. minor - C:/Users/maxth/ledgr-wt/cut29-review/tests/claims.yml:5448 and C:/Users/maxth/ledgr-wt/cut29-review/dev/test_cut/ws52/mapping/publication.csv:15 still promise the pin's exact duckdb class chain and message. LTB-0716 now correctly asserts only duckdb_error under the integrator settlement, and refusals.csv contains no duplicate-publication records. A changed duckdb message therefore passes despite the advertised claim. Keep the settled test; update the claim, oracle and mapping to class-only, correct the same stale record assertion in C:/Users/maxth/ledgr-wt/cut29-review/dev/test_cut/ws52/reports/C.md:217, and regenerate the claims index.
