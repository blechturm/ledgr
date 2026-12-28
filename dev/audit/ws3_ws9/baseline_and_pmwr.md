# WS3 baseline and PMwR slice: what exists and what is reusable

Read-only verification, 2026-12-28. Nothing was run, installed or timed.
Main tree: `release/v0.3.0` at `4bbd890d`. Links into the ledgr repository are
relative to this file. Other repositories are given as absolute paths.

Shorthand: MP = [macro_plan.md](../../../inst/design/ledgr_v0_2_3_spec_packet/macro_plan.md),
TY = [tickets.yml](../../../inst/design/ledgr_v0_2_3_spec_packet/tickets.yml),
CT = [contracts.md](../../../inst/design/contracts.md),
BENCH = `C:/Users/maxth/ledgr-wt/ledgr-bench`,
RES = `C:/Users/maxth/ledgr-research`.

## Summary

1. **v0.2.2 is well defined and already installed.** Tag `v0.2.2` is commit
   `7539be45`. A library built from it exists at `E:/ledgr-data/r-lib/ledgr-0.2.2`.
2. **A matched v0.2.2 comparison already exists twice.** Natively on Windows at
   the Cut 28 switch (four crossover shapes), and in the bench image at ledgr
   `f40f158e` (six workloads). Neither covers the product after Cut 52.
3. **Three of the four named anchors cannot be reproduced as they stand.** The
   dense lane is stale on every build. The pin outcomes and the private
   real-data gate were last run at Cut 28. Each needs a repair or a port, or a
   maintainer disposition.
4. **The PMwR pin moved.** MP says 1.3-0. BENCH uses 1.3-1 since 2026-12-22,
   with a fresh qualification. ledgr's documents do not record this.
5. **The contract's session-input list omits two inputs the code hashes:** the
   package version and the walk-forward schema version.
6. **BENCH no longer follows several clauses of ledgr's accepted peer design**
   (container, clocks, memory, peer set). BENCH says so itself and lists five
   ledgr-side edits as due.

## A. v0.2.2 baseline

### A1. Release source, installations, comparability

| Item | Value | Source |
| --- | --- | --- |
| Tag | `v0.2.2`, lightweight | `git cat-file -t v0.2.2` gives `commit`; [release_gate_closeout.md](../../../inst/design/ledgr_v0_2_2_spec_packet/release_gate_closeout.md) line 178 |
| Commit | `7539be452ad15f5ee39e408d14c25f83aa58389b`, 2026-10-27, "Record pragmatic v0.2.2 publication gate" | `git log -1 v0.2.2` |
| DESCRIPTION | `Version: 0.2.2` | `git show v0.2.2:DESCRIPTION` |
| Product R code | identical to the October benchmark build `891c23c8` | [fill-heavy README](../../bench/v0_2_3_fill_heavy_profile/README.md) line 21 |

**Installations of the tag on this machine**

| Library | Commit marker | Built | Notes |
| --- | --- | --- | --- |
| `E:/ledgr-data/r-lib/ledgr-0.2.2` | `LEDGR_INSTALLED_FROM_COMMIT` = `7539be45...` | 2026-10-27 18:01 UTC | Also holds `ledgr.sharadar` and `ledgr.universe`. `packageVersion()` returns 0.2.2. Built for the real-data reference (RES `experiments/v0_2_2-reference/README.md` line 20). |

No other library of the tag was found. These are **not** v0.2.2, although
their DESCRIPTION says 0.2.2 (the version stayed 0.2.2 until Cut 47):

| Library | Real commit |
| --- | --- |
| `C:/Users/maxth/ledgr-wt/pin-lib-d5b3a151` | `d5b3a151`, Cut 11 close, 2026-11-05 |
| `C:/Users/maxth/ledgr-wt/pin-lib-7f65733f` | `7f65733f`, end of Cut 27, 2026-11-27 |
| `E:/ledgr-data/r-lib/ledgr-v0.2.3-base-953338df`, `ledgr-ws4a-*`, `ledgr-ws4b-*` | development commits |
| `C:/Users/maxth/ledgr-wt/quiet-shared/cut45/*`, `cut46/*`, `E:/ledgr-tmp/*` | cut bases and candidates |

**Risk:** a version string cannot identify the v0.2.2 arm. Use the commit
marker, as the shared harness does (`timing_arm.txt`, [runner.R](../../bench/timing/runner.R) line 127).

**How earlier comparisons installed it**

- Shared harness: `git archive` of the commit, then `R CMD INSTALL` into a
  fresh temporary library per arm ([runner.R](../../bench/timing/runner.R) lines 118-127).
  Nothing persists after the window.
- Real-data reference: `R CMD INSTALL --library=<lib> <tag export>`, then the
  two adapters (RES `experiments/v0_2_2-reference/README.md`, "Reproduce").
- Bench image: built inside the container from commit `7539be45`
  (BENCH `bench.R` lines 230-231; BENCH `suite/plan.md` lines 147-158).

**Dependencies**

| Package | v0.2.2 DESCRIPTION | Current DESCRIPTION | Windows host now | Bench image |
| --- | --- | --- | --- | --- |
| duckdb | `>= 2.0.0` | `>= 2.0.0` | 2.0.1 | 2.0.0 (BENCH `docker/packages.lock.csv` line 19) |
| collapse | `>= 2.1.8` | `>= 2.1.8` | 2.1.9 | 2.1.8 (line 14) |
| yyjsonr | `>= 0.1.22` (Imports) | not imported | 0.1.22 | 0.1.22 (line 40) |
| mirai | Suggests, no floor | Suggests `>= 2.5.1` | 2.7.4 | not in the lock file |
| R | `>= 4.6.0` | `>= 4.6.0` | 4.6.1 | 4.6.1 |

- The v0.2.2 arm still needs `yyjsonr`. It is present on the host and in the image.
- The v0.2.2 reference was recorded with DuckDB 2.0.0 (RES README line 20).
  The host has since moved to 2.0.1.
- **Risk:** v0.2.2 has no workaround for the DuckDB 2.0.1 Roaring fault. The
  workaround arrived in Cut 42 ([NEWS.md](../../../NEWS.md) lines 414-426). A native
  v0.2.2 arm on this host can fail on a store with a large, mostly empty
  trace. The Cut 28 v0.2.2 arm completed on the crossover shapes with the
  host library, which held 2.0.1 two days earlier (ldg3282 README lines
  21-25); the record itself was not read for the DuckDB version. Record the
  DuckDB version per arm.
- The minimum-environment record is from 2026-10-28
  ([closeout.md](../../bench/v0_2_3_install_floor/closeout.md)). It predates the
  removal of `yyjsonr`, the mirai floor and Cut 57's in-DuckDB hashing, which
  was qualified on DuckDB 2.0.1 on Windows ([cut57 README](../../bench/cut57/README.md) line 12).
  Whether the rule-6 byte pins hold on DuckDB 2.0.0 on Linux is not recorded.
  The bench image uses exactly that combination.

**Stored formats and identity rules**

| Item | v0.2.2 | Current | Source |
| --- | --- | --- | --- |
| Experiment-store schema | 124 | 136 | `v0.2.2:R/experiment-store-schema.R` line 1; [experiment-store-schema.R](../../../R/experiment-store-schema.R) line 1 |
| Execution identity rule | 4 | 9 | `v0.2.2:R/config-hash.R` line 65; [config-hash.R](../../../R/config-hash.R) line 74 |
| Snapshot hash rule | 4 | 6 | RES README line 24; [snapshots-hash.R](../../../R/snapshots-hash.R) line 1 |
| Saved-sweep format | 6 | 10 | same schema files, line 2 |
| Sweep provenance | v2 | v5 | line 3 |
| Reproduction key | v2 | v5 | line 4 |
| Walk-forward session schema | v1 | v4 | `R/walk-forward-folds.R` line 1 in both |
| Walk-forward candidate schema | v2 | v5 | `R/walk-forward-identity.R` line 1 in both |

No store, snapshot, saved sweep or prepared feature object can be shared
between the arms. Each arm seals its own store from the same source bars.
Snapshot hashes, config hashes, default run IDs, session IDs and candidate
keys all differ by design. Compare economic tables, never identities.

