# R6 round-3 confirmation: N1 and N3, at 063cc915

Verdict: PASS

I read `git diff b4d4a680 063cc915` for the touched test files, `helper-shared-fixtures.R`, the
ledgers, `integrator.csv` and `claims.yml`, together with `FIX_ROUND_3.md` and
`reviews/round3-response.md`. I re-checked the ledgers by script: no merged, absorbed or narrowed
N1/N3 row has an empty `assertion`, and every code assertion exists in its target. I also re-checked
every claim's profile and source against its declaring blocks. I did not run R; the integrator
reports the whole suite passes on 063cc915.

| Re-review item | Status |
| --- | --- |
| N1-N1 (major), rule-4 store | fixed. `test-snapshot-identity.R:113-116`: `rule4_test_snapshot()` takes `path = tempfile(fileext = ".duckdb")` again, as at the base, so LTB-0249's corpus is file-backed. LTB-1448 uses `identity_memory_snapshot()` (`:145-149`, `path = ":memory:"`). |
| N1-N2, duplicate helpers | fixed. The four helpers, plus `availability_test_facts`, are defined once in `helper-shared-fixtures.R`. Each is byte-identical (md5) to every removed copy, including the copies in `test-availability-facts.R`. No other definition remains. |
| N1-N3, LCL-0234 end | fixed. `ledger/N1.csv` row `test-pit-consistency.R:1098` ends `LCL-0234:absorbed>LCL-0262` and names an assertion, matching `integrator.csv`. |
| N1-N4, `at8` IDs | fixed. `test-snapshot-open-and-trust.R:38,40,63` use `restart_snapshot`, `restart-run-1` and `restart_snapshot_clean`. Only these internal IDs changed, and the block compares the two runs only with each other. |
| N3-N1, coverage checks | fixed. `test-verification-release-gates.R:47` is the fast block LTB-2003 (LCL-2003, profile fast) with the three old checks, code unchanged. LTB-0513 keeps only the child-trace isolation in review, and LCL-0504's scope narrows back to that clause. `ledger/N3.csv` rows 135-137 point to LTB-2003. |
| N3-N2, LCL-0134/0474 | fixed. Both are recorded `kept`. |
| `integrator.csv` LCL-0547 | fixed. It now records `LCL-0547:absorbed>LCL-0252`, as N1's and N3's ledgers do. |
| N3-9, LTB-0331 profile | settled by decision D1. LTB-0331 is back to fast, and LCL-1600's profile is fast. |
| N1-4, LTB-0245 receiver | not changed in round 3. It is still stopped (input gap, F5's file) and outside this round's item list. |

No new defects. Round 3 changed nothing else in the touched N1/N3 blocks: only the helper
definitions were removed from the PIT and identity files, and the release-gates split moved code
unchanged.
