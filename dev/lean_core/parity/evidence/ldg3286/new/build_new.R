# LDG-3286 supplement (part): writes new_rows.csv (R198 onward) and
# census_dispositions.csv from census.csv, the gap census and the hand
# decisions below. Each decision was made by reading the unit's code.
#   Rscript build_new.R <ldg3286 dir>
dir <- commandArgs(TRUE)[[1L]]
new <- file.path(dir, "new")
cen <- utils::read.csv(file.path(dir, "census.csv"), stringsAsFactors = FALSE)
gap <- utils::read.csv(file.path(new, "gap_census.csv"), stringsAsFactors = FALSE)

# ---- the new rows -----------------------------------------------------------
G <- "Cut 28 gate: "
row <- function(id, file, test, claim, asserts, depends_on, handling, target, justification, question = "",
                before = "", after = "", detector = "", witness = "", demo = "")
  data.frame(row_id = id, file = file, test = test, claim = claim, asserts = asserts, depends_on = depends_on,
             in_seed = "no", probe_status = "n/a (supplement)", handling = handling,
             target_or_authority = target, justification = justification, question = question,
             before_block = before, after_block = after, replacement_detector = detector,
             registered_witness = witness, demonstration = demo, stringsAsFactors = FALSE)
runner_target <- function(calls) paste0(
  "Representation remap (holistic A H4, B H7; LDG-3290): the private runner requires a prepared substrate. Each listed call gains ",
  "history_substrate = ledgr_test_config_substrate(<the same config>) (row R202), built before the call; fixtures, run ids, controls ",
  "and oracles unchanged. Calls: ", calls, ". ", G, "the NULL path exists until LDG-3290 removes it, and R202's helper needs the switched ",
  "preparation function.")