**Public API differences that affect a matched workload**

| Area | v0.2.2 | Current | Source |
| --- | --- | --- | --- |
| Create a run | `ledgr_experiment()` then `ledgr_run()`; `ledgr_backtest()` also exported | `ledgr_experiment()` then `ledgr_run()`; `opening` and `cost_model` required | NAMESPACE diff; [NEWS.md](../../../NEWS.md) lines 527, 560-562 |
| Features in a strategy | `ctx$vec$feature("fast")` | `ctx$fast` | NEWS lines 532-539 |
| Strategy memory | `ctx$state_prev`, return `state_update` | declared `asset_state`, `ctx$state`, `ledgr_strategy_result()` | BENCH `suite/r_peers/ledgr_v022.R` lines 8-24; BENCH `suite/ledgr.R` lines 8-25 |
| Sizing verbs | `ledgr_target_rebalance(weights, ctx, equity_fraction =)` | `ledgr_target_rebalance(ctx, weights, invest_fraction =)`, `ledgr_target_adjust()` | [cut28 protocol](../../bench/timing/protocols/cut28-switch-1/protocol.md) lines 119-124 |
| Read results | `ledgr_results(bt, what)` | same; `run_id` is now the first column | NEWS lines 136-140 |
| Summaries | `ledgr_run_completion()`, `ledgr_valuation_summary()`, `ledgr_corporate_action_summary()` | removed; `summary(bt, what =)` | NEWS lines 95-98 |
| Sweep | `ledgr_sweep()` with `ledgr_sweep_retention()` | same names | BENCH `suite/plan.md` line 249 |
| Walk-forward | `ledgr_walk_forward()` | same; new readers `ledgr_walk_forward_grid()`, `ledgr_walk_forward_list()` | NAMESPACE diff |
| Run controls | `execution_mode`, `checkpoint_every`, `telemetry_stride` | refused by name | NEWS lines 354-363 |
| Removed exports | `ledgr_backtest`, `ledgr_select_top_n`, `ledgr_signal_feature`, `ledgr_strategy_schedule` | replaced by `ledgr_select_top`, `ledgr_select_lowest`, `schedule =`, `ledgr_schedule_due` | NAMESPACE diff; NEWS lines 523-531 |

A matched workload therefore needs two strategy bodies with one rule. Two
exist already: `cut28_v022_transition`
([workloads.R](../../bench/timing/protocols/cut28-switch-1/workloads.R) lines 28-44) and
BENCH `suite/r_peers/ledgr_v022.R`.

**Execution-rule differences for fixed baskets ("dense")**

Cut 6 merged the fixed-basket path into the one fold path. Its registered
difference map ([expected_differences.csv](../../bench/v0_2_3_ws4b/expected_differences.csv)):

| Surface | v0.2.2 | Current |
| --- | --- | --- |
| Execution clock | fixed-basket dense clock | disclosed `bar_native` clock |
| Preparation | dense preparation | one prepared substrate |
| Context | mode-specific | one context |
| Final pulse | warning, intent dropped | `final_pulse_no_execution` diagnostic |
| Affordability | dense overspending allowed | common `insufficient_cash` refusal |
| Identity | rule 4 | rule 5, old rule refused |

**Risk:** a fixed-basket workload that is cash-constrained is not
comparable with v0.2.2. v0.2.2 fills what current ledgr refuses. The bench
workloads avoid this with USD 10 million and one-share targets
(MP lines 4819-4821). Any new WS3 fixed-basket workload must do the same, or
the difference is a changed rule and not drift.

`recording_pulse_ts_utc`, `event_seq` and `action` can also differ without a
changed fill. The Cut 28 work string leaves them out for that reason
([cut28 protocol](../../bench/timing/protocols/cut28-switch-1/protocol.md), "Work string").

### A2. The dense oracle `cbf25359`

| Question | Answer | Source |
| --- | --- | --- |
| What is it | The frozen native outputs of nine arms, recorded before WS4 changed the carrier | [inventory.md](../../bench/peer_benchmark/dense/inventory.md) lines 3-19 |
| Commit | `cbf25359`, 2026-10-30, "Freeze pre-WS4 dense native oracle" | `git show --stat cbf25359` |
| Recorded on | product `328998db`, R and src identical to `release/v0.2.3` at `145cc93b` | inventory.md lines 3-4 |
| Where | [dense/oracles/20261030-pre-ws4/](../../bench/peer_benchmark/dense/oracles/20261030-pre-ws4/), one folder per arm with `native.rds` and readable CSVs, plus `summary.csv` and `a0_references.csv` | TY lines 14537-14538 |
| Arms | historical start (dense, facts), transition, positive return, mean reversion, recursive EMA, historical late (dense, facts), cost and final pulse | inventory.md lines 9-19 |
| Checker | `dense/check.R`: reruns all nine into scratch, diffs, checks the A0 pointers and the package scope | [check.R](../../bench/peer_benchmark/dense/check.R) |
| Gut | `dense/gut.R`: six corruptions, each must fail | inventory.md, "Six gut results" |

Commands, from inventory.md lines 65-66:

```
Rscript --vanilla dev/bench/peer_benchmark/dense/check.R --pkg=. --records=dev/bench/peer_benchmark/dense/oracles/20261030-pre-ws4 --out=<fresh-scratch>
Rscript --vanilla dev/bench/peer_benchmark/dense/gut.R --pkg=. --records=dev/bench/peer_benchmark/dense/oracles/20261030-pre-ws4 --out=<fresh-scratch>
```

**What "dense oracle parity" means.** Peer synthesis D4
([synthesis](../../../inst/design/rfc/rfc_peer_benchmark_suite_v0_2_3_synthesis.md) lines 217-248):
the economic projection is compared exactly, by identity. Execution stamps
and diagnostics stay checked as representation. The late-opening witness is
kept. Every unlisted difference fails closed, and a failure never
regenerates the oracle. The comparison excludes four locator and wall-clock
fields only (inventory.md lines 29-31).

**Three points that limit its use**

1. **It is not a v0.2.2 oracle.** It was recorded two cuts into v0.2.3
   (after Cut 1 and Cut 4). It is the last dense-mode output, not the release.
2. **The lane is stale and owed a repair by WS3.** It last passed in WS4a
   (TY lines 14981-14986, 15166). On 2026-11-29 it could not run on v0.2.2,
   the pin or the switch build:
   `ledgr_invalid_strategy_state`, the lane's experiment lacks `asset_state`
   and reads a removed `strategy_state` table
   ([cut28 record README](../../bench/timing/records/cut28-switch-1/README.md) lines 59-75).
   The maintainer deferred it "to the WS3 peer-suite repair" (TY line 5224, R2;
   [suite_disposition_29.md](../../../inst/design/ledgr_v0_2_3_spec_packet/suite_disposition_29.md) lines 197-198).
   The last commit touching `dense/` is `f848ed80`, 2026-11-02.
3. **Exact reproduction is not possible any more.** Dense mode was removed in
   Cut 6 with six accepted differences (A1). Since then Cut 28, 44, 53 and 57
   changed identities and, for some inputs, last digits (A5). "Reproduce the
   dense oracle" (MP lines 568-570) can only mean: repair the recipes, rerun,
   and classify every difference by its owning cut. That classification does
   not exist yet.

BENCH `dense/` is a historical copy with an older oracle folder
(`20261028-pre-c1`). BENCH README line 121 says the oracle is owned in ledgr.

### A3. A0 and the pin outcomes

**A0.** The output freeze under [v0_2_3_output_freeze/](../../bench/v0_2_3_output_freeze/),
with a successor recorder and comparator under
`dev/bench/v0_2_3_cut3_successors/a0/` (295 checks; inventory.md lines 67-68).
A0 **retired as an anchor** on 2026-11-27. The parity gate ran its eight
workloads live against the pin, and the recorded pin outcomes replaced its
records (MP lines 3031-3039). Its negative proofs keep other owners
(suite_disposition_29.md lines 199-204).

**Disagreement:** MP line 565 says "Keep A0 independent, using the recorded
pin outcomes since Cut 27". MP line 4769 and line 4800 still say "the dense
oracle and A0" stay in ledgr as if A0 were live. Operationally, A0 now means
the pin outcomes.

