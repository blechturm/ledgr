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
| Column list (inspection_choices order plus `fold_status`), no payload | `print.ledgr_candidate_comparison` help; literal ordered schema with column types and no list column asserted on the filtered and headed views in `test-walk-forward-fold-lifecycle.R` "the candidate comparison keeps every score state, selection source and qualifier on live and reopened rows" (round 1, F4) |
| Association against independently derived rows | `test-native-selection.R` "the candidate comparison pairs each fold's selected training row with that fold's test and linked run" (seed 11; two strategy and two feature fingerprints, four distinct pairs; distinct finite train scores in folds 1-3; per-fold training key multiset equals the score table's; train and test keys differ; linked runs opened separately; previous fold 4 names fold 3) (round 1, F3) |
| States: zero, undefined, incomplete, withheld, unknown, failed; none fold; previous fold; unseeded and anchored; live = reopened | fold-lifecycle "the candidate comparison keeps every score state ..." (rolling, single-fold annualized and anchored sessions) |
| Test-side withheld on an incomplete test window | fold-lifecycle "an incomplete test run marks fold and session PARTIAL ..." (also live = reopened for `candidate_comparison`) |
| Failed test invocation through persisted records on reopen; live call raises | fold-lifecycle "a failed test run restarts through the ordinary runner ..." |
| Failure after scoring starts (scoring-fault witness) on reopen; live call raises | native-selection "a test scored after commit retains its run obligation on a failed fold" |
| D4 missing metric row and the 21 refusals refuse before the table exists | native-selection "every strict session reader verifies the selected training pair and single test" (unchanged; refusal raised by the reader before construction) |
| Missing criterion keeps every candidate | native-selection "complete sessions publish atomically and projections join on the full key" |
| Filtered and truncated views keep qualifiers; print counts all received rows before truncation | fold-lifecycle states test (CCC assumed terminal outcome, `boom` without valuation evidence, `head()` of the filter, `print(n = 3)`; all four UTC bounds against the fold row and both role flag groups against the score rows, round 1, F4) |
| Print states criterion, bounds, opening, tie rule, return base | same test, header lines asserted; timed bounds in fold-lifecycle "the candidate comparison print keeps intraday fold bounds within 80 columns" (round 1, F1) |
| Zero-row session (interrupted before any fold) | native-selection "a different complete superset cannot stand in ..." |

## LDG-3431: how `ledgr_walk_forward_list()` obtains its rows

`R/walk-forward-list.R`. Under one snapshot hold it issues two payload
queries:

1. the snapshot header read in `ledgr_feature_snapshot_header()`
   (`ledgr_snapshot_read_header()`, the same hash source the session reader
   uses);
2. one session query: `walk_forward_sessions` filtered by that snapshot
   hash, left-joined to one grouped `COUNT(*)` over the `walk_forward_folds`
   rows of this snapshot's sessions only (round 1, F5), ordered by
   `created_at_utc` and `session_id` descending.

A whole-call DBI hook also sees the ordinary store gates. The outer snapshot
hold and the hold in `ledgr_feature_snapshot_header()` each check the
connection and register it, with a marker read at each step
(`R/snapshot.R:54-75,112-115,152-159`). Connection access and snapshot-header
entry each check the marker again (`R/feature-inspection.R:163-165`,
`R/snapshots-info.R:106-107`). Finally, `ledgr_run_store_open()` checks the
marker on the borrowed connection (`R/run-store.R:18-25`). In the probe,
a `dbGetQuery()` trace recorded seven `ledgr_schema_metadata` reads per call
with either an open or closed snapshot (`R/store-gate.R:129-143`). The cold
path also made a DuckDB keyword query
and a catalogue query during connection setup (`R/store-gate.R:240-243`,
`R/snapshot-source.R:17-21`). A missing cached catalogue name can also cause
a lookup during SQL prefix expansion (`R/snapshot-source.R:40-42`).

Each returned header is then validated in memory with the
existing `ledgr_walk_forward_session_meta()` and
`ledgr_walk_forward_verify_header()` (identity recomputation; no query). It
does not call `ledgr_walk_forward_read_session()`, the linked-run checks,
the run detail readers, `ledgr_parameter_read()` or the grid reader, and it
writes nothing. WS119 can verify the boundary by showing exactly the two
payload queries beside the gate reads, and no reads of
`walk_forward_evaluations`, `walk_forward_scores`, `walk_forward_grid`,
`parameter_*`, `runs` or `run_*` tables.

A row whose header fails validation keeps `session_id`, `snapshot_hash`,
`created_at_utc` and `n_folds` and has `invalid_evidence = TRUE`. Since round
1 (F2) each shown header field is missing only when it cannot be read:
`status` outside its domain; `selection_metric` empty; `opening_state_policy`
outside its domain, contradicting `cold_start_distorted` or not bound by a
verified session identity (the identity hashes the policy, so a damaged
identity field leaves the policy unvouched). Readable fields keep their
recorded values.

| Acceptance | Witness |
| --- | --- |
| Two sessions on A (one with zero folds) and one on B; exact counts including `0L`; newest first; empty store typed zero rows | `test-persistence-current-format.R` "the session list holds the snapshot's sessions newest first with exact fold counts and flags damaged headers" |
| Damaged header flagged, only unreadable fields missing; neighbours list normally; opening still refuses | same test (identity damage: policy missing; status-only damage: status missing, policy and criterion kept; empty criterion: criterion missing; each restored) |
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

## Round 1 corrections (close review `ws115_close_review.md`, CHANGES_REQUIRED)

| Finding | Fix | Witness |
| --- | --- | --- |
| F1 print dropped intraday bounds | `print.ledgr_candidate_comparison` prints the earliest and latest train and test bounds on two lines, as dates only when every start is midnight and every end midnight or 23:59:59 UTC (the fold-list rule, `R/walk-forward-folds.R:265-290`), otherwise as UTC instants | fold-lifecycle "the candidate comparison print keeps intraday fold bounds within 80 columns" |
| F2 discovery masked readable fields | each shown header field is missing only when it cannot be read (see above); help and contract aligned | current-format session-list test: status-only, identity and empty-criterion damage |
| F3 association missed dropped alternatives and feature cross-assignment | per-fold training key multiset compared with the score table; fixture now has two feature and two strategy fingerprints (four distinct pairs) | native-selection association test |
| F4 schema and payload lacked a detecting witness | literal ordered schema and column types, no list column, all four UTC bounds and both role flag groups against fixture rows on the filtered and headed views | fold-lifecycle states test |
| F5 fold count grouped discarded sessions | the grouped count is restricted to this snapshot's session IDs (one grouped count, zero-fold case kept) | existing counts in the session-list test; plan probe `fold_count_r1.R` / `fold_count_r1_output.txt`: on 2 sessions for A and 1,998 for B with 10 folds each, round 0's group-by consumed 19,990 rows into 1,999 groups, round 1's consumed 10 rows into 1 group (the folds table is still scanned; it has no index) |
| F6 WS119 handoff undercounted reads | the LDG-3431 note above names the two payload queries and the store-gate reads | this file |

Planted faults (`plant_r1.R`, output `plant_r1_output.txt`; each test is run
unmodified and under a mocked builder or helper, the test file unchanged):

| Test | Planted fault | Result |
| --- | --- | --- |
| association | none | GREEN |
| association | wrong held-out score (positive control) | RED |
| association | one alternative replaced by another of the same fold (reviewer F3 mutation) | RED |
| association | feature fingerprints swapped between two rows of fold 1 | RED |
| states | none | GREEN |
| states | `session_id` and `fold_id` swapped and a `params` list-column added (reviewer F4 mutation) | RED |
| states | test start moved by one hour | RED |
| states | a training flag changed on CCC | RED |
| states | test valuation state filled on alternatives | RED |
| timed print | none | GREEN |
| timed print | time of day dropped (round 0 behaviour) | RED |
| session list | none | GREEN |
| session list | all three header fields masked on damage (round 0 behaviour) | RED |