runner_just <- "B H7: 'The 44 test calls need a remap with its own stated reason; they test the runner, not the preparation.' The reason: no product caller reaches the NULL path, so the fixture keeps its config and only the substrate it used to build inside the runner is built by the one preparation function."
rows <- rbind(
  row("R198", "helper-fold-probe.R", "<new helper file> ledgr_test_fold_probe / ledgr_test_probe_check / ledgr_test_fn_probe", "",
      "S2 fold probe: builds a probed copy of ledgr_fold_envelope_plain's body (wrap, replace, mark), installs it as the ledgr_fold_envelope seat for one block with the production dispatch, records events; ledgr_test_fn_probe does the same for top-level functions (R132's ledgr_lot_simple/ledgr_lot_general).",
      "the seam seed (rfc_lean_core_test_seams_v0_2_3_seed.md) Sections 4.2 and 6; the name map's closure names", "a",
      "Seam design LDG-3284, S2 (seed Section 4.2) and the function probe of Section 6. Binding once the seed is accepted after its Type 2 review. Cut 28 gate: the envelope body it probes exists in R/ only after the switch.",
      "A test change beyond the LDG-3280 rows (seed 4.2 says LDG-3286 rows it). No production code; it addresses closures by their name-map names.",
      "Accepted only with the seed; the helper's exact text is LDG-3291's.",
      "(none: new file)", "seed 4.2 interface, in outline", "the helper's own refusals: a wrap/replace/mark naming a closure not defined exactly once, an anchor not matching exactly once, a seat never entered, a fired closure with no event, a silent closure with one",
      "LDG-3291 shows each refusal on a deliberately wrong probe specification (a renamed closure, a non-matching anchor, an unfired wrap)", "CUT 28 GATE"),
  row("R199", "helper-debug-mode.R", "<new helper file> observed debug mode", "",
      "Runs first, records the observed .ledgr_debug flag in the run output, and fails when the observed mode differs from LEDGR_INTERNAL_DEBUG; checks one retained debug-only assertion fires in debug and returns in production (seed 8.6 points 1 and 3).",
      "seed Section 8.5, 8.6; LDG-3285's class (a) site for point 3", "a",
      "Seam design LDG-3284, seed Section 8.5. Cut 28 gate: the flag and .onLoad exist only after LDG-3287.",
      "Requesting debug is not evidence that assertions ran (LDG-3284 acceptance); this helper is the suite's observation.",
      "Which class (a) site is point 3's assertion (seed 8.6 leaves it to LDG-3285; not yet named in classify_debug_sites.csv).",
      "(none: new file)", "seed 8.5", "observed flag value and one debug-only refusal", "a helper run with the variable set to 1 against a package loaded with 0 fails", "CUT 28 GATE"),
  row("R200", "testthat.R", "<entry> tests/testthat.R debug default", "",
      "Sets LEDGR_INTERNAL_DEBUG to \"1\" before library(ledgr) when unset, so R CMD check runs the suite with debug on.",
      "seed Section 8.5", "a",
      "Seam design LDG-3284, seed Section 8.5 (AGENTS.md: the suite runs debug on). Cut 28 gate.",
      "The one change to the check entry; local runs set the variable themselves (LDG-3291's two suite runs).", "",
      "library(testthat); library(ledgr); test_check(\"ledgr\")", "if (!nzchar(Sys.getenv(\"LEDGR_INTERNAL_DEBUG\"))) Sys.setenv(LEDGR_INTERNAL_DEBUG = \"1\") before library(ledgr)",
      "R199's observed-mode record", "R CMD check log shows the observed mode on", "CUT 28 GATE"),
  row("R201", "helper-candidate.R", "<new helper file> ledgr_test_candidate_source", "",
      "Returns the source of a named package function, nested stage closures included, from R/ through ledgr_test_source_root(); errors on a missing or doubly defined name.",
      "LDG-3280 README F11 (post-switch helper form); remaps/helper-candidate.R", "b",
      "Representation: the LDG-3280 remaps read candidate sources from getOption(\"ledgr.candidate_lean\"); after the switch the same function reads R/ (LDG-3280 README, 'The helpers after the switch'). Cut 28 gate: R/ holds the lean code only after the switch.",
      "Cut 28 adds this file to tests/ (LDG-3280 README) but no inventory row names it. Every static remapped row depends on it.", "",
      "(none: new file; scratch form remaps/helper-candidate.R)", "the same walk over ledgr_test_source_root()/R", "missing or doubly defined name errors",
      "a static row's block fails when its scanned function is renamed or duplicated", "CUT 28 GATE"),
  row("R202", "helper-fixtures.R", "<new helper> ledgr_test_config_substrate", "",
      "Builds the prepared history substrate for a hand-built run config (snapshot, universe, scoring range, opening, availability) through the package's one preparation function, as ledgr_run_experiment() does for an experiment.",
      "ledgr_history_substrate_for_experiment (lean preparation, B H7); A H4 (runner requires a substrate)", "b",
      paste0("Representation (A H4, B H7, LDG-3290). ", G, "the preparation function takes an experiment today (R/history-substrate.R; prepare.R:118); the helper's shape depends on Cut 28's final signature."),
      "No product caller of ledgr_run_config() omits the substrate after the switch (A H4); the test calls need one. The helper uses the product preparation, so no second preparation exists.",
      "Maintainer: the config-level runner tests hold a config, not an experiment. Should (a) this helper build the substrate from the config through the preparation function (needs a config-to-preparation entry, or a minimal experiment built from the config), or (b) the blocks build experiments and call ledgr_run() (fixture change: c rows)? (a) keeps fixtures and oracles; this supplement assumes it.",
      "(none: new helper)", "ledgr_test_config_substrate(cfg)", "the substrate the runner previously built on its NULL path, now passed in; the runner's owner and coverage check on a supplied substrate stays",
      "a substrate built for another universe or range fails the runner's owner check (existing refusal)", "CUT 28 GATE"),
  row("R203", "test-acceptance-v0.1.0.R", "AT2; AT3; AT5/AT6/AT7; AT8; the final-pulse policy records a diagnostic and no fill; AT12", "",
      "Each block runs hand-built configs through ledgr_run_config()/ledgr_run_fold() with no substrate and asserts registration, determinism, accounting identities, restart, final-pulse policy and raw-bar refusal.",
      "ledgr_run_config / ledgr_run_fold NULL-substrate path (R/backtest-runner.R:418-489, 621-662)", "b",
      runner_target("lines 37, 88, 89, 228, 299, 302, 321, 367, 411"), paste(runner_just, "AT12's raw-bars refusal must still precede the fold: the helper must not refuse first with another class; checked at the gate."),
      "AT12 asserts a refusal before the fold for raw bars; if preparation refuses first, the class must match or the row returns to the maintainer.",
      "ledgr_run_config(cfg, run_id = run_id)", "ledgr_run_config(cfg, run_id = run_id, history_substrate = ledgr_test_config_substrate(cfg))",
      "unchanged oracles", "unchanged (each block's own assertions)", "CUT 28 GATE"),
  row("R204", "test-acceptance-v0.1.1.R", "AT7: Tamper detection on load (runner); AT8: Subset universe allowed; AT9: Per-instrument coverage validation fails on ragged coverage", "",
      "Runner-level tamper refusal (LEDGR_SNAPSHOT_CORRUPTED), subset universe, ragged coverage refusal, all through ledgr_run_config() with no substrate.",
      "NULL-substrate path; the runner's repeated coverage check (A H4: goes on the ledgr_run path)", "b",
      runner_target("lines 254, 289, 336"),
      paste(runner_just, "AT7 and AT9 assert refusals: the substrate is prepared after the tamper and from the ragged snapshot, so the refusal must come with the same class from preparation (coverage) or from the runner's snapshot verification (tamper); the gate checks each class."),
      "If preparation raises a different class for ragged coverage than the runner did, AT9 needs a c row; the refusal census lists the coverage refusal as production_retained_elsewhere.",
      "ledgr_run_config(cfg, run_id = \"run-v011-tamper\")", "ledgr_run_config(cfg, run_id = \"run-v011-tamper\", history_substrate = ledgr_test_config_substrate(cfg))",
      "unchanged refusal classes", "unchanged", "CUT 28 GATE"),
  row("R205", "helper-fixtures.R", "<new helper> ledgr_test_hydrated_bars, and the nine substrate-constructor call sites", "",
      "Fixture helpers and blocks build a history substrate from an in-memory long bar frame: ws43_history_substrate (helper-indicator-history.R), ws41_history_fixture and LTB-0292 (test-history-substrate.R, 4 sites), ledgr_test_execution_substrate (test-execution-spec.R), ws42_hostile_substrate (test-history-frame.R), ws43_panel_substrate (test-indicator-causality.R), ledgr_risk_fold_test_execution (test-risk-fold.R); about 60 blocks use them.",
      "ledgr_history_substrate_bar_matrices: replace_body with prepare.R's, which takes only hydrated bars (switch_list; B H7)", "b",
      "Representation: after the switch the constructor takes hydrated bars (the instruments x sessions planes and the duplicate flag), not a frame. ledgr_test_hydrated_bars() (after_1.R) fills the planes from the fixture frame exactly as the pin's bar_matrices did; each call site passes bars = ledgr_test_hydrated_bars(<frame>, <ids>, <axis>) (sites.csv). Fixtures and oracles unchanged. The class string follows the hydrated-bars class the name map gives (candidate: lean_bars).",
      "The census patterns did not name this subject: the constructor keeps its name, only its callee is replaced. The LDG-3280 suite run never exercised it, because the harness replaced bar_matrices only inside the lean environment (prepare.R:10-13).",
      "Maintainer: accept a test-side builder (keeps every fixture and oracle; demonstrated) rather than sealed-snapshot fixtures (fixture change) or a product data-frame branch (B H7 says one hydration owns bar_matrices).",
      "bars = bars,  (per site, sites.csv)", "bars = ledgr_test_hydrated_bars(bars, <ids>, <axis>),  (per site, sites.csv); plus the builder (after_1.R)",
      "identity: every fixture's substrate equals the pin's; the duplicate refusal keeps its class",
      "identity_probe.csv: a transposed cell index and a lost duplicate flag are both rejected", "DEMONSTRATED (identity probe, remaps/R205)"),
  row("R206", "test-availability-features.R", "[LTB-0073] strict feature matrices survive every execution route; [LTB-0074] public TTR SMA shares the strict-window contract", "LTB-0073, LTB-0074",
      "Restart route: ledgr_run_fold(config, max_pulses) on a public experiment's config, then ledgr_run_config resume; strict matrices equal across routes.",
      "NULL-substrate path", "b", runner_target("lines 302, 307, 733, 738"), runner_just, "",
      "ledgr:::ledgr_run_fold(direct_cold$value$config, ...)", "the same call with history_substrate = ledgr_test_config_substrate(direct_cold$value$config)",
      "unchanged", "unchanged", "CUT 28 GATE"),
  row("R207", "test-corporate-action-cash.R; test-corporate-action-recovery.R", "[LTB-0036] public run posts one gross dividend and reports it; [LTB-0054] durable resume after disposition is exactly once", "LTB-0036, LTB-0054",
      "Partial ledgr_run_fold then a fresh ledgr_run_config attempt; one dividend / one disposition each.",
      "NULL-substrate path", "b", runner_target("test-corporate-action-cash.R 386, 391, 501, 507; test-corporate-action-recovery.R 109, 110, 125"),
      paste(runner_just, "LDG-3280 excluded both on 'ledgr_run_fold kept'; A H4 now changes that function's contract, so the exclusion no longer holds."), "",
      "ledgr:::ledgr_run_fold(config, ...)", "the same call with history_substrate = ledgr_test_config_substrate(config)", "unchanged", "unchanged", "CUT 28 GATE"),
  row("R208", "test-experiment-run.R", "pulse_seed strategies reproduce across continuous and resumed runs; seeded ambient RNG strategies restart from pulse one", "",
      "Continuous vs partial-then-fresh runs through ledgr_run_config/ledgr_run_fold give the same pulse seeds and draws.",
      "NULL-substrate path", "b", runner_target("lines 212, 213, 218, 269, 275, 276"),
      paste(runner_just, "LDG-3280 excluded both ('ledgr_run_fold kept'); A H4 changes its contract."), "",
      "ledgr_run_config(cfg_clean, run_id = \"pulse-seed-clean\")", "the same call with history_substrate = ledgr_test_config_substrate(cfg_clean)", "unchanged", "unchanged", "CUT 28 GATE"),
  row("R209", "test-fifo-opening-positions.R", "[LTB-0023] resume after partial opening-position liquidation does not double-count cost basis", "LTB-0023",
      "Partial ledgr_run_fold then ledgr_run_config; cost basis counted once.", "NULL-substrate path; fifo_opening_config (R183)", "b",
      runner_target("lines 123, 126"), runner_just, "", "ledgr:::ledgr_run_fold(cfg, run_id = run_id, control = list(max_pulses = 1L))",
      "the same call with history_substrate = ledgr_test_config_substrate(cfg)", "unchanged", "unchanged", "CUT 28 GATE"),
  row("R210", "test-position-facts-context.R", "restart rebuilds position facts from pulse one; durable restart preserves carried opening anchors", "",
      "Partial ledgr_run_fold then fresh ledgr_run_config; position facts and carried anchors rebuilt from pulse one.", "NULL-substrate path", "b",
      runner_target("lines 212, 216, 278, 281, 285"), paste(runner_just, "LDG-3280 excluded both ('ledgr_run_fold kept'); A H4 changes its contract."), "",
      "ledgr:::ledgr_run_fold(config, run_id = \"facts-resume\", control = list(max_pulses = 3L))",
      "the same call with history_substrate = ledgr_test_config_substrate(config)", "unchanged", "unchanged", "CUT 28 GATE"),
  row("R211", "test-runner-snapshots.R", "runner can use a SEALED snapshot and a subset universe; [LTB-0564] runner validates split run and snapshot stores once; [LTB-0001] tamper detection fails loud when SEALED snapshot is mutated; coverage validation fails loud for ragged per-instrument coverage; runner rejects non-SEALED snapshots", "LTB-0564, LTB-0001",
      "Runner-level snapshot use, split stores, tamper, ragged coverage and non-sealed refusals through ledgr_run_config() with no substrate.",
      "NULL-substrate path; the runner's coverage check (A H4)", "b", runner_target("lines 84, 110, 281, 347, 357"),
      paste(runner_just, "LTB-0564 counts snapshot validations ('once'): preparing the substrate adds a verification before the runner's, so the count may change; the gate checks it. The three refusals keep their classes or the row returns to the maintainer."),
      "LTB-0564's 'validates once' count: does the helper's preparation count as a second validation? If so the block needs a c row with an authority.",
      "ledgr_run_config(cfg, run_id = \"run-snapshot-1\")", "the same call with history_substrate = ledgr_test_config_substrate(cfg)", "unchanged", "unchanged", "CUT 28 GATE"),
  row("R212", "test-runner.R", "runner executes a minimal end-to-end run and writes outputs; low-level runner rejects opening positions outside the universe; runner resume appends ledger events without duplicate event_seq and rebuilds tail; runner refuses to resume on config hash mismatch; [LTB-0007] post-fold failure preserves evidence and resumes finalization", "LTB-0007",
      "Runner end-to-end, opening refusal, fresh replacement, config-hash refusal and finalisation recovery through ledgr_run_config()/ledgr_run_fold() with no substrate.",
      "NULL-substrate path", "b", runner_target("lines 63, 102, 126, 137, 153, 165, 240, 279, 299"),
      paste(runner_just, "The opening-outside-universe refusal must still come from the runner (or preparation with the same class)."), "",
      "out <- ledgr_run_config(cfg)", "out <- ledgr_run_config(cfg, history_substrate = ledgr_test_config_substrate(cfg))", "unchanged", "unchanged", "CUT 28 GATE"),
  row("R213", "test-history-substrate.R", "[LTB-0332] removed history representations stay removed", "LTB-0332",
      "Substrate field sets; the per-pulse bar packet's fields and its missing-bar cell; provider and removed-function checks; readers' source calls.",
      "ledgr_history_substrate_bar_packet (deleted: A H5)", "b,c",
      paste0("c (holistic A H5, Cut 28 decision 9, LDG-3290): the packet builder is deleted. Its half becomes: 'ledgr_history_substrate_bar_packet' joins the removed-name list, and the cutoff cell it showed (AAA has no bar at session 2) is asserted on the plane the fold reads: identical(is.na(substrate$bars$close[, 2L]), c(TRUE, FALSE)) and identical(substrate$bars$observed[, 2L], c(FALSE, TRUE)). b: the fixture's substrate is built through R205. Every other assertion unchanged. ", G, "the packet exists until LDG-3290 deletes it."),
      "A H5: 'Direct packet tests, including test-history-substrate.R:1842 ... need an explicit disposition against the actual plane/context boundary.' The tested cutoff property is kept on the plane.", "",
      "packet <- ledgr:::ledgr_history_substrate_bar_packet(substrate, 2L); expect names(packet) == c(ts_utc, instrument_id, open, high, low, close, volume, observed); expect is.na(packet$close) == c(TRUE, FALSE)",
      "expect is.na(substrate$bars$close[, 2L]) == c(TRUE, FALSE); expect substrate$bars$observed[, 2L] == c(FALSE, TRUE); 'ledgr_history_substrate_bar_packet' added to the removed list",
      "the plane cell and the removed-name check", "re-adding the packet builder fails the removed check; a plane that marks AAA observed at session 2 fails the cell check", "CUT 28 GATE"),
  row("R214", "test-accounting-core-consolidation.R", "[LTB-0019] flat lot carrier preserves independent FIFO arithmetic", "LTB-0019",
      "Typed-book FIFO arithmetic, deep books and a fractional multi-lot reversal whose net equals its lots within 4 dust tolerances.",
      "ledgr_lot_dust_tolerance (deleted: addendum 1 rule 8, switch_list)", "b",
      paste("Representation: the deleted helper's body is inlined in the bound (eps * max(1, finite |net, lots|)), so the tolerance is the same number; kernel calls unchanged (they run the merged kernel after the switch).",
        "Cut 28 gate, LDG-3291 after LDG-3288: run the remapped LTB-0019 on the final merged kernel with debug off and on, retaining all opening, reversal, deep-book, fractional net/lot, realized-PnL and cost-basis assertions.",
        "Demonstrate rejection of its named product mutation on that kernel, recording mutation site, reach and the intended arithmetic detector.",
        "The current remap_demo result is positive preparatory evidence only; no negative demonstration has been run (WS48 close review C3)."),
      "The helper is deleted with the old kernel's dust helpers; the oracle's tolerance is a property of the test, not of the kernel, so it moves into the test unchanged.", "",
      "4 * ledgr:::ledgr_lot_dust_tolerance(fractional$net_by_inst[[1L]], live)", "{ scale <- abs(c(fractional$net_by_inst[[1L]], live)); 4 * .Machine$double.eps * max(c(1, scale[is.finite(scale)])) }",
      "the same bound",
      "the sign of the general kernel's consumption step flipped in ledgr_lot_general (fifo.R:351 today: realized_close[a] + ((price[a] - old_price) * -s) * take becomes ... * s * take); reach: the deep-book close is served by ledgr_lot_general (recorded); intended predicate: deep$realized_pnl == sum(1000 - buy_prices) fails",
      "PREPARATORY positive remap only (new/remaps/R214); CUT 28 GATE on the final merged kernel and its named arithmetic witness (LDG-3291 after LDG-3288)."),
  row("R215", "test-ws4a-carrier.R", "<constant> ws4a_kernel_names, used by [WS4a D17 F4.35]", "WS4a D17",
      "D17 scans the named kernel functions for any 'cash' name and requires all of them to exist; D15 scans every ledgr_lot_* function for by-reference writes.",
      "the merged kernel: ledgr_lot_apply becomes a dispatcher over ledgr_lot_simple and ledgr_lot_general (name map)", "b",
      paste0("Representation through the name map. ws4a_kernel_names is shared with D3 (R131, line 328) and D25 (R135, line 756); the reconciled R131 extends it with ledgr_lot_simple, ledgr_lot_general, ledgr_lot_first_failure and ledgr_lot_fill_checked. D17 takes that one extended vector (no second list); its expect_length then counts the extended set. D17's own edit: its injection target moves from the dispatcher fns$ledgr_lot_apply to fns$ledgr_lot_general, where the merged kernel's arithmetic is. Read: none of the four added bodies carries a 'cash' symbol (fifo.R:123-160 call lean_fill_deltas_finite, which is not added; fifo.R:299-594 has 'cash' only in a comment), so the scan stays clean. D15 needs no edit: its ^ledgr_lot_ prefix reaches the moved kernel functions. ", G, "the merged functions exist only after LDG-3288."),
      "Without the extended set D17 would scan only the dispatcher, and a cash computation in the general kernel would pass: the unchanged block would be vacuous (coordinator note: the constant is shared with R131/R135).",
      "",
      "bad <- ws4a_inject(fns$ledgr_lot_apply, \"cash <- cash - qty * price\")  (and the shared constant at line 124, extended by R131)",
      "bad <- ws4a_inject(fns$ledgr_lot_general, \"cash <- cash - qty * price\")  (the shared constant as R131 extends it)",
      "D17's cash scan over the merged kernel", "'cash <- cash - qty * price' injected into ledgr_lot_general is caught", "CUT 28 GATE"),
  row("R216", "test-ws4a-carrier.R", "[WS4a V-lot-input] lot input rows are typed, distinct and bounded per operation", "WS4a V-lot-input",
      "Direct ledgr_lot_input calls: two valid inputs; nine invalid ones refuse with ledgr_invalid_lot_fill; two edge inputs accepted.",
      "ledgr_lot_input: merged input boundary (name map), package checks only in debug (refusal census: debug_only)", "c",
      paste0("c: refusal census disposition debug_only for ledgr_lot_input (authority: deletion-readiness addendum 1 rule 8, 'ledgr_lot_input stays only as the debug branch'). The merged boundary's production checks are lean_invalid_input's economic rules. Cases storage_type, bound, opening_zero, opening_side, disposition_fee, disposition_negative_price stay production refusals; shortened_column, untyped_empty and duplicate_instrument are expected only when the namespace flag .ledgr_debug is TRUE. The valid and edge expectations are unchanged. ", G, "the merged boundary exists only after LDG-3288."),
      "Read against fifo.R:74-102: with debug off the lean boundary does not check lengths, types of empty columns or distinct positions. The suite runs in both modes (LDG-3291), so the unchanged block would fail with debug off.",
      "Confirms the reading of the name map and switch_list together: one function named ledgr_lot_input with the lean body and the package checks as its debug branch.",
      "for (name in names(invalid)) expect_error(eval(invalid[[name]]), class = \"ledgr_invalid_lot_fill\", info = name)",
      "the same loop over the six production cases; the three shape cases run in the loop only when get(\".ledgr_debug\", asNamespace(\"ledgr\")) is TRUE",
      "production economic refusals; debug shape refusals", "dropping min(pos) < 1L from the merged boundary fails 'bound' in both modes; dropping the debug call fails the shape cases with debug on", "CUT 28 GATE"),
  row("R217", "test-ws4a-carrier.R", "[WS4a D18] a kernel call refuses duplicate instruments", "WS4a D18",
      "ledgr_lot_fill and ledgr_lot_apply on a book with a repeated instrument refuse with ledgr_invalid_lot_fill.",
      "merged kernel: duplicate positions are checked only by the debug branch (fifo.R:207 sends them to the general kernel, which does not refuse)", "c",
      paste0("c: refusal census, ledgr_lot_input debug_only (addendum 1 rule 8); every kernel caller hands it distinct positions (ledgr_lot_blocks; P4's fill block). The block's refusal expectations run when .ledgr_debug is TRUE; with debug off it asserts nothing about duplicates. ", G, "as R216."),
      "Same reading as R216. The direct ledgr_lot_apply(book, input) half builds the input by hand and also loses its production refusal.",
      "Is a debug-only duplicate refusal acceptable for a kernel the replay also calls? Replay prepares blocks with ledgr_lot_blocks, which splits repeats, so no production input reaches it; the census row should say so.",
      "expect_true(refuses(ns$ledgr_lot_fill)); expect_error(ns$ledgr_lot_fill(<dup>), class = \"ledgr_invalid_lot_fill\")",
      "the same expectations inside if (get(\".ledgr_debug\", asNamespace(\"ledgr\")))", "debug refusal", "removing the debug call of the package checks fails the block with debug on", "CUT 28 GATE"),
  row("R218", "test-ws4a-carrier.R", "[WS4a V-applied-row] the close/open split is checked against the lots before and after", "WS4a V-applied-row",
      "A wrapping mock of ledgr_lot_applied captures the kernel's applied-row arguments (with the lot facts); four wrong splits refuse with ledgr_lot_state_invariant.",
      "merged kernel calls ledgr_lot_applied only in debug (fifo.R:579-585)", "c",
      paste0("c: the applied-row split check is an internal hand-off check the merged kernel runs only in debug (fifo.R:579; AGENTS.md lean-core rule; pulse plumbing R1). The block runs when .ledgr_debug is TRUE and is skipped with a stated reason otherwise; its oracle is unchanged. ", G, "as R216."),
      "With debug off the mock never runs and `seen` is NULL, so the unchanged block errors.",
      "The refusal census records ledgr_lot_applied as production_unchanged because its own body is kept; it has no disposition for its kernel call site becoming debug-only. The maintainer should approve that disposition (or keep the call in production).",
      "testthat::local_mocked_bindings(ledgr_lot_applied = function(...) { seen <<- list(...); applied(...) }, .package = \"ledgr\"); ...",
      "the same block, preceded by testthat::skip_if_not(get(\".ledgr_debug\", asNamespace(\"ledgr\")), \"the applied-row split check runs in debug only\")",
      "debug applied-row check", "a kernel whose debug call passes wrong lot facts fails the block with debug on", "CUT 28 GATE"),
  row("R219", "test-fingerprint-stability.R; test-strict-feature-acceleration.R; test-strict-ttr-cleanup.R", "core indicator fingerprints remain stable; [LTB-0144] strict helper provenance is availability-only; [LTB-0276] strict TTR cleanup is exact and provenance-bounded", "LTB-0144, LTB-0276",
      "Each pins the exact ledgr_feature_engine_version() digest (100eff97..., 100eff97..., 3dd1c2fc...).",
      "ledgr_feature_engine_version (change: holistic A H1)", "c",
      paste0("c: Cut 28 decision 7 and LDG-3289 (A H1): the promoted preparation helpers enter the fingerprint census, which changes feature_engine_version; the new digest is recorded. Only the digest literal changes; indicator pins and every other assertion are unchanged. ", G, "the new value exists only on the switched package."),
      "An identity change with an accepted authority, like the identity-rule literals of R174.", "LTB-0276 pins a different digest from the other two; LDG-3291 should record why before updating it.",
      "\"100eff97cee267e26dcf91215512572115e67af7b4fc5ebec0b6dfd7f29e5e67\" (two sites); \"3dd1c2fc6d9ff09736277ae5320fa3df295bf0dd2da3cc20481cbae069197c2e\"",
      "the switched package's recorded digest(s)", "exact digest", "any fingerprinted helper edit fails the pin", "CUT 28 GATE"),
  row("R220", "test-feature-engine-census.R", "feature engine version moves with value, evidence, refusal and representation code", "",
      "Replacing each listed fingerprinted helper (feature_engine_version_with) changes the engine version.",
      "ledgr_feature_engine_version census (A H1)", "c",
      paste0("c: A H1 and LDG-3289 ('the dependency-replacement proof covers the promoted path, including a helper change that alters admitted cells or query boundaries'). The helper list gains the promoted preparation helpers under their name-map names: ledgr_hydrate, ledgr_prepare_bars, ledgr_bar_axis, ledgr_chunk_width and the replaced ledgr_history_substrate_bar_matrices. ", G, "the helpers exist in R/ only after the switch."),
      "The block is the existing dependency-replacement proof; without the new names it does not witness A H1.", "",
      "for (helper in c(<current list>))", "for (helper in c(<current list>, \"ledgr_hydrate\", \"ledgr_prepare_bars\", \"ledgr_bar_axis\", \"ledgr_chunk_width\", \"ledgr_history_substrate_bar_matrices\"))",
      "version moves on each replaced helper", "leaving ledgr_hydrate out of the census fails the block", "CUT 28 GATE"),
  row("R221", "test-schema.R", "validator fails if runs.status does not accept DONE", "",
      "A hand-built current runs table whose status enum lacks DONE is refused by the schema validator.",
      "runs table columns of the store successor (execution_mode leaves: LR-12, LDG-3289)", "b",
      paste0("Representation: the fixture is 'the current runs table except the status enum', so its column list follows the successor schema (drop execution_mode TEXT). ", G, "the successor schema exists only after LDG-3289."),
      "LDG-3280 excluded the block as independent of extra columns and asked for a rerun at Cut 28. Reading the intent, the fixture should stay a current table, so the column follows; otherwise the block may pass on an extra-column refusal instead of the status refusal.",
      "", "       execution_mode TEXT,", "(line removed)", "the status-enum refusal", "a validator that ignores the status enum passes the old fixture only if extra columns are refused first; the remapped fixture catches it", "CUT 28 GATE"),
  row("R222", "test-pulse-context-accessors.R", "[LTB-0061] ctx$buyable is eligibility and not a price plane; projection contexts manifest inspection only on demand; pulse context exposes active aliases as flat columns", "LTB-0061",
      "Hand-built contexts gain availability planes, a projection or an alias map through ledgr_update_pulse_context_helpers(), then flat reads are asserted.",
      "ledgr_update_pulse_context_helpers (deleted: addendum 1 rule 4)", "b",
      paste0("Representation: the context is built by the rebuilt builder (addendum 1 rule 4: ledgr_pulse_context() is rebuilt on the fold's context builder) with the same availability view, projection and pulse index, or alias map; oracles unchanged. ", G, "the builder's top-level inputs exist only in Cut 28's code."),
      "The deleted helper was the only way to add these inputs to a hand-built context.",
      "Maintainer: Cut 28 must expose the rebuilt builder with these optional inputs (availability view, projection with pulse index and feature ids, active alias map, filtered context ids), or these blocks capture fold contexts from runs (fixture change, c rows). This supplement assumes the first.",
      "ctx <- ledgr:::ledgr_update_pulse_context_helpers(ctx, bars = bars, positions = ctx$.positions, universe = ids, availability = availability)",
      "the rebuilt builder called with the same inputs", "unchanged oracles", "unchanged", "CUT 28 GATE"),
  row("R223", "test-flat-lazy-context.R", "changing and holdings-only axes retain exact flat names", "",
      "A holdings-only context gains an availability view through ledgr_update_pulse_context_helpers(); flat names and values asserted.",
      "ledgr_update_pulse_context_helpers (deleted)", "b", paste0("As R222. ", G, "as R222."), "As R222.", "As R222.",
      "ctx <- ledgr:::ledgr_update_pulse_context_helpers(ctx, availability = availability)", "the rebuilt builder with availability = availability", "unchanged", "unchanged", "CUT 28 GATE"),
  row("R224", "test-feature-map-read-surface.R", "[LTB-0183] singular reads share active-alias resolution", "LTB-0183",
      "Alias reads on contexts; the empty-universe half builds a context through ledgr_attach_feature_helpers, ledgr_refresh_pulse_context_lookup and ledgr_filter_pulse_context_features and expects an empty named numeric.",
      "ledgr_filter_pulse_context_features (deleted: addendum 1 rule 4)", "b",
      paste0("Representation: the empty filtered context is built by the rebuilt builder with an empty context id set (the fold's filtered-context input, lean_context's marks$cids); the expectation is unchanged. ", G, "as R222."),
      "The filter has no product caller after the switch; the fold builds the filtered context directly.", "As R222.",
      "empty_ctx <- ledgr:::ledgr_filter_pulse_context_features(empty_ctx, character(), c(\"AAA\", \"BBB\"))", "the rebuilt builder with context ids character() over c(\"AAA\", \"BBB\")", "unchanged", "unchanged", "CUT 28 GATE"),
  row("R225", "test-strategy-context-entrances.R", "<helpers> strategy_context_entrance_fixture, strategy_context_empty_axis_fixture; [LTB-0122] the signal wrapper maps eligible instruments and holds the rest", "",
      "The two fixtures (used by 13 blocks, LTB-0085 to LTB-0124) and LTB-0122 add availability views to hand-built contexts through ledgr_update_pulse_context_helpers().",
      "ledgr_update_pulse_context_helpers (deleted)", "b", paste0("As R222, applied to the two helpers and LTB-0122's empty-axis context; the 13 blocks need no own change. ", G, "as R222."),
      "As R222.", "As R222.", "ctx <- ledgr:::ledgr_update_pulse_context_helpers(ctx, bars = bars, features = features, positions = ctx$.positions, universe = ids, availability = availability_view)",
      "the rebuilt builder with the same inputs", "unchanged", "unchanged", "CUT 28 GATE"),
  row("R226", "test-config.R (new block)", "[new] retired control keys are refused", "",
      "execution_mode and event mode (config and control), db_live, checkpoint_every and telemetry_stride passed to ledgr_experiment(), ledgr_config() and the run control are refused with a classed condition, not dropped; a stored config carrying a mode field refuses with the current-identity condition.",
      "LDG-3289 acceptance ('The retired control keys are refused, not silently dropped'); refusal census rows of ledgr_config, ledgr_experiment, ledgr_run_prepare_engine, ledgr_run_prepare_telemetry_stride (witness: 'the new retired-key refusal's witness')", "c",
      paste0("c: LR-12, LR-20, LR-27 (approved) with Cut 28 decision 7. The refusal census names this witness for 9 retired sites. A new block, one case per key and entry, each expecting the class LDG-3289 settles. ", G, "the refusal exists only after LDG-3289."),
      "The retired validators' old refusals have no tests of their own (grep found none); the census routes their witness here.",
      "Which class: an R unused-argument error is not a classed refusal; LDG-3289 should name the class (for example ledgr_invalid_args) and whether ledgr_experiment() keeps a ... that could swallow the key.",
      "(none: new block)", "one expect_error(..., class = <LDG-3289's class>) per key and entry", "classed refusal per retired key",
      "a product mutation that drops the key silently fails the block", "CUT 28 GATE"),
  row("R227", "(new block; file chosen by LDG-3289)", "[new] the stored fills reader splits leg fees with the fold's rule", "",
      "A run's fold leg fees equal its stored fills reader's leg fees exactly.",
      "ledgr_accounting_fills_from_replay calls ledgr_fill_leg_fees() (amendment fee split; LDG-3289)", "c",
      paste0("c: amendment fee split (Cut 28 decision 7, LDG-3289 acceptance: 'with a witness comparing a run's fold leg fees with its stored fills reader exactly'). ", G, "the reader calls the split rule only after LDG-3289."),
      "A new witness the cut requires; stored-reader leg fees may change in the last bit (identity impact).", "",
      "(none: new block)", "a multi-fill run with partial closes; identical(fold leg fees, reader leg fees)", "exact leg-fee equality",
      "a reader that splits with its own formula fails on a fee that does not divide exactly", "CUT 28 GATE"),
  row("R228", "(new blocks; file chosen by LDG-3288)", "[new] an unresolved ledgr_param() in a risk plan refuses at setup", "",
      "ledgr_run() and ledgr_sweep() each refuse an unresolved risk parameter at setup with ledgr_invalid_risk_plan naming the parameter; a third case with another invalid input fixes the precedence.",
      "deletion-readiness Q3; Cut 28 decision 5; LDG-3288 acceptance", "c",
      paste0("c: deletion-readiness seed v2 Q3 and Cut 28 decision 5 (an accepted difference from the pin). ", G, "the setup refusal exists only after LDG-3288."),
      "New witnesses the cut requires (macro switch obligation 5).", "",
      "(none: new blocks)", "three expect_error(..., class = \"ledgr_invalid_risk_plan\") cases", "setup refusal and its precedence",
      "a risk plan compiled with the reference left unresolved reaches the fold and fails the block", "CUT 28 GATE")
)
inv_cols <- c("row_id", "file", "test", "claim", "asserts", "depends_on", "in_seed", "probe_status", "handling",
              "target_or_authority", "justification", "question")