**The two pins**

| Pin | Commit | Role | Library |
| --- | --- | --- | --- |
| First | `d5b3a151`, Cut 11 close | oracle for the lean-core slices and helper work | `C:/Users/maxth/ledgr-wt/pin-lib-d5b3a151` |
| Advanced | `7f65733f`, end of Cut 27 | the old fold engine at the switch; source of the recorded outcomes | `C:/Users/maxth/ledgr-wt/pin-lib-7f65733f`, source in `pin-src-7f65733f` |

`C:/Users/maxth/ledgr-wt/pin_compare.R` is a one-off. It compares a damaged
`d5b3a151` library with its rebuild, object by object. It is not a build
comparison tool.

**Recorded outcomes** ([ldg3282 README](../../lean_core/parity/evidence/ldg3282/README.md))

| Location | Content |
| --- | --- |
| `C:/Users/maxth/ledgr-wt/pin-outcomes-7f65733f/gate/` | 235 workload files, 3,585 tables, 4,440,523 rows |
| `C:/Users/maxth/ledgr-wt/pin-outcomes-7f65733f/cut18/` | 145 cases: 84 values, 61 refusals |
| `pin-outcomes-7f65733f-fifo`, `-fifo-live` | FIFO captures |
| `pin-outcomes-7f65733f-refusals` | 24 topic files of recorded refusals |
| Manifest in the repository | `oracle_records.csv`, `oracle_tables.csv` (3,730 rows) under `dev/lean_core/parity/evidence/ldg3282/` |

The archive is 236 files, 71 MB, read-only, outside the tree. It was recorded
with DuckDB 2.0.1 and collapse 2.1.9 (ldg3282 README lines 21-25).

**How a build is compared** ([dev/lean_core/README.md](../../lean_core/README.md) lines 17-21)

```
LEDGR_INTERNAL_DEBUG=0|1 Rscript dev/lean_core/parity/oracle_candidate.R --lib=<installed library> --out=<dir> [--workloads=<id,...>] [--records=<pin outcomes dir>] [--dispositions=<ldg3285 dispositions.csv>]
Rscript dev/lean_core/parity/oracle_check.R --records=<dir> --manifest=<dir> --candidate=<dir> --out=<csv> [--accepted=<csv>]
```

The checker loads no ledgr. A difference passes only when `--accepted` lists
it with its authority and the candidate table's exact digest.

**State today**

- The last full comparison is the switch, 2026-11-28/29 (TY lines 18902, 18681).
  `oracle_candidate.R` was last changed on 2026-11-29.
- After that, selected pin values became test fixtures: 15 folders under
  `tests/testthat/fixtures/` with a `PROVENANCE.md`, extracted by
  [extract-pin-reference.R](../../pin_reference/extract-pin-reference.R) (lines 12-14;
  [tests/README.md](../../../tests/README.md) lines 88-92). The suite therefore
  checks a small pinned subset on every run.
- **Not verified:** whether `oracle_candidate.R` still runs on the current
  API. Its workloads predate Cut 52 (strategy admission), Cut 53 (indicators)
  and Cut 54 (typed parameters). Most pre-switch scripts "do not run on the
  switched package" (lean_core README lines 13-16). A probe is needed before
  WS3 plans a full pin rerun.
- A full rerun would need an accepted-differences file for every cut since
  Cut 28 that changed a recorded field (A5). None exists.

### A4. The private real-data reference

| Item | Value | Source |
| --- | --- | --- |
| Record | RES `experiments/v0_2_2-reference/` (README, `worker.R`, `compare.R`, `collect.R`, `check.R`, `common.R`, `launcher.R`, `data/`) | RES, branch `master` at `d51ebe6`, 2026-11-29 |
| Full tables | `E:/ledgr-data/reference/v0.2.2/<workload>/r<n>/`, private | RES README lines 3-5 |
| Frozen from | tag `v0.2.2`, DuckDB 2.0.0, at RES `3e3e175` | TY lines 315-317 |
| Workloads | W1 lake build; `w2_minvar`, `w2_article`, `w3_changing`, `w3_full`; `w4_sweep` (2 workers, 4 candidates); `w4_wf` (26 folds) | RES README lines 36-46 |
| Scale | 5,481,906 bars, 1,166 instruments, 7,213 sessions | [ws4b final README](../../bench/v0_2_3_ws4b/records/final/README.md) lines 67-71 |
| What is frozen | Per run: canonical tables with row counts and SHA-256, config hashes, aggregates. From WS23 on: 207 tables per arm, including returns, trades, diagnostics, explanations, summaries and prints | RES README, "Cut 11 Workstream 23 aggregate gate" |
| Canonical form | doubles `%.17g`, UTC ISO times, radix-sorted rows, LF CSV, SHA-256 per table | RES README, "Canonical serialization and compare" |

Reproduction check (RES README lines 97-99 of its own numbering):

```
Rscript compare.R <ledgr_lib> <ref_dir> <workload> <state_json> <ledgr_repo>
Rscript check.R data
```

`compare.R` prints IDENTICAL or DIFFERS per table, with row counts and the
first differing row, never values. Each gate has a gut run: a one-basis-point
fee must make it fail.

**The comparison is a chain, not one diff against v0.2.2**

| Link | Base | Candidate | Result | Source |
| --- | --- | --- | --- | --- |
| Freeze | - | `v0.2.2` | reference recorded, repeats identical | RES README, "Answer" |
| Pre-WS4a | `v0.2.2` reference | `953338df` | five workloads identical; `w4_sweep` differs only in the seed-contract marker; refrozen at `E:/ledgr-data/reference/v0.2.3-base-953338df` | TY lines 307-336 |
| WS4a, WS4b | `953338df` reference | cut candidates | identical, or the registered identity-rule-5 and new-column differences | [ldg3164 README](../../bench/v0_2_3_ws4a/records/ldg3164/README.md) line 27; ws4b final README lines 73-78 |
| WS23 | `0d6c0b11` | `b0c54217` | 207 tables identical | RES README, WS23 result |
| WS25 | `0d6c0b11` | `1e6ae7b5` | identical except 12 typed-ledger tables, accepted | RES README, WS25 result |
| Cut 28 | pin `7f65733f` | switch `aeeb87d7` | 193 identical, 14 accepted under identity rule 6 | [suite_review_29_codex.md](../../../inst/design/ledgr_v0_2_3_spec_packet/suite_review_29_codex.md) line 109 |

**No full table comparison is recorded after Cut 28.** RES has no commit
after 2026-11-29. Later real-data work in ledgr is resource and profile
evidence (Cut 33 to 41 H1 cells, Cut 44 precision, Cut 52 H1 rev2 and rev3,
Cut 57 `profile-sharadar.R`), not the six-workload economic gate.

**What rule 5 implies before the freeze**

Rule 5 (MP lines 332-341): development uses fresh fixtures; the production
lake is rebuilt once, after the last identity-changing cut. The stage table
repeats it (MP line 458).

