# WS11b · Public API inventory

| Research task | Observation and consequence | Classification | M1 status | Proposed remedy and owner | Evidence |
| --- | --- | --- | --- | --- | --- |
| 1–2 · Discover and develop an indicator | The registration, lookup and listing help examples reach into the private registry environment for cleanup. A learner sees a private pattern where a supported operation already exists. The public probe registered, looked up, listed and removed an indicator and verified its absence afterward. | Discoverability or teaching issue | `new` | Use `ledgr_indicator_remove()` for example setup and cleanup. WS12. | [Example scan](agreement.txt), [installed public probe](public-probe.txt) |
| 3–4, 6 · Read recorded decisions and run evidence | The old completion, valuation and corporate-action help names are result classes. The installed `summary(bt)` returns a reusable value, and each focused read matched its component. All backtest result kinds in the probe carried `run_id`, including zero-row trades. | No demonstrated problem | `baseline` | Retain the focused reads and teach class help through the `summary()` entry point. WS12. | [Alias and export checks](agreement.txt), [observed schemas](public-probe.txt) |
| 5–6 · Find a held-out evaluation and reconstruct its settings | The session catalogue located an ID without opening the whole study. The candidate comparison returned the same four rows before and after reopening. Live test-run entries were backtest handles, and reopened entries were IDs, as the help describes. | No demonstrated problem | `baseline` | Teach the lookup and reopening path using documented values. C1/C2 own the separate workflow and resource assessment. | [Session and comparison witness](public-probe.txt), [open help](../../../../man/ledgr_walk_forward_open.Rd) |
| 5–6 · Inspect the strategy in a saved sweep | `ledgr_sweep_strategy()` verified source identity directly on a compact saved sweep. Default inspection returned a source record without recovering a function. Its shared reference topic is indexed in Experiment Store. | No demonstrated problem | `baseline` | Retain the saved-sweep form and teach the distinction between shared strategy source and candidate settings. WS12. | [Saved-sweep witness](public-probe.txt), [strategy help](../../../../man/ledgr_run_strategy.Rd) |
| 5 · Select from the reviewed population | The baseline S3 registrations have no sweep-review candidate method. The accepted direct extraction path preserves the ranked population and selection provenance, with an explicit position or ID and independent eligibility checks. | Existing accepted obligation | `pending-M1` | Recheck dispatch, documentation and callers after Q6 integration. M1 and WS12. | [Dispatch census](dispatch.csv), [revision 65 record](../../../../inst/design/ledgr_v0_2_3_spec_packet/macro_plan.md#revision-65-2026-12-28) |
| 1–6 · Find reference topics and articles | Current reference entries resolve, and all 28 article entries have sources. Both retired topics named by the Cut 47 handoff are absent. The Cut 58 qualification separately recorded a home-page failure in downlit during the full site build. | Existing accepted obligation for the site build | `baseline` | Retain the backtest result method entries. Carry the accepted home-page exception to its existing WS12 publication repair. | [Reference and article checks](agreement.txt), [Cut 58 site evidence](../../cut58/ws119/pkgdown/README.md) |

## Verified counts and agreement

The package baseline is `4bbd890d`, with Cut 58 product at `e062efe0`.
The audit branch adds baseline and environment records. The package used
here is the dedicated installed ledgr 0.3.0 described in [baseline.md](../baseline.md)
and [environment.md](../environment.md).

- **184 explicit function exports.** There are 184 physical `export(` lines,
  184 parsed directives with distinct names, and 184 installed namespace
  exports. Their name sets agree, and every name has an Rd alias in both
  the checkout and installed help. The attached package also supplies two
  documented lazy datasets, `ledgr_demo_bars` and `ledgr_demo_pit_inputs`.
- **107 S3 registrations.** The 107 physical lines, distinct parsed
  generic/class pairs and installed registration rows agree. The installed
  method identities agree for all 107. Ordinary generic lookups include
  base and imported generics. `Math` and `Ops` are base group generics and
  resolve through their group registrations. There are 43 exact method
  aliases and 64 without an individual alias. Four lack an exact,
  generic or class-specific ledgr help match in the mechanical check.
  The state-view methods implement the documented `ctx$state` reads, and
  the executable-grid and fact-family prints serve the documented
  constructor results. These cases do not call for separate callable
  method exports.
- **164 Rd topics and 663 distinct aliases.** The installed alias set
  matches the worktree. There are 420 condition aliases. Two share a
  spelling with an internal function and document the condition class.
  The three retired producer names document result values. The check finds
  zero unresolved aliases and zero remaining documented, non-exported
  callable names after identifying the aliases by their documented roles.
- **121 Rd example blocks parsed.** The static call check finds zero
  direct calls to non-exported ledgr functions. A separate explicit
  namespace-lookup check identifies the three registry examples in the
  findings table. The focused public probe exercised the replacement
  recipe. The earlier reference build ran reference examples.
- **163 reference topics and 28 article navigation entries resolve.**
  The remaining Rd topic is explicitly internal
  (`print.ledgr_indicator_bundle`). Both `LEDGR_LAST_BAR_NO_FILL` and
  `ledgr_backtest` are absent from reference navigation and installed help.
  Print, summary, close, plot and tibble methods for backtests remain
  discoverable. The pinned install used `--no-docs`; the navigation check
  uses the source articles. Cut 58 built the reference, all articles and
  NEWS on a staged copy.

## Cut 58 results and presentation

| Public surface | Installed evidence and use |
| --- | --- |
| `summary(bt)` and `what =` | A `ledgr_backtest_summary` list supplies metrics, withheld values and reasons, schedule, warm-up, execution timing, quantity steps and off-session bars, with completion, valuation, actions and sizing values. The four focused calls matched those components. The leading print highlights status, achieved bounds and evidence disclosure. |
| `ledgr_run_preparation(snapshot, run_id)` | In the probe, one native feature returned its effective definition, parameters, warm-up, provider evidence and `DONE` status. This read records preparation for the exposed attempt. Evidence about what the callback consulted requires another source. |
| `ledgr_walk_forward_list(snapshot)` and `wf$candidate_comparison` | The catalogue returned one session. The comparison returned all four training/evaluation candidate rows across two folds with selection, score state and linked test ID. `ledgr_walk_forward_grid()` supplies the admitted settings as a separate read. |
| `run_id` columns | Character and first on equity, returns, fills, trades and availability, including zero-row trades. Ledger, diagnostics and reconciliation also contained it. The direct fills reader and `ledgr_results(bt, "fills")` returned identical column names and vectors in the witness and had different classes. |
| Cut 58 presentation controls | The witness records the backtest and summary leads, run explanation, preparation, sweep settings, review preview, candidate, promotion, walk-forward, admitted grid, candidate comparison and degradation output. The [Cut 58 gallery comparison](../../cut58/ws119/README.md#gallery-replay) supplies the broader before/after coverage. Print text is presentation. Use documented values for programmatic analysis. |

## Evidence index

| File | Reproduction or use |
| --- | --- |
| [inventory.R](inventory.R), [families.R](families.R) | Parse NAMESPACE and Rd, independently compare the installed tables, resolve pkgdown configuration, and apply editorial responsibility assignments. |
| [exports.csv](exports.csv), [dispatch.csv](dispatch.csv) | Per-surface inventory and per-method reconciliation. Filter `surface_type == "explicit export"` for the export denominator. The 897 rows also cover registered methods, data, class/condition names, documented attributes, schemas, callback members and help-only topics. |
| [agreement.txt](agreement.txt), [reference.csv](reference.csv), [articles.csv](articles.csv) | Counts and exceptions, expanded reference topic placement, and article navigation and source coverage. |
| [public_probe.R](public_probe.R), [public-probe.txt](public-probe.txt) | Public help and installed-package witness. Fixtures follow the small synthetic example in `ledgr_walk_forward_list` help. |
| [census.md](census.md), [census.csv](census.csv) | E1 by responsibility and research task, with deltas from v0.2.2 and WS11. |
| [extension_points.md](extension_points.md) | E4 by authoring and consumption interface, with stable contract-group addresses and existing test witnesses. |

Invoke the scripts with the pinned Rscript executable and absolute script
paths. The census takes `<worktree> <output-dir>` and optional private
production R directories. The public probe takes the output text path.
Use the inventory area or its dedicated scratch directory for outputs.

The caller columns are static leads. Example bodies and exported function
bodies use parsed direct calls. The README, article, test and dev columns
give repository-relative source files with a literal matching name. These
include assertions and prose references. For non-callable components the
producer can serve as the caller anchor. Indirect dispatch, aliases to
functions assigned at runtime, and dynamically assembled calls may add
consumers. Responsibility and workflow tags are editorial assignments.

The recorded census ran against one private production source directory for
Sharadar. It found 108 qualified call sites across 25 inventoried APIs, all
names present on the install, with zero literal triple-colon calls. The
private column contains aggregate counts by API. No current private crypto
production directory was available to this census. The historical crypto
spike contributes public `dev/` references, and current crypto dependency
claims belong to E3. Without private inputs the script leaves those counts
unmeasured.

Revalidate the Q6 dispatch and teaching path, performance and retained
evidence readers, and retry/reopen examples after M1. The accepted provider
attestation referral and pkgdown exception stay with their recorded owners.
No new correctness, data-loss, M1-conflict or adapter-boundary escalation
arose in this inventory.