utils::write.csv(rows, file.path(new, "new_rows.csv"), row.names = FALSE)

# ---- the census dispositions -----------------------------------------------
ids_of <- function(f, t) { k <- vapply(seq_len(nrow(rows)), function(i) any(grepl(f, rows$file[i], fixed = TRUE)) && (t == "" || grepl(t, rows$test[i], fixed = TRUE)), logical(1)); paste(rows$row_id[k], collapse = " ") }
D <- list()
dec <- function(file, test, decision, row_id, reason) D[[length(D) + 1L]] <<- data.frame(file = file, test = test, decision = decision, row_id = row_id, reason = reason, stringsAsFactors = FALSE)
rebuild <- "no_change: calls ledgr_pulse_context() with its signature and asserts the context contract (flat reads, accessors, refusals). Addendum 1 rule 4 rebuilds the constructor on the fold's builder with the same signature and validate call so these tests test the fold's context; the block is the rebuild's unchanged witness (a failure on the switched package is a product defect, not a test change)."
classname <- "no_change: the hit is the class string \"ledgr_pulse_context\" (expect_s3_class or a hand-built object), not a call of the rebuilt or deleted functions; the merged $ method forwards every case its fast path does not accept (addendum 1 rule 1)."
kernel <- "no_change: direct calls of the merged lot operations with valid input or production refusals. The merged functions keep the package names and formals (fifo.R:105-117 vs R/lot-accounting.R:707-733), return the same book and applied fields, are bit-identical on valid input (FIFO parity, O3), and keep the production refusals verbatim (refusal census). The block is the merged kernel's unchanged witness."
dec("helper-availability-v0-2-0-1-witnesses.R", "availability_v201_run_case", "no_change", "", "Traces ledgr_fold_diagnostic_writer (kept, plan unchanged) to set chunk_rows at entry. B H5 changes the caller's chunk argument and drops the probe writer; the tracer still overrides chunk_rows on every construction, and nothing counts constructions. The LDG-3280 exclusion holds.")
dec("helper-rng-isolation.R", "ledgr_rng_tracer_sites", "no_change", "", "The site name ledgr_fold_envelope is kept: the lean envelope replaces the binding under that name (name map: lean_fold_envelope -> replace -> ledgr_fold_envelope). The LDG-3280 exclusion's condition (name kept) holds.")
dec("helper-rng-isolation.R", "ledgr_rng_with_tracer", "no_change", "", "Uses ledgr_rng_tracer_sites (above); intersects with namespace names, so the kept seat is traced.")
for (t in c("AT8: restart replaces attempt output and matches a clean run")) dec("test-acceptance-v0.1.0.R", t, "new_row", "R203", "Private runner call without a substrate (A H4, B H7).")
dec("test-accounting-core-consolidation.R", "[LTB-0019] flat lot carrier preserves independent FIFO arithmetic", "new_row", "R214", "Calls the deleted ledgr_lot_dust_tolerance.")
dec("test-accounting-core-consolidation.R", "[LTB-0022] depth scaling detector rejects a write-path rescan", "no_change", "", "Times ledgr_lot_fill (merged kernel, same name and formals) against a rescan mutant built in the test. The merged kernel must keep a flat depth slope; the block is its unchanged witness.")
dec("test-availability-diagnostic-production.R", "diagnostic_production_block", "no_change", "", "Covered by R004 (its depends_on names this helper). R004 needs reconciliation: its target cites ledgr_fold_diagnostic_rows() as kept, but the final plan deletes it (switch_list: old fold only).")
for (t in c("[LTB-0073] strict feature matrices survive every execution route", "[LTB-0074] public TTR SMA shares the strict-window contract")) dec("test-availability-features.R", t, "new_row", "R206", "ledgr_run_fold()/ledgr_run_config() on a config with no substrate (A H4). LTB-0074 also reaches R205 through ws43_bars_feature_values.")
dec("test-availability-fold-witnesses.R", "ported failures roll back and nonterminal attempts restart fresh", "no_change", "", "Reaches the diagnostic writer only through availability_v201_run_case (no_change above).")
dec("test-availability-production-retirement.R", "production provider consumers bypass public inspection helpers", "no_change", "", "As above; the mocked public membership resolvers are not called by the lean fold.")
dec("test-availability-schema.R", "current schema retains normalized availability tables", "no_change", "", "Reads ledgr_experiment_store_schema_version symbolically; the successor value moves with it.")
for (t in cen$test[cen$file == "test-config.R" & cen$status == "not rowed"]) dec("test-config.R", t, "no_change", "", "identity_rule_version = 3L is overwritten by ledgr_test_current_config() (row R181); no mode, checkpoint or stride key in these configs; hash comparisons are relative.")
dec("test-corporate-action-cash.R", "[LTB-0036] public run posts one gross dividend and reports it", "new_row", "R207", "Private runner calls without a substrate; the LDG-3280 exclusion ('ledgr_run_fold kept') no longer holds under A H4.")
dec("test-corporate-action-recovery.R", "[LTB-0054] durable resume after disposition is exactly once", "new_row", "R207", "As above.")
dec("test-durable-run-preparation-memory.R", "[LTB-0155] durable preparation releases each dead copy at its boundary", "no_change", "", "Public run; deparses ledgr_run_fold_impl for gc( and bars_by_id, which A H4 only makes truer; the fold-boundary frame keeps history_substrate.")
dec("test-equity-corporate-action-facts.R", "[LTB-0028] corporate-action rows persist, seal, and move identity", "no_change", "", "Symbolic schema version constant.")
dec("test-execution-spec.R", "execution specs validate before fold entry", "no_change", "", "A H8 keeps exactly these refusals ('Keep the standalone constructor and direct fold-entry refusals required by test-execution-spec.R:444-474'). Its fixtures come through R182 and R205.")
dec("test-execution-spec.R", "execution specs are serializable worker payloads", "no_change", "", "Round trip and validation of the spec; fixtures through R182 (needs reconciliation for A H6, see README).")
for (t in c("pulse_seed strategies reproduce across continuous and resumed runs", "seeded ambient RNG strategies restart from pulse one")) dec("test-experiment-run.R", t, "new_row", "R208", "Private runner calls without a substrate.")
dec("test-feature-adapters.R", "[Cut 24 adapters] the engine version binds the adapters", "no_change", "", "Matches ledgr_feature_adapters() in the version function's body; A H1 adds entries, it removes none.")
dec("test-feature-engine-census.R", "feature engine version moves with value, evidence, refusal and representation code", "new_row", "R220", "The dependency-replacement proof must include the promoted preparation helpers (A H1).")
dec("test-feature-engine-census.R", "a reader-only change leaves the engine version and an explicit precompute valid", "no_change", "", "Relative versions; the listed reader-only helpers stay outside the census.")
dec("test-feature-engine-census.R", "a fingerprint-helper change that recertifies a catalogue claim moves the engine version", "no_change", "", "Relative versions; its substrate comes through ws43_history_substrate (R205).")
dec("test-feature-engine-census.R", "feature_engine_version_with", "no_change", "", "Rebinds a helper in a child environment of the namespace; works for any helper name.")
dec("test-feature-inspection.R", "[LTB-0549] pulse inspection manifests prepared primitives directly", "no_change", "", "Counts feature_vector calls through a context's .pulse_lookup read by ledgr_pulse_features (kept); the class string is the hit. The LDG-3280 exclusion holds.")
dec("test-feature-map-read-surface.R", "[LTB-0183] singular reads share active-alias resolution", "new_row", "R224", "Calls the deleted ledgr_filter_pulse_context_features.")
dec("test-fifo-opening-positions.R", "[LTB-0023] resume after partial opening-position liquidation does not double-count cost basis", "new_row", "R209", "Private runner call without a substrate.")
dec("test-fingerprint-stability.R", "core indicator fingerprints remain stable", "new_row", "R219", "Pins the exact feature_engine_version digest.")
dec("test-fingerprint-stability.R", "[LTB-0105] scalar helpers enter feature-engine identity", "no_change", "", "Relative version comparisons.")
for (t in c("flat context columns are named, lazy, strict and frozen", "held positions without a permissible mark keep unknown holding value")) dec("test-flat-lazy-context.R", t, "no_change", "", rebuild)
dec("test-flat-lazy-context.R", "changing and holdings-only axes retain exact flat names", "new_row", "R223", "Calls the deleted ledgr_update_pulse_context_helpers.")
dec("test-history-integrated-proof.R", "[LTB-0412] the test-only sweep feature matrix stays deleted and sweeps use the production substrate", "no_change", "", "sweep.R keeps calling ledgr_history_substrate_for_experiment( (same name after the merge) and ledgr_history_precompute_payload( (A H2 is routed to the cleanup cut, not Cut 28).")
dec("test-history-integration.R", "[LTB-0300] run, sweep, window, precompute and inspection read one causal history", "no_change", "", classname)
dec("test-history-substrate.R", "[LTB-0291] causal history substrate preserves two-clock facts", "no_change", "", "Calls ledgr_history_substrate_for_experiment(exp), which keeps its name, signature and refusals (lean body merged, B H7); its in-memory fixture goes through R205.")
dec("test-history-substrate.R", "[LTB-0294] staged history identity is exact and tasks are lean", "no_change", "", "Sets placeholder feature_engine_version values; compares relatively. Fixture through R205 (ws41_history_fixture).")
dec("test-history-substrate.R", "[LTB-0295] availability sweeps stage history without semantic drift", "no_change", "", "Calls ledgr_history_substrate_for_experiment (same name and signature after the merge).")
dec("test-history-substrate.R", "[LTB-0296] availability walk-forward accepts staged workers", "no_change", "", "Mocks ledgr_history_substrate_for_experiment by name; walk-forward still calls it under that name.")
dec("test-history-substrate.R", "[LTB-0332] removed history representations stay removed", "new_row", "R213", "Calls the deleted ledgr_history_substrate_bar_packet (A H5).")
for (t in c("[LTB-0319] frame feature evidence separates every v12 feature state", "[LTB-0320] a terminal interval ends feature carry and bounded windows", "[LTB-0322] used_before_window reports every returned value that used earlier history", "[LTB-0567] post-warmup NA is accepted on the fn and series_fn paths on both clocks")) dec("test-indicator-evidence.R", t, "no_change", "", "The fingerprint hit is feature_engine_version = \"test\" passed to an evidence builder (a placeholder value); substrate fixtures come through R205.")
dec("test-indicator-evidence.R", "ws43_frame_evidence", "no_change", "", "As above.")
dec("test-indicator-tools.R", "ledgr_pulse_snapshot computes features in-memory", "no_change", "", classname)
for (t in c("lot accounting fails closed on invalid fill input", "lot accounting pops fractional dust lots")) dec("test-lot-accounting.R", t, "no_change", "", paste(kernel, "The four refusals (NA side, zero qty, zero price, negative fee) are economic rules the merged boundary refuses in production (fifo.R:83-90). Rechecks LDG-3280's conditional exclusion: the kernel is replaced, and the block still applies."))
for (t in cen$test[cen$file == "test-metric-oracles.R" & cen$status == "not rowed"]) dec("test-metric-oracles.R", t, "no_change", "", "Reaches the retired controls only through ledgr_test_run (row R176) inside ledgr_run_metric_fixture.")
dec("test-one-execution-path.R", "[LTB-0528] identity rule four artifacts refuse at each current boundary", "no_change", "", "Rule-4 artifacts stay older than rule 6; the old binding is mocked to 4L, independent of the current value. The exclusion holds.")
for (t in c("restart rebuilds position facts from pulse one", "durable restart preserves carried opening anchors")) dec("test-position-facts-context.R", t, "new_row", "R210", "Private runner calls without a substrate; the LDG-3280 exclusion no longer holds under A H4.")
dec("test-precompute-features.R", "ledgr_precompute_features computes concrete feature payloads once", "no_change", "", "Compares the projection's version with the current function value, relative.")
dec("test-precompute-features.R", "precomputed feature validation binds snapshot, universe, range, labels, and feature union", "no_change", "", "Sets a stale version and expects the mismatch refusal; relative.")
dec("test-proof-baseline-trims.R", "[LTB-0392] feature inputs take the narrow carry calculation and keep carry disclosure", "no_change", "", "Placeholder version argument; substrate through R205.")
dec("test-proof-baseline-trims.R", "[LTB-0393] a fresh sweep and a pulse inspection release the feature payload", "no_change", "", classname)
for (t in c("pulse context exposes flat named columns and refuses retired frames", "pulse context accessors fail loudly on ambiguity", "pulse context feature accessor fails loudly on unknown feature IDs", "pulse context feature accessor fails when no features are registered", "retired feature readers fail loudly")) dec("test-pulse-context-accessors.R", t, "no_change", "", rebuild)
for (t in c("[LTB-0061] ctx$buyable is eligibility and not a price plane", "projection contexts manifest inspection only on demand", "pulse context exposes active aliases as flat columns")) dec("test-pulse-context-accessors.R", t, "new_row", "R222", "Calls the deleted ledgr_update_pulse_context_helpers.")
dec("test-pulse-context-accessors.R", "interactive pulse snapshots expose strategy authoring helpers", "no_change", "", classname)
dec("test-rng-isolation.R", "rng-relevant sites run only under a wrapped export or a returned helper", "no_change", "", "Traces the seat ledgr_fold_envelope (kept name) and ledgr_rng_seed_pinned (called by the lean envelope, loop.R:224). Retired controls reach it only through ledgr_test_run (R176).")
dec("test-runner.R", "runner resume appends ledger events without duplicate event_seq and rebuilds tail", "new_row", "R212", "Private runner call without a substrate; the LDG-3280 exclusion no longer holds under A H4.")
dec("test-schema.R", "[LTB-0040] schema gate refuses damaged marker states", "no_change", "", "Writes the current constant minus one; the successor keeps the rule.")
dec("test-schema.R", "validator fails if runs.status does not accept DONE", "new_row", "R221", "Rechecked LDG-3280's exclusion: the fixture should stay a current runs table.")
dec("test-schema.R", "create refuses an unmarked table before interpreting its constraints", "no_change", "", "Models an unmarked schema-108 store, which rightly keeps the column; missing_marker precedes any column check. The exclusion holds.")
dec("test-signal-strategy.R", "ledgr_signal_strategy fails loud on ambiguous or unknown signals", "no_change", "", rebuild)
dec("test-store-gate-contracts.R", "[LTB-0259] store-format bindings and JSON are exact", "no_change", "", "Pins binding names, types and count (31), not values. Holds unless LDG-3289 adds or removes a binding; then this block needs a c row (flagged in README).")
dec("test-strategy-authoring-ws16.R", "[LTB-0531] construction requires investor inputs and schedule queries are pure", "no_change", "", classname)
for (t in c("[LTB-0085] context entrances bind alignment and eligibility over the axis", "[LTB-0086] context payload failures are classed before projection", "[LTB-0087] raw and convenience signals share raw values and eligibility", "[LTB-0095] feature signals carry the admissibility plane", "[LTB-0088] explicit zero weights never require sizing prices", "[LTB-0097] rebalance reserves explicitly kept positions", "[LTB-0098] missing selection decisions require an explicit policy", "[LTB-0117] fixed-quantity targets follow the selection", "[LTB-0120] signals cover the decision axis and carry eligibility", "[LTB-0121] selections, rankings and target helpers apply eligibility", "[LTB-0123] the context warmup form checks eligible instruments only", "[LTB-0124] a malformed eligibility plane fails closed in every helper")) dec("test-strategy-context-entrances.R", t, "no_change", "R225", "Covered by R225 (its fixture helpers); no own change. LTB-0098 also calls ledgr_pulse_context() directly (rebuild witness); LTB-0086's hit is a hand-built classed object.")
for (t in c("[LTB-0122] the signal wrapper maps eligible instruments and holds the rest", "strategy_context_entrance_fixture", "strategy_context_empty_axis_fixture")) dec("test-strategy-context-entrances.R", t, "new_row", "R225", "Calls the deleted ledgr_update_pulse_context_helpers; ledgr_strategy_state_view(list()) is the merge owner with the same signature (addendum 1 rule 2).")
dec("test-strategy-context-projection.R", "strategy_context_projection_run", "no_change", "R107", "Mocks the deleted ledgr_fold_stage_decide; its only user is LTB-0089, row R107 (a), whose seam replaces this capture (seed 7.2).")
dec("test-strategy-context-surface.R", "[LTB-0084] retired context names stay absent and rule hashes stay stable", "no_change", "", paste(rebuild, "The LDG-3280 exclusion (reads man/ only) was incomplete: the block also builds a context; still no change."))
dec("test-strategy-context-surface.R", "strategy_context_run_capture_updates", "no_change", "R108 R109", "Mocks the deleted ledgr_fold_stage_decide; its users are rows R108 and R109 (a), whose seams replace the capture.")
for (t in c("PulseContext validates basic fields and per-pulse bars", "PulseContext rejects invalid universe, bars, and position shapes", "hold-zero reference strategy is deterministic and returns valid targets")) dec("test-strategy-contracts.R", t, "no_change", "", paste(rebuild, "The bar-frame refusals (timestamps, not in universe) live in ledgr_refresh_pulse_context_lookup (kept, refusal census production_unchanged); the rebuilt constructor must keep reaching them."))
for (t in cen$test[cen$file == "test-strategy-reference.R" & cen$status == "not rowed"]) dec("test-strategy-reference.R", t, "no_change", "", rebuild)
dec("test-strategy-schedule.R", "[LTB-0508] orchestration formats preserve schedule identity", "no_change", "", "Symbolic identity-rule constant; retired controls through ws42_with_schedule (R178).")
dec("test-strict-feature-acceleration.R", "[LTB-0144] strict helper provenance is availability-only", "new_row", "R219", "Pins the exact engine digest; its helper-name matches stay true.")
dec("test-strict-ttr-cleanup.R", "[LTB-0276] strict TTR cleanup is exact and provenance-bounded", "new_row", "R219", "Pins an engine digest. Its deparse of ledgr_run_fold_impl expects ledgr_history_compute_feature_series, which A H4 does not remove (run features are computed after the substrate); checked at the gate.")
dec("test-sweep-persistence-roundtrip.R", "reopened sweeps round-trip scalar rows, identity, and retained series", "no_change", "", "Field-name list only.")
dec("test-sweep-persistence-schema.R", "saved sweep schema is created and validated", "no_change", "", "Symbolic schema constant.")
dec("test-sweep.R", "sweep candidate key supports later durable materialization", "no_change", "", "nzchar() of the version only.")
dec("test-walk-forward-schema.R", "walk-forward tables are created and validated with the experiment store schema", "no_change", "", "Symbolic schema constant.")
dec("test-ws4a-carrier.R", "[WS4a V-book] the typed book group refuses the construction controls", "no_change", "", paste(kernel, "Book controls call ledgr_lot_book_problem/validate (unchanged)."))
dec("test-ws4a-carrier.R", "[WS4a V-lot-input] lot input rows are typed, distinct and bounded per operation", "new_row", "R216", "Three of its nine refusals become debug-only.")
dec("test-ws4a-carrier.R", "[WS4a V-applied-row] applied rows carry actual lot facts and refuse the controls", "no_change", "", paste(kernel, "Its refusals are direct calls of ledgr_lot_applied (unchanged); the lean applied list has the same eight fields in the same order (fifo.R:569-571)."))
dec("test-ws4a-carrier.R", "[WS4a import] E import maps openings onto the run axis and refuses corrupt books", "no_change", "", paste(kernel, "Import and book_from_opening keep their own refusals; opening import calls the merged kernel (LDG-3288)."))
dec("test-ws4a-carrier.R", "[WS4a D15] the lot kernel never writes a book column by reference", "no_change", "R215", "Its static scan takes every ^ledgr_lot_ function, so the moved ledgr_lot_simple/ledgr_lot_general are scanned (fifo.R uses no setv); runtime half calls ledgr_lot_fill. See R215 for D17.")
dec("test-ws4a-carrier.R", "[WS4a D17 F4.35] the lot kernel computes no cash and openings move no cash", "new_row", "R215", "Its scanned set (ws4a_kernel_names) misses the merged kernel's bodies.")
dec("test-ws4a-carrier.R", "[WS4a D18] a kernel call refuses duplicate instruments", "new_row", "R217", "Duplicate positions refuse only in debug after the merge.")
dec("test-ws4a-carrier.R", "[WS4a D19] no named-list FIFO implementation is defined", "no_change", "", "Retired names stay absent and ledgr_lot_apply stays defined (merge target); lean fifo.R defines none of the listed names.")
for (t in c("[WS4a replay blocks] block replay equals one operation per event", "[WS4a U-3164] book totals are typed scalars; empty operations keep the book and type their rows")) dec("test-ws4a-carrier.R", t, "no_change", "", kernel)
dec("test-ws4a-carrier.R", "[WS4a V-applied-row] the close/open split is checked against the lots before and after", "new_row", "R218", "Its mock of ledgr_lot_applied runs only in debug after the merge.")
dec("test-ws4a-carrier.R", "ws4a_book", "no_change", "", kernel)
dec("test-ws4a-carrier.R", "ws4a_w1", "no_change", "R168", "Mocks deleted old-fold stages; its only user is [WS4a W1], row R168.")
for (t in c("ws4a_d10_hits", "ws4a_d10_storage_hits")) dec("test-ws4a-carrier.R", t, "no_change", "R171", "Names deleted old-fold functions; its only user is [WS4a D10], row R171.")
dd <- do.call(rbind, D)