- The production lake cannot be the comparison input before the freeze.
- The existing practice is a **disposable candidate-format rebuild** of W1
  from the same source data, per gate. Cut 57 used one (cut57 README: "Fixed
  Cut 56 candidate W1").
- The snapshot-hash equality check of the early gates no longer applies. Rule
  5 (Cut 33) and rule 6 (Cut 57) change the root on unchanged prices
  ([NEWS.md](../../../NEWS.md) lines 13-15). The check must move to source census
  counts and the fixed-input economics.
- The adapter records the `qlcal` version, and it enters the snapshot hash.
  The Cut 28 gate had to pin `qlcal` 0.1.3 to reproduce the root
  ([routed.md](../../lean_core/parity/evidence/ldg3293/routed.md) line 102). Cut 57 ran
  with 0.1.4. Any pre-freeze and post-freeze pair must fix this version.
- `worker.R` is written against the Cut 28 public API. It needs a port for
  Cut 52, 54 and 58 (for example the removed summary functions). Not verified
  by execution.
- Pre-freeze real-data timing is therefore diagnostic. The authoritative
  real-data comparison and timing belong on the frozen build
  (MP lines 5125-5127).

### A5. Intended differences since v0.2.2

"Fills or equity" means the economic tables of an ordinary run on unchanged
inputs. "Identity" means hashes, IDs and keys.

| Change | Cut | Fills or equity versus v0.2.2 | Identity | Source |
| --- | --- | --- | --- | --- |
| Pulse-seed rule v2; Mersenne-Twister on workers; store writes leave the RNG stream alone | 4 | Yes, for strategies that draw random numbers. None for deterministic strategies | seed-contract marker `ledgr_seed_v2` | NEWS lines 578-601 |
| One execution path; `bar_native` clock; common affordability; final-pulse diagnostic | 6 | Yes for a cash-constrained fixed basket. Otherwise recording pulse and event order only | rule 5 | NEWS lines 554-562; expected_differences.csv |
| Flat context, declared state, ctx-first sizing verbs | 7, 9 | None by rule; the strategy source must be ported | strategy hash | NEWS lines 523-553 |
| Typed accounting rows | 11 | None | schema 125 | NEWS lines 501-506 |
| `annualized_return = NA` on an INCOMPLETE availability sweep | 11 | Metric only | - | NEWS lines 507-510 |
| Lean-core switch; fee split between a fill's two legs | 28 | Stored leg fee can move by 1 ulp. Cash, lots, realized P&L unchanged | rule 6, schema 127 | NEWS lines 364-393; cut28 protocol, "The switch's fee split" |
| Snapshot hash rule 5 | 33 | None | snapshot roots | TY cut 33 name |
| Stored diagnostic trace, codec 2 | 43 | None; diagnostics output unchanged | schema 129 | NEWS lines 326-335 |
| Exact prices: no eight-decimal rounding of bars or booked fills | 44 | Yes in last digits where a price has more than eight decimals. A next open below 5e-9 now fills | rule 7; snapshot hash for such inputs | NEWS lines 273-292 |
| Quantity steps | 44 | None for whole units | none for whole units | NEWS lines 294-309 |
| Optional sizing basis | 45 | None unless used | - | NEWS lines 311-322 |
| Carried opening equals its lots exactly | 46 | None in ledgr's own walk-forward; a differing opening now refuses | - | NEWS lines 427-433 |
| Release identity 0.3.0 | 47 | None | walk-forward session ID, fold test run IDs (A6) | MP lines 337-341 |
| Cash-refusal disclosure | 48 | None; disclosure only | - | NEWS lines 263-269 |
| Late entitlements; each cash credit in ledger order | 50 | Yes in last digits of cash when several dividends post on one pulse; a threshold strategy can then trade differently | - | NEWS lines 255-259 |
| Helpers enter strategy identity; strict preflight | 52 | None by rule | strategy identity | NEWS lines 171-183, 250-251 |
| Native SMA, EMA, RSI use strict windows; MACD warm-up; DPO, SAR, ZigZag refused | 53 | Yes: "Tiny differences can change trades near a threshold". TTR-backed indicators keep provider arithmetic | feature fingerprints, feature engine version | NEWS lines 155-161 |
| Typed parameter identity; candidate draws from both parameter records; generated labels; fallback reuses both settings | 54 | Yes for seeded sweeps and walk-forward, for strategies that read `ctx$run_id`, and where an exact tie or a fallback selects differently | rule 9, session v4, candidate v5 | NEWS lines 33-40, 144-148, 216-223 |
| Native evidence readers | 55 | None | schema | NEWS lines 73-84 |
| Sweep result assembly | 56 | None | - | NEWS lines 26-28 |
| Snapshot rule 6; actions due together post in economic order | 57 | Yes where action order changes cash rounding | snapshot roots, schema 136 | NEWS lines 13-22 |
| Inspection readers and prints | 58 | None | schema 136 | NEWS lines 5-12, 42-140 |

**Consequence for the bench crossover.** It uses TTR SMA
(BENCH `suite/ledgr.R` lines 21-23), is deterministic, has zero costs, one-share
targets and ample cash, and its scaling inputs are rounded to eight decimals.
Of the rows above only the identity changes should reach it. The agreement of
v0.2.2 with ledgr `f40f158e` ("same trades and balances" on every workload) is
evidence for that up to Cut 51. Cuts 52 to 58 are not covered.

**Stale line in NEWS:** line 266 still points to
`ledgr_run_completion(bt)$insufficient_cash_count`; line 95 says that function
is removed. Outside WS3; noted for the documentation owner.

### A6. Walk-forward identity and the package version

**Code** ([walk-forward-identity.R](../../../R/walk-forward-identity.R) lines 190-222):

```r
ledgr_walk_forward_session_payload <- function(snapshot_hash, experiment_hash, param_grid_hash,
    fold_list_hash, selection_rule_hash, metric_context_hash, cost_model_hash, risk_chain_hash,
    master_seed = NULL, opening_state_policy = "carry_test_state",
    ledgr_version = as.character(utils::packageVersion("ledgr")), no_selection = "fail") {
  payload <- list(
    snapshot_hash = ..., experiment_hash = ..., param_grid_hash = ..., fold_list_hash = ...,
    selection_rule_hash = ..., metric_context_hash = ..., cost_model_hash = ...,
    risk_chain_hash = ...,
    master_seed = ledgr_seed_normalize(master_seed),
    opening_state_policy = ledgr_walk_forward_opening_state_policy(opening_state_policy),
    walk_forward_schema_version = ledgr_walk_forward_schema_version,
    ledgr_version = ledgr_walk_forward_hash_scalar(ledgr_version, "`ledgr_version`")
  )
  if (!identical(no_selection, "fail")) payload$no_selection <- ...
  payload
}
```

(Abridged; the twelve field names and their order are exact.) The session ID
is `ledgr_record_hash("ledgr.walk_session", payload)` (line 251). The caller
passes no `ledgr_version`, so the installed package version is used
([walk-forward.R](../../../R/walk-forward.R) lines 503-515). On read, the header's
recorded version is replayed (walk-forward-identity.R lines 272-285).

**Contract** (CT lines 857-862, under `contract-execution-identity`):

> `session_id` identifies the walk-forward session envelope and includes
> snapshot, experiment, grid, fold-list, selection-rule, metric-context,
> cost, risk, seed, and opening-state policy identity, plus the no-selection
> policy when it is not `"fail"`.

**Finding: the list does not match the code.**

| Session input | In the code | In the contract list (CT 857-862) |
| --- | --- | --- |
| snapshot, experiment, grid, fold list, selection rule, metric context, cost, risk | yes | yes |
| master seed | yes | yes ("seed") |
| opening-state policy | yes | yes |
| no-selection policy unless `"fail"` | yes | yes |
| `walk_forward_schema_version` (`"v4"`) | yes | no; only later: "session v4 carry their schema in their payloads" (CT 878) |
| `ledgr_version` (package version) | yes | no; only later, as a verification detail: "Verify session identity from the header, including the recorded package version" (CT 879-880) |

So the contract acknowledges the version on the verification path, but its
list of what the session ID "includes" omits it. That list is the sentence
MP lines 574-576 asks WS3 to reconcile. The rule itself is not in question.

**Where the version reaches the other IDs**

| ID | Formula | Version effect |
| --- | --- | --- |
| Session ID | hash of the payload above | direct |
| Fold test run ID | `paste0("wf_", substr(session_id, 1, 12), "_fold_", fold_seq, "_", substr(candidate_key, 1, 12))` ([walk-forward.R](../../../R/walk-forward.R) lines 1266-1268) | through the session prefix |
| `candidate_key` | hash of parameter, strategy, feature, alias, metric, cost and risk hashes, execution seed, candidate schema, schedule, sizing (walk-forward-identity.R lines 29-61) | **none** |
| Execution seed | from master seed, both parameter hashes, fold and window (lines 89-105) | none |
| Walk-forward candidate reproduction key | `source_sweep$sweep_id` ([sweep.R](../../../R/sweep.R) lines 663-666); for a walk-forward candidate that ID is the session ID ([walk-forward-inspection.R](../../../R/walk-forward-inspection.R) line 310; CT 903-904) | through the session ID |
| Ordinary sweep reproduction key | no session | none |

v0.2.2 already hashed the version the same way (`v0.2.2:R/walk-forward-identity.R`
lines 211, 225). The input is not new. What is new is the value: 0.2.2 became
0.3.0 in Cut 47.

**Isolating the version effect.** A cross-version walk-forward comparison
changes five inputs at once: package version, session schema (v1 to v4),
experiment hash (rule 4 to 9), snapshot hash (rule 4 to 6) and the parameter
grid hash. The version effect alone can only be shown inside one build, by
calling the internal with two version strings. Across builds, compare by fold
sequence and candidate settings, and treat session IDs, test run IDs and
labels as a one-to-one relabelling. The private gate already does this
(RES README, amendment for `wf_scores.candidate_label`).

**Other wording drift in the same contract area**

- MP links `R/walk-forward-identity.R#L222-L236` (MP lines 340, 576). At
  `4bbd890d` those lines are the end of the payload function and half of the
  session-ID signature. The version is at lines 200, 214 and 234. The payload
  is lines 190-222.
- Reproduction key version: CT line 935 says "version 2", CT line 1092 says
  "v5", CT line 3066 says "v4". The code says v5
  ([experiment-store-schema.R](../../../R/experiment-store-schema.R) line 4).
- CT line 935 also says walk-forward candidate provenance uses "version 2".
  The code says v5 (walk-forward-identity.R line 1).

## B. PMwR and ledgr-bench

### B1. State of the bench repository

**The five directories**

| Path | What it is |
| --- | --- |
| `C:/Users/maxth/ledgr-wt/ledgr-bench` | The working clone. Branch `main` at `06fb7c9`, 2026-12-24. Clean. |
| `C:/Users/maxth/ledgr-wt/ledgr-bench-clean` | Worktree, detached at `f272e84` (2026-12-22, eight peers on five workloads) |
| `C:/Users/maxth/ledgr-wt/bench-design-review-r1` | Worktree, detached at `76f7d57` (2026-12-21, the first commit after the history import) |
| `C:/Users/maxth/ledgr-wt/bench-review-r3` | Worktree, detached at `e79933f` (2026-12-23, round 9 review state) |
| `C:/Users/maxth/ledgr-wt/bench-dev-records` | Empty directory, not a repository |

Development records that the rules keep out of the repository are at
`E:/ledgr-bench-dev/records/` (six folders for `f40f158e`).

**Unpushed work.** `origin/main` is `eb364b8` (`git ls-remote`, 2026-12-28).
Local `main` is eight commits ahead: the 600-minute window, stored peer
timings, `12x90_N100_equity`, review rounds 7 to 10, and both timing records.
MP line 4847-4849 requires each row to be linked by "bench repository, full
evidence commit and record path". The current records are not yet at a
public commit. A push is the maintainer's decision (BENCH `AGENTS.md` rule 4).

**Layout** (BENCH `README.md` lines 87-126)

| Path | Role |
| --- | --- |
| `bench.R` | The one entry point: `qualify`, `measure`, `reproduce`, `inputs` |
| `docker/` | Image recipe, R lock file, one lock per Python peer |
| `inputs/` | Input files, `SHA256SUMS`, one `*.producer.json` per file |
| `suite/` | Harness: `plan.md`, `ledgr.R`, `r_peers/`, `python/`, `records.R`, `memory.R`, `run.R`, `collect.R`, `qualify.R`, `replay.R` |
| `records/` | One folder per record with `manifest.json` |
| `dense/`, `peer_benchmark.R`, `python/`, `run_record.ps1`, `suite/protocol.md` | October history, not used by `bench.R` |
| `.github/workflows/qualify.yml` | CI: qualification and replay, never timing |

**Workloads** (BENCH `suite/plan.md` lines 214-224)

| Workload | Input | Runs per arm | In revision 35 |
| --- | --- | --- | --- |
| 12x90 | `inputs/12x90.csv` | 1, qualification only | no |
| 10x7200 | `inputs/10x7200.csv` | 1 | yes |
| 1166x252 | `inputs/1166x252.csv` | 1 | yes |
| 500x1260 | `inputs/500x1260.csv` | 1 | no (added 2026-12-22) |
| 20x23400 | `inputs/20x23400.csv` | 1 | yes |
| 12x90_N100 | `inputs/12x90.csv` | 100 | yes |
| 12x90_N100_equity | `inputs/12x90.csv` | 100, equity only | no (added 2026-12-23) |

Inputs were made by ledgr `a25ec6f2` from the unchanged `suite/geometry.R`,
seed 20260530 (BENCH `inputs/*.producer.json`). The three large files are not
committed; a run regenerates them and refuses a hash mismatch.

**Pins**

| Item | Pin | Source |
| --- | --- | --- |
| Measured ledgr | `f40f158e`, 2026-12-22, version 0.3.0, public | every current manifest |
| ledgr v0.2.2 row | `7539be45` | BENCH `bench.R` lines 230-231 |
| PMwR | 1.3-1, SHA-256 `dd9babcf...`, from the 2026-11-24 snapshot | BENCH `docker/packages.lock.csv` line 6 |
| Other R packages | 2026-10-28 snapshot: duckdb 2.0.0, collapse 2.1.8, TTR 0.24.4, DBI 1.3.0 | lock file |
| Base image | `rocker/r-ver:4.6.1@sha256:780bc872...` | BENCH `docker/Dockerfile` line 4 |
| Harness for the current records | `b7c2163` | BENCH `records/20261223-rows-NOTE.md` lines 3-5 |

`f40f158e` is an ancestor of `4bbd890d`, 197 commits back. Cuts 52 to 58 all
closed after it (Cut 52 `a35f54c1` on 2026-12-23 through Cut 58 `e062efe0`).

**The PMwR version, exactly**

| Where | Statement |
| --- | --- |
| MP lines 4806-4812 (revision 35, accepted 2026-12-21) | "The existing qualification pin is 1.3-0; a different pin needs fresh qualification and cannot inherit an assumed journal fix." |
| MP lines 4830-4833 | "The October PMwR 1.3-0 records show ... different native journal prices. Recheck that limitation on the selected versions." |
| BENCH `suite/plan.md` lines 20-33 | PMwR 1.3-1. "Correction, 2026-12-22, at the maintainer's direction and before any release timing ... Nothing is inherited from 1.3-0: every workload is qualified again" |
| BENCH `DESIGN.md` line 149 | "PMwR 1.3-1 is pinned this way since 2026-12-22." |
| BENCH `DESIGN.md` line 525 | Scope: "ledgr against PMwR 1.3-1" |
| BENCH `suite/r_requirements.csv` line 14 | still lists PMwR 1.3-0 as a Windows binary. This is the October file, not used by `bench.R`. |

**A fresh qualification for 1.3-1 was done.** First on 2026-12-22
(`records/20261222-pmwr131-*`, harness `405732b7`, ledgr `f40f158e`), and
again after each harness correction. The current ones are
`records/20261223-rows-pmwr-<workload>-3`. So revision 35's condition is met
in the bench repository. ledgr's own documents do not mention 1.3-1 at all
(no match for `1.3-1` under `inst/design`). The owning cut must record it.

**Design documents and their status**

| Document | Status |
| --- | --- |
| BENCH `DESIGN.md` | Accepted by the maintainer on 2026-12-22 (lines 3-10). Ten Codex review rounds; round 10 passed, the nine before asked for changes (lines 311-416). |
| BENCH `suite/plan.md` | The committed plan required by rule 1. Corrections are dated inline. |
| BENCH `AGENTS.md` | Six rules; a push and anything outward need the maintainer. |
| BENCH `suite/protocol.md` | October protocol, history. |

**Current records**

| Record | Kind | ledgr | Outcome |
| --- | --- | --- | --- |
| `records/20261223-rows-<row>-<workload>-3` (69 folders) | untimed qualification, ten rows on seven workloads | `f40f158e` | labels below |
| `records/20261223-timing-3` | development timing, 65 blocks, five processes each after one priming process | `f40f158e` | all blocks complete; 402 of 600 minutes |
| `records/20261223-timing-1` | earlier timing, five workloads | `f40f158e` | kept, not current, not reused |
| `records/20261222-rows-*`, `-admitted-*`, `-peers-*`, `-pmwr131-*`, `-pmwr-*` | superseded qualifications | `f40f158e` or `a25ec6f2` | kept, not current |
| `records/202610*` | October, product `891c23c8` | - | history |

No record is a reference record. `20261223-timing-3` gives four reasons in
its manifest: a development run; the harness was read from a mounted folder;
the image is not published; the host facts are declared by the launcher. No
release record exists (BENCH `README.md` lines 83-85).

Labels at `f40f158e` (BENCH `records/20261223-rows-NOTE.md` lines 16-27), for
the rows WS3 needs:

| Row | 10x7200 | 1166x252 | 20x23400 | 12x90_N100 |
| --- | --- | --- | --- | --- |
| PMwR 1.3-1 | same trades and balances | same | same | same |
| ledgr 0.2.2 | same trades and balances | same | same | same |
| ledgr sweep | same equity and closed trades | same | same | same |

Development clocks from `records/20261223-timing-3/summary.csv`, medians of
five, seconds. **Preliminary, of a development commit, not a published
result and not a claim.**

| Workload | ledgr cold | ledgr warm | v0.2.2 cold | v0.2.2 warm | PMwR cold | PMwR warm | ledgr / v0.2.2 warm |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| 10x7200 | 5.01 | 3.29 | 11.82 | 10.18 | 0.82 | 0.135 | 0.32 |
| 1166x252 | 4.66 | 2.44 | 14.28 | 11.89 | 2.91 | 0.257 | 0.20 |
| 500x1260 | 6.99 | 3.51 | 26.77 | 22.09 | 6.53 | 0.236 | 0.16 |
| 20x23400 | 14.09 | 11.20 | 46.44 | 45.03 | 5.11 | 0.564 | 0.25 |
| 12x90_N100 | 83.77 | 83.28 | 62.31 | 61.56 | 0.68 | 0.397 | **1.35** |
| 12x90_N100_equity (sweeps) | 30.75 | 29.46 | 32.27 | 31.28 | 0.68 | 0.367 | 0.94 |

The 12x90_N100 row is the short-run regression that revision 48 names
(MP lines 4482-4486). It is the only row where current ledgr is slower than
v0.2.2: about 833 ms per durable book against 616 ms.

Memory, same record (`memory_summary.csv`, warm peak, kB): 12x90_N100 ledgr
435,660, v0.2.2 417,444, PMwR 104,028. 20x23400 ledgr 793,016, v0.2.2 808,340,
PMwR 503,208.

**Invalidation rules stated by the bench repository**

- A result or timing is stored under an identity: engine and exact version,
  image (base digest, recipe and lock hashes, declared identifier), input
  hash, workload, launch options, settings, CPU, and the hashes of the files
  that run that engine. Timings add the host: allowed CPUs, limits, kernel,
  filesystems, container engine, power plan, storage
  (BENCH `DESIGN.md` lines 61-95).
- A new ledgr commit reruns ledgr only (lines 75-78).
- A changed package set is a new image and a new environment (lines 144-146).
- A plan correction invalidates the qualifications it touches (rule 2).
- ledgr's own development timings are never stored or promoted (lines 280-283).
- A stored block that was started once is not timed again without a stated
  correction (lines 89-93).
- `suite/ledgr.R` is shared by three rows: ledgr, ledgr v0.2.2 and the sweep
  (`bench.R` lines 230-235, `shares = "suite/ledgr.R"`).

**Reference environment.** Docker only; runs outside the container are not
supported (BENCH `DESIGN.md` lines 97-108). On this host the container runs
under Docker Desktop on WSL 2. Timing record host block: 24 logical CPUs,
`cpus_allowed` 0-23, no CPU or memory limit, High performance plan declared.

### B2. Native journal prices

| Version | Finding | Source |
| --- | --- | --- |
| PMwR 1.3-0, October, ledgr `891c23c8` | Balances and holdings agree. With `trade.at.open = TRUE` the fill happens at the open, but the journal reports the close. Example: journal 74.23009787, cash moved by 74.21064469. Called an upstream journal defect. Label: same decisions only, no ratio. | BENCH `suite/native_findings.md` lines 15, 20-25; BENCH `records/20261031-ws5-observed/README.md` lines 34-37 |
| PMwR 1.3-0, December, ledgr `a25ec6f2`, in the image | Same: "Native reported execution prices differ", `ratio_admissible: false` | BENCH `records/20261222-pmwr-12x90-qualify-1/manifest.json` lines 75-77 |
| PMwR 1.3-1, ledgr `f40f158e` | "Scores, native fill order/quantities/prices/fees, full holdings and balances qualify", `ratio_admissible: true`, on every workload | BENCH `records/20261223-rows-pmwr-12x90_N100-3/manifest.json` lines 180-182; rows NOTE line 18 |

The plan attributes the change to PMwR's own release notes for 1.3-1
(BENCH `suite/plan.md` lines 26-31). It states that no label was expected in
advance (lines 374-376). No adapter change produced the agreement: the PMwR
adapter is "unchanged from October" (line 23).

Consequence: under D2 the PMwR rows can now carry a comparable ratio. MP
still describes PMwR as a decision-only row with side-by-side clocks
(MP lines 4730-4732, 4833-4835).

### B3. Which records need requalification

Every current record was measured against ledgr `f40f158e`. The product WS3
measures is at least `4bbd890d`, and finally the frozen build.

| Row | Qualification | Timing | Reason |
| --- | --- | --- | --- |
| ledgr (durable) | rerun | rerun | The ledgr commit is in its identity. Its development timings are never stored. |
| ledgr sweep | rerun | rerun | Same; it runs the measured commit. |
| PMwR 1.3-1 | PMwR's stored results can be reused; the pair comparison with the new ledgr results must be made again | reusable only if the image, host identity and the PMwR engine files are unchanged | BENCH `DESIGN.md` lines 75-93 |
| ledgr v0.2.2 | same as PMwR | same as PMwR, with one more condition: `suite/ledgr.R` must be unchanged | it shares `suite/ledgr.R` |

Changes in Cuts 52 to 58 that touch what the adapter uses:

| Cut | Change | Effect on the bench rows |
| --- | --- | --- |
| 52 | Strategy admission and helper capture; strict preflight | The adapter's strategy must pass the new preflight. Adds per-book registration work, relevant to N100. |
| 53 | TTR calculations are captured and certified per run | The adapter uses `ledgr_ind_ttr("SMA")`. MP lines 554-556 measured about 96, 71 and 29 ms per independent book for registration, certification and engine fingerprinting. Expect the N100 row to move. |
| 54 | Typed parameters, identity rule 9, new seed derivation | Identities change. The sweep rows' seeds derive differently; the strategy is deterministic. |
| 55, 56 | Native evidence; sweep assembly | Sweep rows only. |
| 57 | Snapshot rule 6 hashed inside DuckDB; `yyjsonr` dropped | Cold clock (sealing). Must work on the image's DuckDB 2.0.0. |
| 58 | `run_id` first column; summary functions removed; schema 136 | The adapter selects by name and does not call the removed functions (checked by reading `suite/ledgr.R`). |

Three conditions decide how much peer evidence survives:

1. **If `suite/ledgr.R` has to change**, the v0.2.2 row and the sweep row
   lose their stored results and timings. The PMwR row does not.
2. **If the frozen ledgr does not run on the image's packages**, the bench
   rule is: no silent dependency update (BENCH `DESIGN.md` lines 134-136). A
   new image is a new environment, and every stored peer timing is void.
   Probe this early with an untimed `qualify`.
3. **If the host identity changes** (Docker engine update, limits, storage),
   every stored timing is void.

Revision 35's own rule (MP lines 4852-4854): "At stage C and certification,
record rerun or justified reuse under WS13; an undeclared changed dependency
requires rerun." The bench identity scheme is stricter and decides reuse
mechanically. The WS13 record can cite it.

### B4. Clocks and memory

| Topic | spike_protocol section 10 and the benchmark manual | Peer synthesis D7, D8 and revision 35 | Bench plan |
| --- | --- | --- | --- |
| Cold | Source-data preparation through the required result surface ([spike_protocol.md](../../../inst/design/spike_protocol.md) lines 111-113; [manual](../../../inst/design/manual/benchmark_methodology.qmd) lines 65-66) | Import, native preparation and first-use compilation through required results, launch and IO boundaries disclosed (synthesis lines 297-299) | From process launch through import, input reading, preparation and one run (100 for N100), outputs in memory (plan lines 383-384). One priming process per engine first, reported apart (lines 413-427). |
| Warm | From an unchanged verified snapshot: experiment setup, execution, result materialization. Anything rebuilt per experiment is inside (spike_protocol lines 114-122) | New experiment setup, execution and materialization inside; a distinct run ID per book; strategy-dependent preparation recomputed inside (MP lines 4838-4843) | Another run in the same process on the prepared input, new experiment, new run ID, indicators recomputed (plan lines 385-387) |
| Outputs inside both clocks | the required result surface | fills, cash, holdings and equity | same; ledgr's holdings projection is inside its clocks (plan lines 315-316) |
| Repetitions | - | five fresh processes; median, min, max | same (plan lines 388-391) |
| Engine order | alternate base and candidate (manual lines 213-214) | "counterbalanced engine order" (synthesis lines 305-306) | **Not counterbalanced.** Each engine in its own block; peers timed once and reused (plan lines 446-453) |
| Host | High performance, affinity 0xFFFF on P-cores (manual lines 204-217) | "High performance and inherited P-core affinity" (MP lines 4788-4791; synthesis lines 307-309) | **Container on WSL 2, CPUs 0-23, no affinity, no limit.** Power plan and storage are launcher declarations |
| Memory | The shared harness has no sampler; a protocol names an OS sampler (manual lines 357-361) | One sampler over the full child tree, working set and private bytes (synthesis lines 314-321) | **In-process read of the Linux kernel's `VmRSS` and `VmHWM` per phase, one process only.** A live child at a phase boundary refuses the run (plan lines 455-490) |
| Budget | - | D9: 20 minutes per attempt; a declared total | 20 minutes per attempt; 600 minutes per window (plan lines 492-508) |

The clock **definitions** agree with spike_protocol section 10 and D7. The
**method** departs from D7 and D8 in three places: engine order, host policy
and memory. The bench repository says so itself:

- "ledgr's accepted peer design still asks for counterbalanced engine order,
  an outside memory sampler with Windows metrics and a Windows host policy"
  (BENCH `DESIGN.md` lines 491-492).
- "ledgr's accepted text needs five edits": the missing October input hashes,
  parked containers, the Windows host policy, the clock rule that assumes that
  host, and the memory rule (lines 516-521).
- "until they do, ledgr's accepted peer design is history here, not a
  requirement" (lines 242-245).

MP revision 35 says the opposite direction holds: D2-D3 and D6-D9 are
"unchanged" (MP line 4753). **These two accepted texts disagree.** Until
ledgr's side is amended, a record made by the bench method does not satisfy
revision 35's clock and memory clauses as written.

Further disagreements between the two accepted texts:

| Topic | ledgr | Bench |
| --- | --- | --- |
| Input hashes | "Preserve the seed ... and input content hashes" (MP lines 4817-4819) | The October files and hashes were not kept; the inputs are new files from the same recipe (BENCH `DESIGN.md` lines 161-165) |
| Peer set | Six peers; "vectorbt and LEAN stay out" (synthesis lines 164-166). Revision 35 adds no peer (MP lines 4801-4802) | Eight peers including vectorbt and ml4t-backtest, plus two ledgr rows (BENCH `README.md` lines 17-24) |
| Containers | Container packaging "still parked" (MP line 4759) | The container is the only supported environment |
| Sessions | D9: 10, 100 and 1,000 | 10 and 1,000 dropped (BENCH `DESIGN.md` lines 266-267) |
| PMwR label | decision-only, no ratio | same trades and balances, ratio admissible |

The windows clocks and the container clocks are never pooled (BENCH
`DESIGN.md` lines 110-114). The Cut 28 Windows record and the bench record
agree in direction on the four scaling shapes (ledgr at 0.16 to 0.36 of
v0.2.2) but are different environments and different ledgr commits.

### B5. What remains for the four v0.3.0 rows

Can proceed now, untimed:

1. Probe `bench.R qualify --ledgr=<current commit> --workload=12x90` in the
   image. It answers three questions at once: does current ledgr build on
   DuckDB 2.0.0, does `suite/ledgr.R` still run, and do the labels hold after
   Cuts 52 to 58.
2. If the adapter must change, record the correction in the plan first
   (rule 2) and accept that the v0.2.2 and sweep rows are made again.
3. Draft the ledgr-side amendment: PMwR 1.3-1, the container and its clocks,
   the memory method, the new input files, and the wider peer set as out of
   WS3's scope.
4. Decide with the maintainer whether WS3's four rows cite PMwR only, or also
   the bench repository's v0.2.2 row as the matched comparison for
   `12x90_N100` (MP lines 645-653 asks for a v0.2.2 comparison "under the
   shared timing harness", which is the Windows harness, not the bench).

Needs the maintainer:

5. Push the eight local commits, so records sit at a public commit.
6. The open decision on a ratio for `12x90_N100_equity`
   (BENCH `DESIGN.md` lines 487-488). Not one of the four rows.

Must wait for the frozen build:

7. The qualification of the four rows against the frozen ledgr commit.
8. The release timing run: one window, the final public commit, declared
   host. PMwR's stored timings are reused if conditions 1 to 3 in B3 hold.
9. `reproduce` for a timing record is not built
   (BENCH `DESIGN.md` line 483). Certification "validates the committed record
   without running timings" (MP lines 4851-4853), so this is not blocking, but
   the record's checker result must be stated.
10. The WS13 entry: owner, invalidation set, rerun or justified reuse.

## C. Reusable comparison infrastructure in the ledgr repository

### C1. The shared timing harness

[dev/bench/timing/](../../bench/timing/): `runner.R`, `measure.R`, `check.R`,
`host.R`, `protocol.R`. It exports each arm with `git archive`, installs it
with `R CMD INSTALL` into its own library, and runs every slot in a fresh
process (runner.R lines 118-127).

```powershell
[System.Diagnostics.Process]::GetCurrentProcess().ProcessorAffinity = [IntPtr]0xFFFF; `
& "C:\Program Files\R\R-4.6.1\bin\x64\Rscript.exe" dev/bench/timing/runner.R `
  --protocol=dev/bench/timing/protocols/<id> --base=<commit> --candidate=<commit> --label=<name>
& "C:\Program Files\R\R-4.6.1\bin\x64\Rscript.exe" dev/bench/timing/check.R `
  --protocol=dev/bench/timing/protocols/<id> --record=dev/bench/timing/records/<id>/<name>/attempt-1
```

(Manual lines 377-383.) Options: `--cells=`, `--out=`, `--candidate-overlay=`,
`--disposition=` (runner.R lines 16-28). A protocol is four files and is
never edited after its first record (manual lines 256-270). At least eight
alternating pairs per cell. The harness has no memory sampler (manual lines
357-361).

Limits for WS3:

- One protocol, two arms, one `workloads.R`. The workload must branch on the
  arm's API when the base is v0.2.2. Cut 28 did exactly that.
- Dependencies come from the host library for both arms. Both arms therefore
  run DuckDB 2.0.1 today.
- The N100 lifecycle (100 books in one process, cold and warm) is not a
  protocol yet. A cold first-use cell uses one call per fresh process
  (manual lines 319-320).

### C2. Existing v0.2.2 arms under the shared harness

| Protocol and record | Base | Candidate | Cells | Result |
| --- | --- | --- | --- | --- |
| [cut28-switch-1](../../bench/timing/protocols/cut28-switch-1/protocol.md), record `v022-switched/attempt-1` | `7539be45` | `aeeb87d7` | eight: run and fold on 10x7200, 20x23400, 500x1260, 1166x252 | switch / v0.2.2 run: 0.36, 0.29, 0.21, 0.28 ([record README](../../bench/timing/records/cut28-switch-1/README.md) lines 34-40) |
| ws5-timing-1, label `cut11-milestone-v022` | `7539be45` | `cad309f4` | six shape cells | [milestone_timing.sh](../../bench/v0_2_3_cut11_milestone/milestone_timing.sh) lines 19-20 |
| ws4b-timing-1, label `v022-release-final` | `7539be45` | WS4b candidate | 96 rows | TY line 15519 |

Exact command of the Cut 28 v0.2.2 record
([timing_driver.ps1](../../bench/timing/records/cut28-switch-1/tools/timing_driver.ps1) lines 10-11, 21):

```powershell
& $rs dev/bench/timing/runner.R --protocol=dev/bench/timing/protocols/cut28-switch-1 --base=7539be45 --candidate=aeeb87d7 `
  --candidate-overlay=dev/bench/v0_2_3_lean_tuning_profile/descriptors.R,dev/spikes/r_floor/fixture.R `
  --label=v022-switched `
  --cells=run_10x7200,fold_10x7200,run_20x23400,fold_20x23400,run_500x1260,fold_500x1260,run_1166x252,fold_1166x252
```

Reusable from it: the v0.2.2 strategy body, the work string (fill count, final
equity at 17 digits, digest of economic fill columns), and its stated
exceptions (protocol lines 110-124). It does not run slice 2 or the facts
workload on v0.2.2, because v0.2.2 has no public equivalent.

**Not verified:** whether the cut28 `workloads.R` candidate branch still runs
on the current API. A new protocol folder is required anyway, because an
existing protocol is never edited.

### C3. Recent protocols on the current product

| Protocol | Base | What it times | Notes |
| --- | --- | --- | --- |
| [cut52-helpers-1](../../bench/timing/protocols/cut52-helpers-1/protocol.md) | `19c05266` | 26 cells: preflight, construct, run, repeat, 10x7200 and 500x1260 run and fold, sweeps, walk-forward, save, select, promote, inspect | 12 pairs; reuses the Cut 28 crossover for the two large books |
| [cut56-assembly](../../bench/timing/protocols/cut56-assembly/protocol.md) | `ed259ed0` | warm 1,000-candidate sweep and a walk-forward session | eight pairs; companion `dev/bench/cut56/verify.R`, `trace.R`, `rows.R`, `columns.R` |
| [cut57-snapshot](../../bench/timing/protocols/cut57-snapshot/protocol.md) | `be7c1d87` | eleven snapshot-verification cells, including the frozen 5,481,906-bar private input | 12 pairs; companion scripts under `dev/bench/cut57/` |

Cut 56 companion commands ([cut56 README](../../bench/cut56/README.md) lines 10-33):
`columns.R <rows.rds>`, `rows.R <rows.rds> base|candidate`,
`verify.R <scratch> <sweep|walk> base reference`, then `base check`,
`trace.R <arm> <sweep|walk>`.

Cut 57 installs its base by `git -C <repo> archive` into a new private
library and runs `Rscript --vanilla` processes with no source loading
([cut57 README](../../bench/cut57/README.md) lines 10-20). Its command list is at
lines 22-37 of that file (`base.R`, `posting.R`, `edges.R`, `ties.R`,
`check.R`, `links.R`, `repeat.R`, `shape.R`, `oracle.R`).

### C4. Other reusable pieces

| Piece | Command | Use for WS3 |
| --- | --- | --- |
| Pin outcome comparison | `oracle_candidate.R --lib=<library> --out=<dir>` then `oracle_check.R --records --manifest --candidate --out [--accepted]` (A3) | The "pin outcomes" obligation, after a probe |
| Pin fixture extraction | `Rscript --vanilla dev/pin_reference/extract-pin-reference.R --pin=<pin-outcomes-7f65733f> --fifo=<pin-outcomes-7f65733f-fifo-live> --out=<temporary directory> [--refusals=...] [--topic=...]` | Shows which pin values the suite already checks |
| Dense oracle | `dense/check.R`, `dense/gut.R` (A2) | Needs repair first |
| Private real-data gate | RES `worker.R`, `compare.R`, `collect.R`, `check.R`, `launcher.R` (A4) | Needs a port and a candidate-format W1 rebuild |
| Minimum environment | `Rscript --vanilla dev/bench/v0_2_3_install_floor/build_library.R --snapshot=2026-10-24 --lib=<new lib>`, then `verify.R`, `run_floor_checks.R`, `gut_verify.R` with `--lib=<new lib>` ([closeout.md](../../bench/v0_2_3_install_floor/closeout.md) lines 110-114) | Builds a pinned dependency library. Useful to give both arms DuckDB 2.0.0, as the v0.2.2 reference had |
| Host launch | `dev/bench/v0_2_3_lean_tuning_profile/pcore.ps1` (manual lines 224-226) | In-process profiles under P-core affinity |
| Legacy peer driver | `dev/bench/peer_benchmark/peer_benchmark.R --preset smoke|record` | Historical; retires through Amendment 1's gate |

## Places where documents disagree

1. PMwR pin: MP says 1.3-0; BENCH uses and has qualified 1.3-1 (B1).
2. PMwR label: MP expects decision-only; BENCH records same trades and
   balances (B2).
3. Session-ID inputs: CT 857-862 omits the package version and the session
   schema version that the code hashes (A6).
4. Reproduction key version: CT says v2, v5 and v4 in three places; code v5 (A6).
5. MP's line link `#L222-L236` no longer points at the version input (A6).
6. A0: retired as an anchor (MP 3031-3039) but still named as live in
   revision 35 (MP 4769, 4800) (A3).
7. Dense oracle: MP 568-570 says "Reproduce the dense oracle"; the lane has
   been stale since 2026-11-29 and its repair is owed by WS3 (A2).
8. Peer method: MP 4753 says D2-D3 and D6-D9 are unchanged; BENCH DESIGN
   says the accepted peer design "is history here" and departs on engine
   order, host policy and memory (B4).
9. Input hashes: MP 4817-4819 says preserve them; none were ever recorded (B4).
10. Peer set and containers: synthesis and MP exclude vectorbt and park
    containers; BENCH has eight peers and is container-only (B4).
11. v0.2.2 comparison for `12x90_N100`: MP 645-653 asks for the shared
    Windows harness; the only existing record is the bench container row (B5).
12. NEWS line 266 names a function that NEWS line 95 says is removed (A5).

## What would make a v0.2.2 comparison invalid

| Risk | Why | Guard |
| --- | --- | --- |
| Wrong build taken for v0.2.2 | About thirty libraries report version 0.2.2; one is the tag | Check the commit marker, not the version |
| Cash-constrained fixed basket | v0.2.2 overspends where current ledgr refuses | Ample cash, or classify as a changed rule |
| Native SMA, EMA or RSI in the workload | Cut 53 changed their windows | Use TTR-backed indicators, or classify |
| Prices with more than eight decimals | v0.2.2 rounds bars and booked fills | Round inputs to eight decimals, as the scaling inputs do |
| Seeded or random strategies | Cut 4 and Cut 54 changed the draws | Deterministic strategies only |
| Strategy reads `ctx$run_id` in a sweep | Now the candidate label | Do not read it |
| Several dividends or actions on one pulse | Cuts 50 and 57 changed posting order | Compare event sequences first |
| Comparing identities | Every hash, ID and key differs by design | Compare economic tables; map IDs one to one |
| Shared store or prepared features | Schema 124 against 136 | One store per arm from the same bars |
| DuckDB 2.0.1 under v0.2.2 | No Roaring workaround before Cut 42 | Record the version; prefer 2.0.0 for both arms |
| Different outputs retained | A durable run, a sweep and an equity-only run keep different evidence | Name what each arm retains (MP 655-658) |
| Pooling container and Windows clocks | Different environments | Never pool; state the environment per number |
| Timing a development commit as the release | Bench timings are of `f40f158e` | Rerun on the frozen build |
| Real-data roots across `qlcal` versions | The adapter records the version in the snapshot | Pin `qlcal` for both arms |

## Not verified here

- Whether `dense/check.R`, `oracle_candidate.R`, the cut28 `workloads.R` and
  the private `worker.R` run on `4bbd890d`. Each needs a short untimed probe.
- Whether current ledgr builds and seals on the bench image's DuckDB 2.0.0.
- The trace from `attr(candidate_row, "sweep_id")` to `meta$sweep_id` in the
  reproduction key. The contract states the dependency (CT 903-904); only the
  two ends were read.
- Whether any PMwR library exists on the Windows host. None was found under
  `C:/Users/maxth/ledgr-wt`, `E:/ledgr-data` or the user library.
