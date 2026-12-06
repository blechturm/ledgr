# LDG-3306 "Topics: availability" — cross-review round 1

Reviewer: Claude (fresh context), Type 1. Bundle by Codex. Worktree
`C:/Users/maxth/ledgr-wt/cut30-ldg3306`, range 501a9cac..205c2491 (mined list
b1ccebbd, tests 205c2491). Frozen product at `cut30-shared/lib`. Nothing in the
worktree was edited.

## Verdict: PASS_WITH_PATCHES

The bundle is in good shape: plain tests, small inputs, hand arithmetic,
`tolerance = 0` everywhere, no machinery, no copied archived bodies, no source
reading, no mocks, and helpers that only build data. But six planted product
faults pass all nine files. Each one comes from a contract clause, or a claim
in the mined list, that the evidence calls "kept" but no test checks. Patches 1
to 4 fix all six. I ran them against the frozen product: they pass with debug 0
and 1, and each probe now fails a test. Patch 5 adds one hashing check that the
evidence claims. Patch 6 corrects the evidence.

### Counterexamples (each planted in a scratch copy via `assignInNamespace`; all nine files stay green)

Each probe was first shown to change product output in a standalone script,
for example probe A makes a fact-free experiment with a declared policy
construct instead of refusing.

| Probe | Planted fault | Contract clause it breaks |
| --- | --- | --- |
| A | `ledgr_availability_activation`: `active = length(declared) > 0L` (a declared `valuation_policy` no longer activates) | Activation: "an experiment that declares a valuation policy requires the declared-session clock" |
| E | `active = any(c("sessions","trading_status") %in% declared) \|\| !is.null(vp)` (membership-only or lifetime-only snapshots no longer activate) | Activation: "membership, sessions, trading-status or lifetime facts ... require the declared-session clock" |
| B | `max_sessions_default` forced TRUE in `ledgr_valuation_summary_compute` and in the plan's `valuation.max_sessions` default | Disclosure / Activation: "the marker follows the value" |
| C | `ledgr_plan_pulse` emits accepted fills in C-locale stable-ID order instead of decision-axis order | Affordability: "Accepted fills remain emitted in decision-axis order" |
| D | `ledgr_fold_reconciliation_detail` writes `cash_before = recorded_final_cash` | Affordability: "`cash_before` is the recorded cash less the pulse's summed fill cash effects (LR-03)" |
| F | `ledgr_experiment_plan()$checks$status` collapses `declared` and `disabled` to `omitted` | Disclosure: plan "distinguishes disabled, omitted, declared, and assumption-backed families" |

Why they pass:

- A and E: only the status-family case is tested (activation file, line 30).
- B: every marker assertion checks a value of 5. No test checks a non-default horizon.
- C: in affordability test 4, the decision-axis order (Zbuy, Abuy, Sell) and the stable-ID order give the same accepted fills, Abuy then Sell.
- D: in the same test every cash figure is 0.
- F: only `omitted` and `assumption_backed` are asserted.

The archived `test-availability-activation.R:23/:150/:257` covered the
horizon-2 `declared` marker, the all-`disabled` fact-free plan and
policy-driven activation. The bundle dropped them without a reason in the
evidence.

### Findings and patches

**1. Activation by every runtime family and by a declared policy; Date
boundary refusal** (`tests/testthat/test-activation-and-session-calendar.R`,
lines 30-43 and 57-76). The contract says "Zero or multiple matching open
sessions refuse", and no test checks it. The archived
`test-fold-preparation.R:646/653` checked it, and the evidence does not say
why it was dropped. Catches probes A and E.