# Covered-by-helper units: one reason per helper group.
cov <- cen[cen$status == "covered by a helper row", ]
helper_rows <- c(ledgr_test_run = "R176", ledgr_test_modernize_config = "R174", ledgr_test_execution_spec = "R182",
                 ledgr_risk_fold_test_execution = "R186", ledgr_test_next_open_fill = "R175", ledgr_test_dense_plan = "R185",
                 fifo_opening_run = "R184", fifo_opening_config = "R183", ws42_with_schedule = "R178", runner_snapshot_config = "R187",
                 v011_make_runner_cfg = "R179", terminal_policy_hash = "R188", ledgr_test_snapshot_backed_config = "R177")
cov_rows <- lapply(seq_len(nrow(cov)), function(i) {
  hs <- strsplit(cov$via_helpers[i], " ")[[1L]]
  r <- unique(helper_rows[intersect(names(helper_rows), hs)])
  reason <- paste0("no_change: the unit reaches the change only through ", paste(intersect(names(helper_rows), hs), collapse = ", "),
                   " (", paste(r, collapse = ", "), "), whose row changes the helper and leaves the block's text unchanged.")
  if (any(r %in% c("R182", "R186"))) reason <- paste(reason, "The helper rows R182/R186 also need reconciling for A H6 (strategy_is_functional and start_idx leave the spec) and R205 (their substrate); still no own change.")
  if (any(r %in% c("R175", "R185"))) reason <- paste(reason, "R175/R185 already name the cost merge as their gate.")
  data.frame(file = cov$file[i], test = cov$test[i], decision = "no_change", row_id = "", reason = reason, stringsAsFactors = FALSE)
})
cdd <- do.call(rbind, cov_rows)

