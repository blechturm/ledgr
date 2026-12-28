# WS13 readiness assessment (early, bounded)

Role: readiness assessment for the maintainer, 2026-12-28. Agent-drafted by
Claude. It does not start certification, change a gate, fix a file or
regenerate evidence. Source: `origin/release/v0.3.0` at `4168ab82` (product
equal to `e062efe0`). Paths are repository-relative. Companion record:
[certification.md](certification.md). Probe and scan: [terminal/](terminal/).

## Verdict

**Not ready to certify, and nothing here blocks preparation.** Six items
block a green candidate today:

1. The certification synthesis still binds retired test machinery (G5, G8,
   profile completeness, `tests/test-gates.yml`). The maintainer must amend
   it before the WS13 cut.
2. The minimal-dependency job fails on one unguarded TTR test.
3. The blocking formatting lint has 387 findings: 340 in `tests/`, 47 in `R/`.
4. Windows CI fails two Cut 51 tests with the wrong refusal class. This is a
   product defect owned by M1 Cut 61 WS123.
5. **The terminal release fixture cannot run on the release, for three
   reasons, not one.** The two removed calls are the smallest of them. Its
   strategy is refused at `ledgr_experiment()` (since 2026-12-22). After
   migration, its `comparable()` fails on the new `equity$run_id` column.
   The migration also necessarily changes two pinned identity hashes in
   `expected.json`.
6. The M4 floor runner calls the deleted `tools/run-test-profile.R`.

The pkgdown home page (WS12) and CI cancellation (process) need decisions
but do not block preparation.

**Terminal result: the replacements are equivalent; the fixture is not
runnable without three caller changes.** `summary(bt, what = "valuation")`
and `summary(bt, what = "actions")` return values `identical()` to the
retired exports. All 12 valuation fields, the 8 outcome columns and the
warning match on a straight run, a reopened run and a resumed run.

---

## 1. Certification amendment required by the plain suite

