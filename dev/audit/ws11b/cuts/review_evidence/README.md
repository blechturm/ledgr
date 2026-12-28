# Cut review evidence

Run the commands below from the repository root with the supplied installed
library (`LIB`) and disposable scratch (`SCRATCH`). `OUT` is this directory.
Use a fresh scratch trial, set `LEDGR_INTERNAL_DEBUG=1` before loading ledgr,
and run one R process at a time. The replay commands all exited 0.

```text
Rscript --vanilla dev/audit/ws11b/promotion_context/probe.R LIB SCRATCH OUT/promotion-baseline.csv
Rscript --vanilla dev/audit/ws11b/challenge/promotion-scope.R SCRATCH/store.duckdb SCRATCH/scope.duckdb OUT/promotion-scope.csv
Rscript --vanilla dev/audit/ws11b/challenge/presentation.R SCRATCH OUT
Rscript --vanilla dev/audit/ws11b/challenge/folds.R SCRATCH OUT/folds.csv
Rscript --vanilla OUT/check_witnesses.R LIB SCRATCH/<generated-folds-directory>
```

- `promotion-scope.csv` records the installed reader, the lookup model and run info. Unknown returns `NULL` on the installed reader. A foreign run returns its audit. The orphan gives `ledgr_parameter_evidence_invalid`. The lookup model gives `ledgr_run_not_found` in all three cases.
- `display.csv` and `display-example.txt` record the rendered baseline and the challenge's preference model. At 80 columns, both baseline headers omit `z_qty` on the economic grid and both model headers contain it. The model ranks raw differences and does not prove clipping equivalence.
- `history.csv` records baseline print and matrix outcomes alongside a structural model. `check_witnesses.txt` covers an additional long appended column, wrong source, missing metadata and a two-row print with an independently verified clipped tie.
- `folds.csv` records public baseline reads and a locally constructed aligned representation. The `first-empty` case shows numeric fold 2 serving fold 3, live, reopened and copied. The `multiple-empty` corruption control accepts `1,3,4`. The extra probe checks that the public by-ID readers also accept the gap, and that the baseline empty result has the right length but lacks the required `character(0)` names.

## Git checks

Run from the main clone with a per-command safe-directory setting if needed.
`git fetch origin` failed to write `.git/FETCH_HEAD`. `git ls-remote --heads
origin` failed to connect. The GitHub connector enumerated the two pages of
live heads (20 refs on the first, zero on the second) and resolved each with
`compare_commits(base=branch, head=branch)`. All hashes matched local
tracking refs except WS11b. Its live tip `07836003` was already available
locally. `git show --stat 07836003` showed a WS13 evidence-only addition
relative to the tracking tip, with no reservation reference.

```text
git for-each-ref --format='%(objectname:short) %(refname:strip=3)' refs/remotes/origin
git show <live-sha>:inst/design/ledgr_v0_2_3_spec_packet/tickets.yml
git grep -n -E '([Cc]uts?[-[:space:]]*(66|67|68)\b|WS(128|129|130)\b|LDG-345[2-5]\b)' <live-shas> -- dev/audit inst/design ':!dev/audit/ws11b' ':!inst/design/ledgr_v0_2_2_spec_packet'
git diff --name-only 4168ab82 07836003 -- R src tests man NAMESPACE DESCRIPTION
git diff --name-only origin/integration/m1-v0.3.0 fix/m1-ws122 -- R tests man
git diff --name-only origin/integration/m1-v0.3.0 fix/m1-ws124 -- R tests man
git diff --unified=0 origin/integration/m1-v0.3.0 fix/m1-ws124 -- R/walk-forward-inspection.R R/sweep.R R/sweep-review.R
rg -n 'test_runs' R tests/testthat
```

The register scan used the top-level `cuts`, `workstreams` and `tickets`
sections, so an older workstream numbered 66 does not count as a cut
collision. The same check covered the local planning and active M1 work
branches. `reservations.txt` gives the checked tips and register maxima.
The product diff was empty. The WS122 and WS124 diffs and caller search
identified the shared hunks listed in finding 6. The WS124 sweep and review
hunks are in admission and extraction, apart from the two print call sites.
