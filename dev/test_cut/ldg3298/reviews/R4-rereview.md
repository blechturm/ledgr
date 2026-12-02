# R4 re-review: bundle F3, Type 1

Verdict: PASS

I read the worktree at `b4d4a680` and compared it with `3f9082e1` for the seven F3 test files, the F3 section of `helper-shared-fixtures.R`, `tests/claims.yml`, `ledger/F3.csv`, `reports/F3.md` and both responses. I ran the seven files once with debug off against `cut29-lib` (result in the last section).

## Earlier findings

| ID | Status | Where / note |
| --- | --- | --- |
| F3-1 | fixed | Fixture-level checks are fast in their own blocks: LTB-1188 (`test-fold-context.R:1297`), LTB-1189 (`:1391`) and LTB-1192 (`:1528`). LTB-0100 (`:972`), LTB-0089 (`:1042`), LTB-0117 (`:1023`) and LTB-0531 (`:1197`) are fast under their old claims. Only the several-run parts are in review: LTB-1128, LTB-1190, LTB-1191, LTB-1193, LTB-1194 and LTB-0091. Each review marker states its run count. The profile narrowings are accepted by decision (2026-12-02). |
| F3-2 | fixed | `test-fold-context.R:834,845-852` counts `ledgr_projection_feature_name_state`: 1 per run, 2 per two-candidate sweep. |
| F3-3 | fixed | `test-history-integrated-proof.R` is deleted. `LCL-0401:narrowed>LCL-0031` is accepted by decision. |
| F3-4 | fixed | The scopes of LCL-0262, LCL-0296, LCL-0521 and LCL-1183 now state what their blocks assert. LTB-0531 restores the opening and cost refusals, the schedule counters and the pre-attached-schedule refusal (`:1202-1281`). The remaining clauses are recorded narrowings, accepted by decision. |
| F3-5 | fixed | Fact clocks and corrections now declare `contract-snapshot-point-in-time-facts`. The knowledge-time refusal declares `-provider-and-timing`, substrate and counts declare `contract-execution-fold-core`, workers declare `-event-staging` (its text covers staged history) and the carry chain declares `-walk-forward-folds`. The history reads stay on `contract-context-pulse-data`, whose text defines `ledgr_history_frame()`. Residual: see F3-N4. |
| F3-6 | fixed | `:186` is merged into LTB-1159 (`:726-774`). LTB-0104 is merged into LTB-0100. The stops on LTB-0084 and LTB-0091 now give the profile reason, and that reason holds under decision 4. |
| F3-7 | fixed | LTB-0334 and LTB-0301 (`test-fold-preparation.R:1374-1466`) are reduced and keep the history-identity refusals. The lost clauses are recorded narrowings, accepted. |
| F3-8 | fixed | The print-layout assertions are removed from LTB-0094. |
| F3-9 | partly fixed | The dead variables, the singleton loop and the duplicate capture runner are gone. Two duplicate helpers remain or are new; see F3-N1. |
| F3-10 | fixed, one stale cell | See F3-N2. |
| F3-11 | fixed | Workstream identifiers and run IDs are renamed, and the live-buffer reason comment is restored (`:522`). Residuals: see F3-N3. |
| F3-12 | fixed | The header points to `test-context-strict-features.R`, which exists. The kinds are corrected. |
| F3-13 | fixed, residual | The block builds the config with `ledgr_config`, not the walk-forward builder. Residual: see F3-N5. |
| F3-14 | fixed | The scopes of LCL-1189, LCL-1146 and LCL-1147 match their blocks. LCL-0295 covers the history-identity refusals. |
| F3-15 | fixed | The report records the losses. |
| F3-16 | stopped; the reason holds | The round-2 target (10 s) is unmet: 11.23 s. No assertion was dropped and nothing was moved to review in round 2. The cut is the maintainer's to make. |