```diff
@@ test_that("availability requires declared sessions and membership rules must name a declared universe", {
   status <- ledgr::ledgr_facts_trading_status(data.frame(instrument_id = "AAA", status = "active", source = "venue",
     effective_from = as.POSIXct("2020-01-01", tz = "UTC"), knowledge_time = as.POSIXct("2019-12-31", tz = "UTC")))
-  no_clock <- availability_snapshot(sessions = NULL, families = list(status))
+  # Each runtime family alone, and a declared valuation policy on a fact-free snapshot, activates the clock.
+  for (families in list(list(status), list(availability_membership(list("AAA"))), list(availability_terminal(day = 3)), list())) {
+    no_clock <- availability_snapshot(sessions = NULL, families = families)
+    on.exit(ledgr::ledgr_snapshot_close(no_clock), add = TRUE)
+    expect_error(ledgr::ledgr_experiment(no_clock, function(ctx, params) ctx$hold(), universe = "AAA",
+      opening = ledgr::ledgr_opening(cash = 100), cost_model = ledgr::ledgr_cost_zero(),
+      valuation_policy = if (length(families) == 0L) ledgr::ledgr_valuation_stale(1)),
+      class = "ledgr_availability_sessions_required")
+  }
   clock <- availability_snapshot()
-  on.exit(ledgr::ledgr_snapshot_close(no_clock), add = TRUE)
   on.exit(ledgr::ledgr_snapshot_close(clock), add = TRUE)
-  expect_error(ledgr::ledgr_experiment(no_clock, function(ctx, params) ctx$hold(),
-    opening = ledgr::ledgr_opening(cash = 100), cost_model = ledgr::ledgr_cost_zero()),
-    class = "ledgr_availability_sessions_required")
@@ test_that("Date starts and ends resolve to venue session instants while POSIXct stays exact", {
   ledger <- ledgr::ledgr_results(bt, "ledger")
   expect_equal(nrow(ledger), 0L)
+  # A Date with no declared open session refuses rather than falling back to UTC midnight.
+  e <- expect_error(ledgr:::ledgr_experiment_window(exp, as.Date("2020-01-02"), as.Date("2020-01-05")),
+    class = "ledgr_session_boundary_unresolved")
+  expect_identical(e$match_count, 0L)
 })
```

**2. Plan family states and value-following markers.** The plan-state lines
go in the activation file, whose test 1 already builds both experiments. The
horizon-2 lines go in `test-plan-and-result-disclosure.R`, test 2. Catches
probes B and F.

```diff
@@ test_that("fact-free experiments keep their bar-native clock ...", {
   expect_identical(implicit$valuation_policy$exhausted, "freeze")
+  # Plan family states (disclosure rule group): a fact-free plan is disabled, evidenced sessions are declared.
+  expect_identical(ledgr::ledgr_experiment_plan(plain)$checks$status, rep("disabled", 4L))
+  expect_identical(ledgr::ledgr_experiment_plan(implicit)$checks$status, c("omitted", "declared", "omitted", "omitted"))
```

```diff
@@ test_that("results disclose assumed session knowledge and mark defaults by value", {
   expect_output(summary(bt), "Stale-mark horizon:", fixed = TRUE)
+  # The marker follows the value: a declared two-session horizon is not the default.
+  declared <- ledgr::ledgr_experiment(snapshot, function(ctx, params) ctx$hold(),
+    opening = ledgr::ledgr_opening(cash = 100), cost_model = ledgr::ledgr_cost_zero(),
+    valuation_policy = ledgr::ledgr_valuation_stale(2))
+  a <- ledgr::ledgr_experiment_plan(declared)$assumptions
+  expect_false(a$default[a$setting == "valuation.max_sessions"])
+  two <- ledgr::ledgr_run(declared, run_id = "declared-horizon")
+  on.exit(close(two), add = TRUE)
+  expect_false(ledgr::ledgr_valuation_summary(two)$max_sessions_default)
+  expect_output(print(two), "valuation stale-mark horizon 2 sessions (declared)", fixed = TRUE)
 })
```

**3. Emission order and `cash_before`**
(`tests/testthat/test-affordability-and-reason-codes.R`, lines 54-79). The new
scenario makes the three orders differ, gives a nonzero net cash change, and
shows that cash passes through -50 within the pulse, so there is no intrapulse
cash floor. Catches probes C and D.