# Gap-census units (subjects the census3286.R patterns miss), not decided above.
gap_new <- list(
  "test-acceptance-v0.1.0.R" = "R203", "test-acceptance-v0.1.1.R" = "R204", "test-runner-snapshots.R" = "R211", "test-runner.R" = "R212")
gd <- lapply(seq_len(nrow(gap)), function(i) {
  f <- gap$file[i]; t <- gap$test[i]; fam <- gap$families[i]
  if (paste(f, t) %in% paste(dd$file, dd$test)) return(NULL)
  if (grepl("runner_null", fam) && f %in% names(gap_new)) return(data.frame(file = f, test = t, decision = "new_row", row_id = gap_new[[f]], reason = "Private runner call without a substrate (A H4, B H7); not in census3286's patterns.", stringsAsFactors = FALSE))
  if (grepl("runner_null", fam) && nzchar(gap$row_id[i])) return(data.frame(file = f, test = t, decision = "reconcile", row_id = gap$row_id[i], reason = "Rowed, but the row predates A H4: its runner calls also need R202's substrate (reconcile the existing row).", stringsAsFactors = FALSE))
  if (grepl("substrate_frame", fam) && gap$kind[i] == "helper" && grepl("substrate_frame", gap$direct[i])) return(data.frame(file = f, test = t, decision = "new_row", row_id = "R205", reason = "Builds a substrate from a bar frame; the replaced bar_matrices takes hydrated bars only.", stringsAsFactors = FALSE))
  if (grepl("substrate_frame", fam) && grepl("substrate_frame", gap$direct[i])) return(data.frame(file = f, test = t, decision = "new_row", row_id = "R205", reason = "Calls the substrate constructor with a bar frame (R205 call site).", stringsAsFactors = FALSE))
  if (grepl("substrate_frame", fam)) return(data.frame(file = f, test = t, decision = "no_change", row_id = "R205", reason = "Reaches the frame-built substrate only through a helper R205 remaps; no own change.", stringsAsFactors = FALSE))
  if (grepl("lot_applied", fam)) return(data.frame(file = f, test = t, decision = if (nzchar(gap$row_id[i])) "reconcile" else "no_change", row_id = gap$row_id[i], reason = "R164's overflow block mocks or calls ledgr_lot_applied; check its row against the merged kernel's debug-only call (R218).", stringsAsFactors = FALSE))
  if (grepl("spec_fields", fam)) {
    if (f %in% c("test-execution-spec.R", "test-risk-fold.R") && gap$kind[i] == "helper") return(data.frame(file = f, test = t, decision = "reconcile", row_id = gap$row_id[i], reason = "Spec helper passes strategy_is_functional and start_idx, which A H6 removes from the spec: its row (R182/R186) must drop them too.", stringsAsFactors = FALSE))
    return(data.frame(file = f, test = t, decision = "no_change", row_id = gap$row_id[i], reason = "The spec-field name is the corporate-action plan's own start_idx (kept, A H6), the persisted schedule counts (kept), a compiled schedule's counts, or a retired source needle; the fold spec's copy is not read.", stringsAsFactors = FALSE))
  }
  NULL
})
gd <- do.call(rbind, Filter(Negate(is.null), gd))
st <- function(df, src) { df$status <- src[match(paste(df$file, df$test), paste(cen$file, cen$test))]; df$status[is.na(df$status)] <- "gap census"; df$kind <- cen$kind[match(paste(df$file, df$test), paste(cen$file, cen$test))]; df$kind[is.na(df$kind)] <- gap$kind[match(paste(df$file, df$test), paste(gap$file, gap$test))][is.na(df$kind)]; df }
out <- rbind(st(dd, cen$status), st(cdd, cen$status), st(gd, cen$status))
out <- out[!duplicated(paste(out$file, out$test)), c("file", "test", "kind", "status", "decision", "row_id", "reason")]
utils::write.csv(out, file.path(new, "census_dispositions.csv"), row.names = FALSE)
missing <- cen[cen$status != "rowed" & !paste(cen$file, cen$test) %in% paste(out$file, out$test), c("file", "test", "status")]
cat("dispositions:", nrow(out), "; census units not decided:", nrow(missing), "\n"); if (nrow(missing)) print(missing)
print(table(out$status, out$decision))
print(table(rows$handling))