Round-2 checks:
- The inputs got smaller: LTB-0264 uses two bars and LTB-1163 two pulses. Each still covers the prefix/completion and per-pulse preparation cases.
- The shared inspection snapshot is shared only inside LTB-0094, so a failure cannot leak into another block.
- No oracle changed, no case was dropped, no block moved to review, and no new narrowing was added.

## New findings

**F3-N1 (minor).** Duplicate helper definitions remain.
- `strict_history_axis`, `strict_history_substrate`, `strict_feature_values` and `strict_bars_feature_values` (F3 section of `helper-shared-fixtures.R:867` onward) copy `indicator_history_*` and `indicator_*feature_values` in `helper-indicator-history.R`. The only difference is the snapshot-hash string "strict" vs "ws43". Both sets are called.
- `ledgr_sweep_test_bars` (`test-fold-context.R:311`) is identical to `ledgr_test_sweep_bars` (`helper-shared-fixtures.R:783`).

The integration rename dropped F3's history-fixture copies, but not these. Fix: call `indicator_history_substrate`, `indicator_feature_values` and `ledgr_test_sweep_bars`, and delete the copies.

**F3-N2 (minor).** `ledger/F3.csv`, row `test-history-substrate.R:2135` (LCL-0325 narrowed into LCL-0327). The `assertion` cell still says "equal frozen compilers over 24 rounds per shape". The block now compares status counts with the canonical counts, as the row's own note says. Fix: describe the canonical-count assertion.

**F3-N3 (minor).** Form residuals.
- **Rename artifact.** `context_context_has_data_frame` (`test-fold-context.R:256`) is a rename leftover with "context" doubled.
- **Review reason that is not a reason.** The marker reason on LTB-0305 (`test-history-continuity.R:7`) describes what the block checks, not why it is in review. The block is a cheap literal fold-date oracle with no run; the disposition gives it as 0.13 s. The reason on LTB-0288 (`test-fold-preparation.R:657`), "Prepares a fact-bearing snapshot", is false: the block builds no snapshot. It is a direct provider and segment unit check.
- **Fix.** Fix the name, and either state the real reason or put the fast profile to the maintainer. LTB-0305's claim, LCL-0299, promises review.

**F3-N4 (minor).** LTB-0531 / LCL-0521 (`test-fold-context.R:1197`) declares `contract-availability-disclosure`. The claim's first clause, explicit opening and cost and the evidenced zero-cash book, is stated at `contracts.md:696` under `contract-execution-decision-and-fill-contexts`. The F3 response itself cites that line. That anchor appears in the file header, but no block declares it. Fix: split the construction refusals into a block that declares `contract-execution-decision-and-fill-contexts`, or name the straddle for the maintainer.

**F3-N5 (minor).** `test-current-records.R:8-19` (`context_config`) copies `ledgr_run`'s `ledgr_config()` argument list (`R/backtest.R:199-232`) by hand. LTB-0287 and LTB-1106 therefore check the test's copy of the run path. If `ledgr_run` stopped passing `history_policy`, opening or price basis to `ledgr_config()`, these blocks would no longer notice. The old blocks, which read `ledgr_run(...)$config`, would have. Fix: name this as a scope note in the report (the disposition allowed building the configs without runs), or read the config from one shared cheap run.

## Verification run

Debug off, installed `cut29-lib`, `testthat::test_file`, one process. All seven files pass with no failures, errors or skips:

| File | Blocks | Seconds |
| --- | ---: | ---: |
| `test-current-records.R` | 3 | 3.6 |
| `test-pulse-context-accessors.R` | 7 | 4.6 |
| `test-strategy-context-entrances.R` | 11 | 2.3 |
| `test-history-continuity.R` | 1 | 0.3 |
| `test-strategy-private-context.R` | 1 | 7.1 |
| `test-fold-context.R` | 36 | 68.2 |
| `test-fold-preparation.R` | 31 | 200.8 |

These are whole-file times on a shared host. The integrator's suite-wide helper rename (`b4d4a680`) did not break F3's files.

The `strict-source-public_ttr` auto-checkpoint notice in LTB-0074 was already in the old block (an unclosed run inside a capture). It is not new.