```diff
 test_that("accepted fills keep decision order and reconciliation records both cash orders without an intrapulse cash floor", {
-  snapshot <- availability_snapshot(list(Zbuy = rep(10, 4), Abuy = rep(10, 4), Sell = rep(10, 4)))
+  # Decision axis Bbuy, Zsell, Abuy; C order Abuy, Bbuy, Zsell; the cash scan credits Zsell first.
+  snapshot <- availability_snapshot(list(Bbuy = rep(10, 4), Zsell = rep(10, 4), Abuy = rep(10, 4)))
   on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
   exp <- ledgr::ledgr_experiment(snapshot, function(ctx, params) {
-    if (ctx$ts_utc == "2020-01-01T16:00:00Z") c(Zbuy = 10, Abuy = 10, Sell = 0) else ctx$hold()
-  }, universe = c("Zbuy", "Abuy", "Sell"),
-    opening = ledgr::ledgr_opening(cash = 0, positions = c(Sell = 10), cost_basis = c(Sell = 10)),
+    if (ctx$ts_utc == "2020-01-01T16:00:00Z") c(Bbuy = 5, Zsell = 0, Abuy = 10) else ctx$hold()
+  }, universe = c("Bbuy", "Zsell", "Abuy"),
+    opening = ledgr::ledgr_opening(cash = 0, positions = c(Zsell = 20), cost_basis = c(Zsell = 10)),
     cost_model = ledgr::ledgr_cost_zero())
   bt <- ledgr::ledgr_run(exp)
   on.exit(close(bt), add = TRUE)
   fills <- ledgr::ledgr_results(bt, "fills")
-  expect_identical(fills$instrument_id, c("Abuy", "Sell"))
-  expect_identical(fills$side, c("BUY", "SELL"))
-  expect_equal(fills$qty, c(10, 10), tolerance = 0)
-  expect_equal(ledgr::ledgr_results(bt, "equity")$cash, rep(0, 4), tolerance = 0)
-  expect_equal(ledgr::ledgr_results(bt, "equity")$equity, rep(100, 4), tolerance = 0)
+  # Emitted in axis order, so cash passes through -50 after Bbuy: no intrapulse floor.
+  expect_identical(fills$instrument_id, c("Bbuy", "Zsell", "Abuy"))
+  expect_identical(fills$side, c("BUY", "SELL", "BUY"))
+  expect_equal(fills$qty, c(5, 20, 10), tolerance = 0)
+  # 0 + 20 * 10 - 5 * 10 - 10 * 10 = 50 after the fills at the second open.
+  expect_equal(ledgr::ledgr_results(bt, "equity")$cash, c(0, 50, 50, 50), tolerance = 0)
+  expect_equal(ledgr::ledgr_results(bt, "equity")$equity, rep(200, 4), tolerance = 0)
   d <- ledgr::ledgr_results(bt, "diagnostics")
   execution <- d[d$stage == "execution" & d$outcome == "filled", ]
-  expect_identical(execution$reason_code, c("", ""))
+  expect_identical(execution$reason_code, c("", "", ""))
   reconciliation <- d[d$reason_code == "affordability_reconciled", ]
   expect_equal(nrow(reconciliation), 4L)
   detail <- ledgr:::ledgr_json_read_nested(reconciliation$detail_json[[1]])
   expect_equal(detail$cash_before, 0, tolerance = 0)
-  expect_equal(detail$virtual_final_cash, 0, tolerance = 0)
-  expect_equal(detail$recorded_final_cash, 0, tolerance = 0)
+  expect_equal(detail$virtual_final_cash, 50, tolerance = 0)
+  expect_equal(detail$recorded_final_cash, 50, tolerance = 0)
 })
```

**4. Patch verification.** I ran patches 1 to 3 on a scratch copy against the
frozen product.

- Debug 0 and debug 1: activation 6 tests and 33 expectations, disclosure 3 and
  35, affordability 5 and 33, all green.
- Each of probes A to F, planted alone, makes exactly the intended test fail.

**5. qlcal hashing claim is untested**
(`test-fact-inspection-and-calendar-adapters.R`, around line 117). The
evidence keeps the archived heavy block `test-availability-qlcal.R:65`
("metadata and assumptions enter existing identity") and says provenance and
hours are "hashed materialized evidence". No test checks that a hash depends
on them. Patch (verified with debug 0 and 1, qlcal installed):

```diff
   expect_identical(unserialize(serialize(family, NULL)), family)
+  # Provenance is hashed evidence, and a regeneration hashes identically (no generation time).
+  regenerate <- function(source) ledgr::ledgr_facts_sessions_qlcal(calendar, as.Date("2024-07-03"), as.Date("2024-07-05"),
+    "NY", "America/New_York", "09:30:00", "16:00:00", overrides = override, provenance = list(source = source))$fact_hash
+  expect_identical(regenerate("test"), family$fact_hash)
+  expect_false(identical(regenerate("other"), family$fact_hash))
```

**6. Evidence corrections** (`tickets.yml`, LDG-3306 `evidence`).

- The "Reported gap" bullet names only P5. The contract also binds the **P3
  stop**: `affordability_reconciliation_failed` with INCOMPLETE and the
  accepted prefix (LR-14, `R/fold-loop.R` around line 538). Nothing tests it,
  and the evidence does not mention it. Append to that bullet:
  "The P3 reconciliation stop (diagnostic `affordability_reconciliation_failed`, INCOMPLETE with the accepted prefix, LR-14) is likewise not provoked: the planner's virtual cash equals the recorded cash by construction, and forcing a mismatch would need a mock of the internal planner, which is not a dependency boundary. Routed with the P5 gap to LDG-3303 under the same terms."
- After patches 1, 2, 3 and 5, update the "Files:" bullet:
  - activation 124 lines (was 113)
  - disclosure 94 (was 84)
  - affordability 91 (was 88)
  - fact inspection 165 (was 160)
  - total 1,154 test lines (was 1,125)
  - 50 tests (unchanged) and 376 expectations (was 364)
  - Update the 1,163 lines-with-helper figure to 1,192.