**Finding.** [decisions.md, release-candidate-ci-evidence](../../../inst/design/decisions.md#release-candidate-ci-evidence)
routes a conflict and leaves it unresolved: "the maintainer amends the
certification synthesis before the WS13 cut". The macro plan
([WS13](../../../inst/design/ledgr_v0_2_3_spec_packet/macro_plan.md#ws13-release-candidate-certification-r1-m4))
fixes the direction: "Retired test profiles and thresholds cannot certify a
candidate. Retain the current platform, minimum-dependency and coverage
rules." The text itself has not changed.

| Clause in `inst/design/rfc/rfc_release_candidate_ci_evidence_v0_2_3_synthesis.md` | Says | Plain suite requires (`rfc_test_suite_plain_v0_2_x_synthesis.md`, tests/README.md) | Proposed amendment |
| --- | --- | --- | --- |
| D3 DAG | "G5 isolated CRAN; … G8 review profile and profile completeness" | §3: the profiles, `prepare-cran-test-library.R` and `check-release-test-profiles.R` are deleted. §4: every job runs the whole suite, with no tiers. §2: no completeness checker | Retire G8. Retire G5 as a profile. If a CRAN-like run is wanted, redefine it as an `R CMD check --as-cran` of the G0 tarball with `NOT_CRAN` unset (the maintainer chooses) |
| D3, census binding | "Seed v2's census table (Section 4.2) is binding as the initial mapping" | Its rows "Ordinary fast profile", "Isolated-CRAN preparation/profile", "Review profile", "Profile completeness" and "v0.1.x acceptance tests" name retired machinery | Retire those five rows, giving plain-suite §3–4 as the reason. **Add** rows for the existing steps that the census lacks: the no-Suggests minimal job (`R-CMD-check-minimal`), `tools/debug-comparison.R` on Linux and Windows, and the locale-ordering step |
| D4 | "Isolated CRAN preparation and coverage are separate jobs" | No isolated CRAN preparation | "Coverage is a separate job" |
| D4 / G3 | G3 means measured floor versions (M4) | §4 keeps a separate minimal job: hard dependencies plus testthat, no Suggests | Say whether G3 also covers no-Suggests or whether it stays a separate gate. Today it is neither |
| D5 example | `id: fast-profile-reference` | No fast profile | Use a live record, for example `terminal-release-fixture` |
| D6 binding remote | "test-profile completeness, isolated CRAN, the coverage threshold" | Coverage is reported with an 80 % review target and no threshold ([release gates](../../../inst/design/contracts.md#contract-verification-release-gates), already amended) | Remove completeness and isolated CRAN. Change coverage to "coverage run completes, percentage reported" |
| D6 paragraph | "The registered local host owns the fast-profile budget in `tests/test-gates.yml` …; the workflow comment … is corrected" | The file and the comment no longer exist | Delete |
| D7 | Outputs come from "… the test control plane …" | The control plane is deleted | Change to "testthat, `R CMD check`, registered checkers" |

Keep unchanged: D1, D2, D8 (the coverage-abort retry matches the playbook),
D9 to D12, §4 and §5. The contract sentence "Main-branch CI and
tag-triggered CI are separate gates" in the release gates is replaced later
by the implementation cut (§4 of the synthesis), not by this amendment.

**Owner.** The maintainer writes the amendment, an operative text in the
amendment table format the synthesis already uses. Drafting can be
delegated. It is needed before the WS13 tooling cut, not before preparation.

## 2. Minimal-dependency TTR failure

**Finding, confirmed.** `tests/testthat/test-native-run-record.R:50-56`
("copied runs retain ordered input fields, values and independent bindings")
builds `ledgr::ledgr_ind_ttr("ATR", "hlc", n = 2, output = "atr")` at line 56
without a guard. CI reports it at line 55, the start of the
`ledgr_experiment()` call. The test was added by WS103 (`2b5a36fd`,
2026-12-26), before Cut 58.

**Guard pattern elsewhere**: `skip_if_not_installed("TTR")` as the first line
of the block. Examples are `test-native-run-parameters.R:348`,
`test-persistence-completion-evidence.R:157`,
`test-persistence-current-format.R:266`, `test-strategy-feature-maps.R:77`,
`test-strategy-reproducibility.R:93`, every block of
`test-context-ttr-adapter.R` (95–611) and `test-context-feature-path.R:447, 513, 563`.

**Scan for others.** I grepped `tests/` for `ledgr_ind_ttr`, `TTR::`,
`requireNamespace`, `skip_if_not_installed` and `pkg::` for every Suggests
package. Every other TTR use sits inside a guarded block.
`requireNamespace("mirai")` at `test-candidate-evidence.R:478` is a
conditional branch. The many `withr::` uses are unguarded, but withr is a
hard dependency of testthat, which the minimal job allows. The dynamic
evidence agrees: the minimal job had exactly 1 error, with 13,869 tests
passed and 44 skipped.

**Smallest change** (test owner: the native run record topic):

```diff
 test_that("copied runs retain ordered input fields, values and independent bindings", {
+  skip_if_not_installed("TTR")
   original <- tempfile(fileext = ".duckdb")
```

**Reconciliation with WS3/WS9.** Their handoff ([ws13_handoff.md §2](https://github.com/blechturm/ledgr/blob/173cff96/dev/audit/ws3_ws9/ws13_handoff.md))
prefers to keep the native-record behaviour covered without TTR, through a
native indicator or a guarded second case. The guard is the tests/README
rule and the one-line fix. It skips the whole copy-run case only in the
minimal job, and the ordinary jobs still run it. A split keeps it running
there too, at the cost of a second block. Either is valid. Choosing it is
the test owner's call; a skip is not a weakening of the expectation.

## 3. Blocking formatting lint

**Evidence (not rerun).** Comparison from [certification.md](certification.md)
item 2: base `d22beb29` had 386 findings, release `4168ab82` has 387. Cut 58
introduced 2 (`R/promotion-context.R:359` and
`tests/testthat/test-walk-forward-fold-lifecycle.R:971`) and resolved 1.
From the same local record (`findings.csv`, lintr 3.4.0, styler 1.11.0):

- by linter: brace 235, semicolon 126, commas 26;
- by root: `tests/` 340, `R/` 47 across 26 files, `tools/` 0; 63 files in all.

The job is blocking through `--fail-on-findings=true`
(`.github/workflows/R-CMD-check.yaml:133`). `464ea74f` (2026-11-29) fixed the
177 findings then outstanding. The current 387 accrued after that while the
job stayed red.

| Option | What it does | Cost | Gate effect |
| --- | --- | --- | --- |
| A. Fix all 387 | Mechanical brace, semicolon and comma edits in 63 files | Small per line but wide. It touches 26 `R/` files that M1 (Cuts 61–65) and WS11b (Cuts 66–68) are editing, including `R/sweep.R`, `R/promotion-context.R` and `R/walk-forward-grid.R`, so it must land after their integration or it causes conflicts. It needs the whole suite and the debug comparison. No behaviour change | Green, and stays green only if new code is clean |
| B. Fix only the 2 that Cut 58 introduced | Two edits | Trivial | **Still red**, with 385 left. It restores parity with the base and nothing more |
| C. Change the blocking mode | Make it advisory (`--fail-on-findings=false`), or make it fail only on findings new against a recorded baseline or the merge base | Small workflow and runner change. A baseline needs a committed findings file and a match rule (file, linter, message and source line, as in the Cut 58 comparison) | Advisory removes the gate. A ratchet keeps it for new code. **Either is a release-gate change**: D6 lists lint as binding remote, so it needs the maintainer and goes into the §1 amendment |

Recommendation for the maintainer: decide C (ratchet or advisory) together
with the §1 amendment. If the gate stays blocking, schedule A as one
mechanical cut after M1 and WS11b integrate and before the candidate, using
styler where it applies. B alone does not make the gate green.

**Owner.** The maintainer decides the gate. WS13 implements it. A is a
chore cut after integration.

## 4. CI cancellation and documentation-only skips

**Mechanism** (`.github/workflows/R-CMD-check.yaml` at the release):

- Lines 20–22: `concurrency.group = <workflow>-<ref>` and
  `cancel-in-progress` is true for every ref except `refs/heads/main` and
  `refs/tags/v*`. A push run and a `workflow_dispatch` run on
  `release/v0.3.0` share one group. Any later run on that ref cancels the
  one in progress, and that includes a dispatched full-tier run.
- Lines 68–87: a branch `push` in the quick tier whose diff
  (`before..sha`) touches only `inst/design/` or `docs/` sets `run=false`.
  Concurrency is decided before `plan`. So a **documentation-only push
  cancels the in-flight full run and then runs nothing**. When a code push
  is cancelled this way, the code commit gets no complete run, because the
  next push's range covers only the documentation commit. This is how
  `e062efe0` was left without a result (certification.md).
- Pull-request refs (`refs/pull/N/merge`) form their own groups and run the
  full tier, but a new head commit cancels them too.

**Options for a certification candidate** (none applied):

| Option | How | Cost and risk |
| --- | --- | --- |
| Protected window | Hold pushes to `release/v0.3.0` from dispatch until every job is terminal, as now | No change. It depends on discipline, and one stray documentation push loses the run |
| Dispatch on a fresh non-`v` tag or dedicated ref (for example `cert/v0.3.0-1`) | Push the ref, then `gh workflow run R-CMD-check.yaml --ref <ref> -f tier=full`. Nothing else enters that group | The ref push itself starts a quick run, which the dispatch cancels; that is harmless. Do not use a `v*` tag: those are the release tags, immutable under the D1 ruleset |
| Certification workflow per D3/D5 (the WS13 implementation) | Its own workflow keyed by SHA, for example `group: certify-${{ github.sha }}`, with `cancel-in-progress: false` and no path filter (D5: "no path-filter inference") | Part of the planned WS13 cut. `workflow_dispatch` needs the file on the default branch (D9 bootstrap) |

Recommendation: use a dedicated ref for pre-certification runs now. The
certification workflow replaces it later. Changing the existing concurrency
expression is a gate change and the maintainer's decision.

**Windows result from the dispatched run** (maintainer request): blocker 5
in [certification.md](certification.md) records two Windows failures,
`tests/testthat/test-persistence-run-lifecycle.R:164` and
`tests/testthat/test-state-reconstruction.R:419`. Both get
`ledgr_run_hash_mismatch` instead of `ledgr_snapshot_source_unavailable`
when the split source file is missing. The likely cause is
`normalizePath()` of a missing 8.3 short path under the runner's `RUNNER~1`
temp root, which no longer equals the stored long-form locator. **Owner: M1
Cut 61 WS123** (source binding in `R/run-store.R`). The tests do not
change. Consequence for this run: on Windows, `Compare debug off and on`
and `Report coverage` were **skipped** after the check failed, so the
Windows debug comparison is unverified on this product. All three Ubuntu
legs ran it successfully.

## 5. Terminal release fixture

Files: `dev/bench/v0_2_2_long_window_regression/terminal_release.R`,
`check_terminal_record.R`, `terminal_build.R`, `run_release.R`,
`evidence/terminal_release/expected.json`. Probe:
[terminal/probe.R](terminal/probe.R), output
[terminal/probe_output.md](terminal/probe_output.md). It is a scaled copy
with 8 instruments and 60 sessions, the same gap, terminal and freeze
pattern, the same strategy, policies, interrupt and restart flow, and the
installed release build. The 504-session fixture was not run.

### 5.1 Three breaks, in execution order

| # | Line | Break | Since | Evidence |
| --- | --- | --- | --- | --- |
| 1 | 111 (strategy), reached at 123 | The strategy reads `getOption("ledgr.probe.interrupt")`. Admission refuses it: `ledgr_strategy_tier3`, "Direct workspace or option access: getOption". There is no override | `5a8ebeb7`, 2026-12-22 (WS85, LDG-3373–3375), after the last green run at `bdf950b9` | Probe §3 |
| 2 | 140–141 | `ledgr_valuation_summary()` and `ledgr_corporate_action_summary()` no longer exist, even internally | `29152b8c` (LDG-3429, Cut 58) | Probe §1 |
| 3 | 187–190 | `as_tibble(bt, what = "equity")` now leads with `run_id`. `comparable()` drops `run_id` only from the events and the diagnostics, so straight (`terminal-straight`) against resumed (`terminal-resumed`) fails `stopifnot` | `9fc0127f` (LDG-3436, Cut 58) | Probe §3: as written FALSE, with `equity$run_id` dropped TRUE |

The WS3/WS9 handoff (§1) found only break 2 and called the two-line
substitution "structurally sound". It is necessary but not sufficient.

### 5.2 Equivalence of the replacements (break 2)

- **Source.** At `29152b8c^`, `ledgr_valuation_summary` and
  `ledgr_corporate_action_summary` have formals and bodies identical to the
  installed `ledgr_backtest_valuation` and
  `ledgr_backtest_corporate_actions`. `summary(bt, what =)` returns those
  producers' values directly (`R/backtest-results.R:941-951, 972-984`). LDG-3429
  only renamed them; no later commit changed their bodies (probe §2).
- **Values.** On the same handle, the old functions, read from git and
  evaluated in the installed namespace, and `summary(bt, what =)` give
  `identical()` valuation objects, action objects, warning lines and
  fixture-normalized fields, for the straight, reopened and resumed runs
  (probe §4).
- **Fields and types.** The fixture reads 12 valuation fields:
  `valuation_state` (character); the five session and instrument counts
  (integer); the five values and weights plus `total_return` (double). It
  reads `terminal_outcomes`, a tibble with three character label columns
  and `price`, `quantity` and `proceeds` as doubles. The row semantics are
  one row per terminal disposition, in the same order: T10 write-off, T15
  last_mark, T20 last_permissible. This agrees with the WS3/WS9 field-presence
  check ([ws13_summary_fields.R](https://github.com/blechturm/ledgr/blob/173cff96/dev/audit/ws3_ws9/tools/ws13_summary_fields.R)).
  Their check showed presence only, and their run may have had no terminal
  dispositions. This probe adds value identity on three populated outcome
  rows.
- **Other names** the fixture reaches are all present: every public call;
  the internals `ledgr_result_assumption_warning`, `ledgr_snapshot_connection`
  and `ledgr_diagnostic_decode`; the tables `ledger_events`, `equity_curve`
  and `run_completion`; and the `ledgr_run_info` fields `status`,
  `error_msg` and `completion_evidence_available`. The interrupted run
  rolls back to 0 rows in each table and 0 trace rows.

### 5.3 What `check_terminal_record.R` and `expected.json` would check after migration

`check_terminal()` compares `snapshot`, `native_identities` and `outputs`
with `identical()` against `expected.json`. It also checks the identity
arms for completeness and consistency (lines 19–51).

| `expected.json` part | Produced from | Changed by the migration? |
| --- | --- | --- |
| `snapshot` | `ledgr_snapshot_info()`, fixture bars and facts | No |
| `outputs.events`, `equity`, `equity_rows`, `diagnostics` | ledger strings, `equity$equity`, diagnostic counts | No. `equity$run_id` is not read by `normalize()` |
| `outputs.valuation` (12 fields), `terminal_outcomes`, `warning` | the summary values | No. They are proven identical (5.2) |
| `outputs.status`, `stop_reason` | `ledgr_run_info()` | No |
| In-script assertions (lines 241–336: dispositions, write-off and marks, 85 frozen sessions, the 38-session freeze, the frozen-at-end value, 678 postings, sizing at sessions 1 and 127, fills at the next open) | the same captures | No. They read only unchanged fields |
| `native_identities.*.strategy_source_hash` and `config_hash`, for all four arms | strategy text: `admission$record$text_hash` and the strategy key inside the config (`R/backtest-config.R:38-48`) | **Yes, necessarily.** Break 1 forces a strategy edit, and any edit changes both hashes. `strategy_params_hash`, `snapshot_hash`, `feature_set_hash` and `risk_chain_hash` should not change |
| self-test (`check_terminal_record.R:128-146`, events[[404]] is the T10 write-off) | outputs | No |

So the economic assertions and the `outputs` and `snapshot` sections would
be checked unchanged. `native_identities` cannot be checked unchanged: 8
values (2 per arm) need a reviewed identity transition. The existing
`--accept` path cannot provide it, because `terminal_update_target()`
(`check_terminal_record.R:55-60`) is hard-wired to the LDG-3363 transition.
It refuses unless the pin blob is `d2f5c575…`, and the current blob is
`f2563a8c…`. A pin update therefore needs a ticket that authorizes it, as
the playbook ([standing release-claim gates](../../../inst/design/release_ci_playbook.md#standing-release-claim-gates))
requires, following the LDG-3363 rebaseline precedent. Whether product work
since `bdf950b9` also moved other identity fields or any output is unknown
until the full fixture runs. Any such difference is a finding, not
something the transition absorbs.

### 5.4 Smallest caller migration (proposed, not applied)

```diff
--- a/dev/bench/v0_2_2_long_window_regression/terminal_release.R
+++ b/dev/bench/v0_2_2_long_window_regression/terminal_release.R
@@ strategy <- function(ctx, params) {
-  if (isTRUE(params$interrupt) && isTRUE(getOption("ledgr.probe.interrupt")) && identical(ctx$ts_utc, params$interrupt_at)) {
+  if (isTRUE(params$interrupt) && !is.null(findRestart("ledgr.probe.interrupt")) && identical(ctx$ts_utc, params$interrupt_at)) {
     rlang::interrupt()
   }
@@ capture_result <- function(bt) {
-  valuation <- ledgr_valuation_summary(bt)
-  corporate <- ledgr_corporate_action_summary(bt)
+  valuation <- summary(bt, what = "valuation")
+  corporate <- summary(bt, what = "actions")
@@
-first <- withr::with_options(list(ledgr.probe.interrupt = TRUE),
-                             tryCatch(retry(), interrupt = identity))
+first <- withRestarts(tryCatch(retry(), interrupt = identity),
+                      ledgr.probe.interrupt = identity)
@@
-restart <- withr::with_options(list(ledgr.probe.interrupt = FALSE), capture_result(retry()))
+restart <- capture_result(retry())
@@ comparable <- function(x) {
-  x$events$event_id <- x$events$run_id <- x$diagnostics$run_id <- NULL
+  x$events$event_id <- x$events$run_id <- x$diagnostics$run_id <- x$equity$run_id <- NULL
```

The restart pattern is the one the suite already uses for invocation-scoped
faults (`tests/testthat/test-persistence-completion-evidence.R:102-112`),
and admission accepts it (probe §3). The probe runs exactly this migrated
flow green. In addition, a one-time `expected.json` transition is needed for
the 8 identity values, together with a `terminal_update_target()` update
naming the current blob. That needs maintainer authorization. Do not use
`--accept` as it stands.

**Owner.** WS13 owns the fixture repair and the final-candidate run
([macro plan, early release check](../../../inst/design/ledgr_v0_2_3_spec_packet/macro_plan.md#ws13-release-candidate-certification-r1-m4)).
The maintainer authorizes the identity transition. WS3/WS9 owns the
historical parity records only.

## 6. Certification-script compatibility with the public API

Static scan: [terminal/api_scan.R](terminal/api_scan.R), output
[terminal/api_scan.md](terminal/api_scan.md). It covers 51 scripts at the
release: the long-window suite, the M4 install floor, `tools/`,
`dev/build-site.R`, `dev/fold_phase_check/` and `dev/pin_reference/`. It
matches every `ledgr_*(` and `ledgr::`/`ledgr:::` reference against the
184 exports and the 2,189 functions defined in `R/`, and checks script
targets against the tree.

| Script:line | Symbol | Status | Replacement or action |
| --- | --- | --- | --- |
| `dev/bench/v0_2_2_long_window_regression/terminal_release.R:140` | `ledgr_valuation_summary` | removed (Cut 58) | `summary(bt, what = "valuation")` (§5) |
| `…/terminal_release.R:141` | `ledgr_corporate_action_summary` | removed (Cut 58) | `summary(bt, what = "actions")` (§5) |
| `…/terminal_release.R:111` | `getOption()` in the strategy | refused by admission (WS85) | `findRestart()` (§5) |
| `…/terminal_release.R:190` | `equity` gained `run_id` | result-shape change (LDG-3436) | drop `equity$run_id` in `comparable()` (§5) |
| `…/terminal_release.R:150, 172, 174` | `ledgr:::ledgr_result_assumption_warning`, `ledgr_snapshot_connection`, `ledgr_diagnostic_decode` | internal, present | none; these are internal hand-offs to recheck after M1 |
| `dev/bench/v0_2_2_long_window_regression/helpers.R:307` | `ledgr_select_top_n` | removed | `ledgr_select_top` (outside the terminal check; ordinary, scale and walk-forward profiles) |
| `…/helpers.R:404` | table `strategy_state`, column `state_json` | removed table (only a name in `R/fold-phase-contract.R:5` remains) | Profile-only; WS3/WS9 recorded it. The DoD says to review the shared helpers before relying on those profiles |
| `dev/bench/v0_2_3_install_floor/run_floor_checks.R:44-47` | `tools/run-test-profile.R --profile=fast` | **file deleted** (Cut 30, plain suite §3) | Replace with the plain suite on the floor library: `R CMD check --no-manual --no-build-vignettes` of the G0 tarball, or `testthat::test_local()` with debug set before load, per tests/README. Also retire `fast_profile_summary.csv` as floor evidence. This is the DoD's "Refresh its retired test command" |
| `tools/debug-comparison.R:54` | `ledgr:::ledgr_lot_fill`, `ledgr:::ledgr_lot_book` | internal, present | none |
| `tools/check-readme-example.R`, `check-coverage.R`, `run-advisory-lint.R`, `render-vignettes-gfm.R`, `dev/build-site.R` | — | no unexported or missing calls | The first four ran in CI on `4168ab82` (README check, coverage and debug comparison green on Ubuntu). `build-site.R` see §7 |

For the wider `dev/bench` and `dev/spikes` inventory (durable run memory,
rule 3, real-data scale, Sharadar, residual performance), see the WS3/WS9
static census in
[evidence_spikes.md](https://github.com/blechturm/ledgr/blob/173cff96/dev/audit/ws3_ws9/evidence_spikes.md).
Those scripts are not certification gates. I have not repeated that census.

## 7. pkgdown home page exception and WS12

`dev/audit/cut58/ws119/pkgdown/README.md`: the maintainer accepted a Cut 58
exception on 2026-12-28. `dev/build-site.R` stops in `build_home_index()`
while downlit highlights the README install block
(`requireNamespace("pak")` / `pak::pak(...)`). The error is "incorrect
number of dimensions". The base `d22beb29` fails identically, while
reference, articles and NEWS build. It needs `build_site()` state, because
`build_home()` alone succeeds.

Dependencies:

- WS12 owns the fix before publication. The README is also being edited
  there: M1 finding B and the WS11a reader migration.
- The WS13 early site check (macro plan) runs `dev/build-site.R` in a clean
  checkout only after WS12 repairs both the home page and the Cut 47
  reference index.
- G7 needs a complete site bundle, so certification cannot pass G7 while
  this exception stands.

No WS13 action before WS12 lands.

---

## Proposed implementation sequence

**Now (no dependency):**

1. The maintainer amends the certification synthesis (§1) and decides the
   lint mode (§3, option C or A). They are one decision document.
2. A test-only fix for the TTR guard or split (§2). It can land on its own;
   it touches no M1 or WS11b file.
3. A WS13 prep ticket for the terminal fixture caller migration (§5.4) and
   the M4 floor runner refresh (§6). These are code-only `dev/bench`
   changes. Run the migrated fixture once on the current release for
   diagnosis only. Record which identity fields and outputs differ. Do not
   update the pin.
4. Use a dedicated ref for pre-certification CI runs (§4).

**After M1 (Cuts 61–65):**

5. The Windows refusal-class defect (§4), fixed in Cut 61 WS123. Then a
   full-tier run on a dedicated ref to see Windows and its debug comparison.
6. The identity transition for `expected.json` (§5.3), authorized by the
   maintainer and taken on the integrated product. The Cut 64 format
   transition and Cut 65 export changes can move identities or names again.
   Recheck the three internals the fixture calls.

**After WS11b (Cuts 66–68):**

7. The lint cleanup, if the gate stays blocking (§3 A), as one mechanical
   chore cut after M1 and WS11b integrate. P1 and P5 edit
   `R/promotion-context.R` and the walk-forward files.
8. Re-scan the certification scripts (§6) against the integrated exports.
   Cut 65 and P5 change public shapes.

**After WS12:**

9. The early site check: pkgdown home page and reference index (§7). The
   NEWS removal entries (P4) are covered by the WS12 handoff.

**Then:** the WS13 tooling cut (certification and publication workflows,
census check, G3 manifest), the rehearsal and the final-candidate terminal
run without `--accept`, with both success markers.

## Coordinate with the WS3/WS9 agent

- **Terminal fixture.** Their handoff §1 lists only the two removed calls.
  Tell them about breaks 1 and 3 and the identity-pin consequence (§5.1 and
  §5.3). They should not cite the two-line substitution as sufficient.
  Their field-presence check and this value-identity probe agree.
- **Minimal dependencies.** Agree on the guard against a split (§2); either
  satisfies their concern.
- **Long-window profiles.** `helpers.R:307` and `:404` (§6) are theirs to
  repair before any ordinary, scale or walk-forward profile runs. The
  terminal path does not execute them.
- **Lint.** Their handoff §3 says WS11b owns the comparison; it is recorded
  in certification.md item 2. Nothing in `dev/` is linted (`.lintr`
  excludes `dev`).
- **Resources.** The full 504-session fixture and the Windows reruns need a
  machine window coordinated with M1 and WS3/WS9 timing work.
