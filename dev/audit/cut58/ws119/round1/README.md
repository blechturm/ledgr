# Cut 58 WS119 correction round 1

Answers findings F1 and F2 of
[ws119_close_review.md](../../../../../inst/design/ledgr_v0_2_3_spec_packet/ws119_close_review.md)
(CHANGES_REQUIRED). F3 and F4 belong to the orchestrator. No metric,
eligibility, terminal-status or selection change: only the comparison's
score classification and its print change.

Tree: `cut58/integration` after `bfe10c00`, installed into
`E:/ledgr-tmp/c58/int/lib` with `E:/ledgr-tmp/c58/tools/install_tree.R`
after the last `R/` edit. Base `E:/ledgr-tmp/c58/base-lib`. Scratch under
`E:/ledgr-tmp/c58/int/round1-work/`. Windows, R 4.6.1.

## F1: a recorded held-out scoring error is `failed`, never `withheld`

`ledgr_walk_forward_score_state()` takes the scoring error every evaluation
already records (`error_class` or `error_msg`, written by
`ledgr_walk_forward_test_score_wide()` when metric production throws or final
equity is unusable, and by sweep failure rows) and classes an absent value
with a recorded error `failed`, whatever its status. The vocabulary already
had the state; no state was added. The rule is role-independent (training
and test), applies live and reopened (both build the comparison from the
same evaluation rows), and `withheld` is set in one place only, which the
rule now overrides. The print's counts follow the states. Training failure
rows are already `FAILED`, so today the rule changes only incomplete test
evaluations whose metric production failed. Contract (candidate comparison
bullet) and help state the rule.

Witnesses (`tests/testthat/test-walk-forward-fold-lifecycle.R`):

- "a recorded held-out scoring error is a failed score, never withheld, live
  and reopened": the terminal-settlement fixture with metric production
  failing after the terminal check of the INCOMPLETE test run (the review's
  plant). Status stays PARTIAL/INCOMPLETE and the error is recorded; live and
  reopened the selected row reads `failed`, the print says
  `# Test scores: 1 failed, 1 observed.` and never `withheld`.
- The genuine-withholding control (same fixture, unmodified) now also
  asserts no recorded error and `# Test scores: 1 observed, 1 withheld.`;
  the reopened comparison equals the live one, as before.

## F2: the comparison first screen states material valuation warnings

`print.ledgr_candidate_comparison()` counts, over every row it receives,
the done training and done test evaluations that froze a holding or used an
assumed terminal outcome, from the flags each row carries, and states them
above the table in the walk-forward print's wording
(`ledgr_selection_count_lines()`, which gained a `columns` prefix so the
pointer names `train_`/`test_` columns). No new read.

Witness (same topic file, the comparison-states test on
`comparison_states_book()`): live and reopened, a filtered view (CCC and
boom in fold 2) and a three-row truncated view of all 18 rows each state
`Of the done train evaluations, 0 froze a holding and 1 used an assumed
terminal outcome; see train_valuation_state and
train_assumed_terminal_outcomes.` within the first 20 lines at 80 columns;
the expected sentence is built from the returned flags and matches the
walk-forward print's counts; a view without CCC states none.

## Gallery checker

`../gallery_replay.R` no longer passes absent warnings and no longer counts
"selected" as status or the criterion as outcome. An expect pass reruns
`capture.R` (unchanged) in its own folder with `show_case()` wrapped so each
first-screen case records the status, outcome and material warnings derived
from the value it returned (`ws119_expect_case()`; the comparison supplement
records them too); its displays must equal the plain capture's. The gate
(`ws119_first_screen()`) requires each expected text, matched whole and
whitespace-normalised, to end by line 20, and no valuation warning the
values do not carry.

## Planted faults ([fault-check.csv](fault-check.csv))

`fault_check.R <tree> <scratch> fault-check.csv <gallery work>`, modelled on
`../fixes_fault_check.R`. All 13 rows as intended:

| Fault | Witness | Result |
| --- | --- | --- |
| score-error-not-failed (rule removed) | topic file | red, 6 failures |
| every-absence-an-error (genuine withholding lost) | topic file | red, 9 |
| warning-not-printed | topic file | red, 4 |
| warning-from-visible-rows (counts only displayed rows) | topic file | red, 2 |
| warning-unprefixed-columns | topic file | red, 4 |
| expected warning not printed; train or test tally differs; unexpected valuation warning; warning below line 20; refusal count 1 inside 16 | gallery gate | FAIL each |
| controls (comparison-live, quick unchanged) | gallery gate | PASS |

## Harness reruns (installed candidate)

| Harness | Command | Result |
| --- | --- | --- |
| score_states.R | `<base> <cand> round1 <work>` | 50 checks: 0 NEW, 0 PRE-EXISTING, 6 recorded, as in the final round ([csv](score-states.csv), [prints](score-states-prints.txt)) |
| revision60.R | `<cand> round1 <work>` | 48 checks, 0 FAIL, 2 INFO, as in the final round ([csv](revision60.csv), [prints](revision60-prints.txt)) |
| gallery_replay.R | `<base> <cand> round1 <work> --previous=<final candidate capture>`, then `compare <work> round1 <dry-run candidate capture>` | Against the final-round capture no display changed (empty changed-since table). Against the base: 143 of 364 case-widths changed, 0 unexplained, owners as in the final round. First screen with value-derived expectations: candidate 29 of 29 PASS; base 2 of 26 (sweep, review) ([first screen](gallery-first-screen.csv), [dispositions](gallery-dispositions.csv)) |

The gallery fixtures carry no valuation flags and no scoring error, so the
gallery first screens expect no valuation warning; the topic witnesses above
cover both cases.

## Tests

Debug on, through `E:/ledgr-tmp/c58/tools/run_suite.R`:

- `walk-forward-fold-lifecycle`: 465 tests, 0 failed
  (`E:/ledgr-tmp/c58/int/logs/suite-20261228-134327-walk_forward_fold_lifecycle.log`).
- After installing: `event-staging-and-parallel-sweeps`,
  `strategy-reproducibility`, `native-selection`: 1853 tests, 0 failed, 1
  expected installed-parent skip
  (`E:/ledgr-tmp/c58/int/logs/suite-20261228-135826-*.log`).

No whole suite, R CMD build/check or pkgdown (brief).