### Minor, accept as-is (no change needed for merge)

- `test-provider-knowledge-and-timing.R:154`: pins the whole segment-limit
  message, which is stricter than the contract. The contract requires the
  fields, and lines 156-158 check them. Accept, or replace with `expect_match`
  per field.
- `test-plan-and-result-disclosure.R:26`: pins the column spacing in
  `"Costs:       supplied; ..."`, which is incidental print layout. Accept.
- `test-units-price-basis-and-universe.R:50`: "never carries volume" is tested
  only as the carry primitive honouring `carry_allowed = FALSE`. Line 55: the
  sticky terminal barrier is supplied by hand, so the resolver's sticky output
  (stays blocked after a relisting) is assumed, not tested. Both are
  acknowledged in the evidence (routed to LDG-3307 strict features). Confirm
  LDG-3307 keeps the archived `test-context-strict-features.R:776`
  relisting case.
- Untested, low risk:
  - default segment limit `max(4 * fact_count, 16)` and `segment_limit` in config identity
  - `execution_timing_version` in config identity
  - frozen holdings becoming target-restricted (the strategies only hold)
  - "sizing defaults" disclosure
- Overlap with the pilot:
  - Provider test "penultimate close fills at the final open ..." repeats the
    pilot's four terminal-row assertions (`test-fold-accounting.R:58`), on the
    declared clock instead of bar-native. Accept: the contract binds the
    declared-clock case separately.
  - Execution test 3's short refusal overlaps `test-fold-accounting.R:304` on
    the other clock. Accept.
- Repeated setup: the hold strategy with `ledgr_opening(cash = 100)` and
  `ledgr_cost_zero()` appears in about 20 tests, the same as in the pilot.
  Valuation tests 1 and 2 build the same snapshot. Accept.
- File names follow decision 6: each matches its contracts.md heading
  literally. Each header names its anchor.

## Elapsed time per file (frozen lib, machine shared with other bundles)

| File | debug 0 | debug 1 |
| --- | --- | --- |
| test-activation-and-session-calendar.R | 7.6 s | 8.3 s |
| test-affordability-and-reason-codes.R | 1.5 s | 1.8 s |
| test-context-planes-and-strategy-state.R | 6.4 s | 7.1 s |
| test-execution-and-target-semantics.R | 2.4 s | 2.8 s |
| test-fact-inspection-and-calendar-adapters.R | 4.1 s | 3.8 s |
| test-plan-and-result-disclosure.R | 5.3 s | 5.2 s |
| test-provider-knowledge-and-timing.R | 13.6 s | 13.3 s |
| test-units-price-basis-and-universe.R | 3.4 s | 3.2 s |
| test-valuation-and-terminal-outcomes.R | 14.3 s | 15.4 s |

All 50 tests and 364 expectations pass in both modes, with 0 skips. Patches
1 to 3 add about 1 s to the activation and disclosure files.

## What I checked

- Ran the nine files with debug 0 and 1. Planted six faults (A to F) and
  confirmed by execution that each one changes product output and that all
  nine files stay green.
- Read all nine files against the nine Availability rule groups in
  `contracts.md` (lines 1193-1610).
- Read the ticket evidence, Cut 30 decisions 1/4/5/6, `tests/README.md`, the
  pilot files and `helper-workloads.R`.
- Mined list: committed in b1ccebbd (tickets.yml only), before the tests in
  205c2491. The seven named regressions, the ticket-sourced LCL entries and
  the availability heavy blocks in `mining_sources.md` are triaged. I compared
  them against the archived `test-availability-activation.R` and
  `test-fold-preparation.R`; those dropped cases became findings 1, 2 and 5.
- Rules:
  - nothing runs outside `test_that()`
  - no product-source reading and no namespace census
  - no mocks; the one tamper is a DB write at the persistence boundary that provokes a hash refusal
  - no skips except `skip_if_not_installed("qlcal")`
  - cleanup via `on.exit`
  - the fresh-process qlcal child writes only to temporary files
- Helpers: `helper-data.R` grew from 29 to 67 lines. Its four functions only
  build fact families and snapshots; no engine, cache or observer.
- Evidence counts verified: 50 tests, 1,125 test lines, 364 expectations.
  Decision 6 naming is met. I did not rerun the whole-suite figure (77 tests,
  570 expectations).

Process note: my first scratch copy went by mistake into
`scratchpad/probe/`, which another reviewer was using (it held LDG-3308
files). For about 10 minutes, from 11:55, it overwrote that copy's
`helper-data.R` and added the nine LDG-3306 test files. I restored
`helper-data.R` from `cut30-ldg3308` and removed the added files. A probe
that reviewer ran around 11:55 may have used the wrong helper.
