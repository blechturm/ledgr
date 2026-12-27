# Cut 58 WS115 evidence

Implementer notes for the WS115 close review and for WS119's read-boundary
instrumentation. Track 3, branch `cut58/track3`, from `d22beb29`.

## LDG-3430: how `wf$candidate_comparison` obtains its rows

The builder is `ledgr_walk_forward_candidate_comparison(folds, evaluations,
scores, selection_metric)` in `R/walk-forward-comparison.R`. It takes no
snapshot, connection or path, calls no DBI function, no parameter reader and
no grid reader. It projects the four arguments with `match()`,
`collapse::fmatch()` on the full evaluation key, `order(..., method = "radix")`
and one `cummax()` over the folds; the only loop is over the five fixed
valuation-flag names.

- Live, `ledgr_walk_forward_impl()` (`R/walk-forward.R`) passes
  `fold_table`, `parts$evaluations`, `score_table` and
  `selection_rule$metric`: the rows it has just published with
  `ledgr_walk_forward_write_session()`. The call sits in the result
  `structure()` after the write and after the terminal error is re-raised, so
  a failed session still raises as before and no table is built for it.
- Reopened, `ledgr_walk_forward_open()` (`R/walk-forward-inspection.R`)
  passes `data$folds`, `data$evaluations`, `data$scores` and
  `data$meta$selection_metric` returned by `ledgr_walk_forward_read_session()`.
  That reader has already run the header, seed, linked-run and D4 (nine rows
  per evaluation) checks and has returned, releasing its store handle (the
  snapshot's own connection, if it holds one, stays as before). The 21
  strict-read refusals therefore fire before the builder runs, and the
  builder receives in-memory tables only. WS119 can count connection opens
  and DBI calls across `ledgr_walk_forward_open()` and `ledgr_walk_forward()`
  against the base to show it adds none.

Row order is fold, then training candidate key (radix), which is the order the
reopened reader stores evaluations in; live and reopened tables are
identical, witnessed in the tests below.

### Acceptance witnesses

| Acceptance | Witness |
| --- | --- |
| Column list (inspection_choices order plus `fold_status`) | `print.ledgr_candidate_comparison` help; names asserted equal across views in `test-walk-forward-fold-lifecycle.R` "the candidate comparison keeps every score state, selection source and qualifier on live and reopened rows" |
| Association against independently derived rows | `test-native-selection.R` "the candidate comparison pairs each fold's selected training row with that fold's test and linked run" (seed 11, four candidates, distinct finite train scores in folds 1-3, train and test keys differ, linked runs opened separately, previous fold 4 names fold 3) |
| States: zero, undefined, incomplete, withheld, unknown, failed; none fold; previous fold; unseeded and anchored; live = reopened | fold-lifecycle "the candidate comparison keeps every score state ..." (rolling, single-fold annualized and anchored sessions) |
| Test-side withheld on an incomplete test window | fold-lifecycle "an incomplete test run marks fold and session PARTIAL ..." (also live = reopened for `candidate_comparison`) |
| Failed test invocation through persisted records on reopen; live call raises | fold-lifecycle "a failed test run restarts through the ordinary runner ..." |
| Failure after scoring starts (scoring-fault witness) on reopen; live call raises | native-selection "a test scored after commit retains its run obligation on a failed fold" |
| D4 missing metric row and the 21 refusals refuse before the table exists | native-selection "every strict session reader verifies the selected training pair and single test" (unchanged; refusal raised by the reader before construction) |
| Missing criterion keeps every candidate | native-selection "complete sessions publish atomically and projections join on the full key" |
| Filtered and truncated views keep qualifiers; print counts all received rows before truncation | fold-lifecycle states test (CCC assumed terminal outcome, `boom` without valuation evidence, `head()` of the filter, `print(n = 3)`) |
| Print states criterion, bounds, opening, tie rule, return base | same test, header lines asserted |
| Zero-row session (interrupted before any fold) | native-selection "a different complete superset cannot stand in ..." |

## LDG-3431: how `ledgr_walk_forward_list()` obtains its rows

`R/walk-forward-list.R`. Under one snapshot hold it reads the snapshot header
(`ledgr_feature_snapshot_header()`, the same hash source the session reader
uses), opens the run store once and issues one query: `walk_forward_sessions`
filtered by that snapshot hash, left-joined to one grouped `COUNT(*)` over
`walk_forward_folds` by session, ordered by `created_at_utc` and `session_id`
descending. Each returned header is then validated in memory with the
existing `ledgr_walk_forward_session_meta()` and
`ledgr_walk_forward_verify_header()` (identity recomputation; no query). It
does not call `ledgr_walk_forward_read_session()`, the linked-run checks,
the run detail readers, `ledgr_parameter_read()` or the grid reader, and it
writes nothing. WS119 can verify the read boundary by counting DBI queries
(expected: the header read plus the one session query) and showing no reads
of `walk_forward_evaluations`, `walk_forward_scores`, `walk_forward_grid`,
`parameter_*`, `runs` or `run_*` tables.

A row whose header fails validation keeps `session_id`, `snapshot_hash`,
`created_at_utc` and `n_folds`; `status`, `opening_state_policy` and
`selection_metric` become `NA` and `invalid_evidence` is `TRUE`.

| Acceptance | Witness |
| --- | --- |
| Two sessions on A (one with zero folds) and one on B; exact counts including `0L`; newest first; empty store typed zero rows | `test-persistence-current-format.R` "the session list holds the snapshot's sessions newest first with exact fold counts and flags damaged headers" |
| Damaged header flagged with missing header fields; neighbours list normally; opening still refuses | same test (identity damage and an invalid status, each restored) |
| Verified copy without TTR lists the same sessions; bytes unchanged | `test-persistence-current-format.R` "a verified copy lists the same sessions without loading TTR and keeps its bytes" (session built with a TTR feature; listed in a fresh process where loading TTR fails; md5 before and after) |
| No score, grid, run or linked-run read | WS119 (LDG-3439), per the track brief |
| Export | `test-export-and-family-name-shapes.R` (no `test-api-exports.R` exists in this tree), `NAMESPACE`, `_pkgdown.yml` |

## LDG-3430 score-state rule recorded for review

An `INCOMPLETE` evaluation with a missing
value is `withheld` only where the producers withhold it (annualized return in
training, `R/sweep.R` finalisation; annualized return, volatility and Sharpe
ratio in a test window, `ledgr_compute_metrics()`), otherwise `unknown`. The
training INCOMPLETE fixture keeps a finite prefix Sharpe ratio and volatility,
as stored today.
