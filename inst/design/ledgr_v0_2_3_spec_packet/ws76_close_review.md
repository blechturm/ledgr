# Workstream 76 close review (Cut 46, LDG-3339)

Date: 2026-12-20
Mode: Type 1
Reviewer: Codex (GPT-6), independent clean-context session, not the implementer
Reviewed commit: 2cbcfadcded2a030c52f2f4d75b390ee99dc7404
Base: 85fbbd32
Brief: drafted by Claude; the brief says the maintainer has not read it.
Under inst/design/rfc_cycle.md:356, this review remains provisional until
the maintainer reads brief and response together and accepts the framing.

Verdict: CHANGES_REQUIRED

Two product defects remain at the changed entry check, plus one missing
regression assertion. None requires changing the accepted design. The timing
record has not run and was not reviewed; only its registered protocol was
reviewed. This verdict judges everything else and does not close decision
(7)'s pending obligation.

## Findings

### F1 - medium; blocks: yes

Book-construction errors escape instead of the required mismatch refusal.

Evidence: R/config-validate.R:251; R/backtest-config.R:477;
R/lot-accounting.R:844; R/lot-accounting.R:1048;
inst/design/ledgr_v0_2_3_spec_packet/tickets.yml:9546;
inst/design/contracts.md:502 (contract-execution-walk-forward-folds).

A positive, finite carried lot can overflow the book's cost-basis arithmetic
before the comparison returns FALSE. Reproducer: opening position AAA = 1,
one carried AAA lot with qty = 1e308 and price = 10. Another reproducer uses
qty = 2 and price = 1e308. Both normalize successfully and plainly disagree
with the position. On both debug modes, the base refuses ledgr_run() with
ledgr_invalid_config and the existing sum-to-positions message; the candidate
instead raises ledgr_lot_state_invariant, "Invalid applied lot rows." Neither
overflow case writes a run row. These are configuration mismatches, before
the accounting boundary; the existing LR-22 opening-overflow refusal inside
the unchanged kernel need not change.

Change: contain a failed book construction in this check and take the
existing invalid-config refusal. Extend the existing carried-opening topic
block with the two finite overflow mismatches, asserting class, message and
no run row. One concrete replacement for the exact assignment, also resolving
F2, is:

```r
    exact <- !anyDuplicated(names(opening_positions)) &&
      setequal(lot_ids, names(opening_positions)) &&
      tryCatch(
        all(ledgr_lot_book_from_opening(lot_ids, lots = carried$lots)$net_by_inst ==
              as.numeric(opening_positions[lot_ids])),
        error = function(e) FALSE
      )
```

Retain the existing subsequent abort, normalization and NULL-lot branch.

### F2 - high; blocks: yes

Duplicate opening-position names now bypass comparison of a supplied value.

Evidence: R/config-validate.R:15; R/config-validate.R:250;
R/config-validate.R:252; R/backtest-config.R:408;
R/backtest-runner.R:557;
inst/design/ledgr_v0_2_3_spec_packet/tickets.yml:9540.

setequal() ignores duplicates, and opening_positions[lot_ids] selects only
the first value for each name. A configuration with positions
c(AAA = .5, AAA = .75) and one AAA lot of .5 is therefore accepted by the
candidate's validator and run preparation; the base rejects it. The runner's
named assignment installs .75 while the lot book contains .5.

This also reaches ledgr_run(): start with a normal ledgr_opening(1000,
positions = c(AAA = .5), cost_basis = c(AAA = 10)), replace its positions
with c(AAA = .5, AAA = .75), give its basis the same duplicate names, and
attach the .5 carried lot. On both debug modes, the base refuses before
writing a run; the candidate writes the run and later raises
ledgr_diagnostic_corrupt for its anchor evidence. Although the public opening
constructor rejects duplicate names (R/experiment.R:87), the changed external
configuration boundary also reads supplied objects and decoded stored
configurations. It previously refused this case and must not newly admit it.

Change: reject duplicate nonzero opening-position names before indexing, as
in F1's replacement, with the existing class and message. Add this case to
the existing refusal block and retain its no-run-row assertion. Do not
silently deduplicate or aggregate the positions.

### F3 - medium; blocks: yes

The three-lot JSON witness checks preservation but never checks acceptance
of the decoded configuration.

Evidence: tests/testthat/test-walk-forward-fold-lifecycle.R:172;
tests/testthat/test-walk-forward-fold-lifecycle.R:174;
inst/design/ledgr_v0_2_3_spec_packet/tickets.yml:9588;
inst/design/ledgr_v0_2_3_spec_packet/tickets.yml:20397;
dev/bench/v0_2_3_cut46_carried_opening/README.md:69.

The test accepts the in-memory opening, reads config_json, unlists the
decoded quantities, and compares their values. It never submits that
decoded configuration to validation or reopen. A validator regression that
rejects the decoded list representation would pass these assertions.
Decision (5)(iii) explicitly requires acceptance after that round trip.
My separate run-and-reopen probe succeeds on both builds in both debug
modes, so this is a missing durable witness, not a current reader defect.

Replace the opening assignment at line 174 with:

```r
  round_tripped <- ledgr:::ledgr_json_read_config(stored)
  expect_true(ledgr:::validate_ledgr_config(round_tripped))
  opening <- round_tripped$opening
```

Keep the following independent literal assertions. An actual successful
ledgr_run_open() of this three-lot run is also a suitable replacement.

## Seven-shape walk

The shape names below reproduce the seven headings in
inst/design/manual/optimization_coding_style.qmd:94. Scope includes the
changed check, normalization, opening-book import, block application, the
general opening kernel and construction validation, in both debug modes.

1. **One-row frame per element, bound at the end.** Absent: the check and importer use vectors and typed lists, and applied columns are allocated once, not as row frames (R/lot-accounting.R:1071).
2. **Full-table subset inside a loop over ids.** Absent: import matches IDs once; block ranges and lot segments are indexed, and live slots are gathered by rep.int()/sequence(), not frame filters (R/lot-accounting.R:350; R/lot-accounting.R:203; R/lot-accounting.R:1082).
3. **Per-element parsing or formatting where a vectorised call exists.** Absent: carried fields are coerced whole-column and the lot import uses whole-vector conversions; no timestamp parse or format occurs in the called lot path (R/backtest-config.R:465; R/lot-accounting.R:336).
4. **Per-row JSON on repetitive strings.** Absent: this check and the reduction do no JSON work; existing reader decoding precedes configuration validation (R/run-store.R:1190).
5. **Work computed and discarded, or recomputed on every call.** Present: the check reads only net_by_inst from a fully built and validated book; slot, basis and applied-row work is discarded, and the runner builds the book again (R/config-validate.R:251; R/lot-accounting.R:358; R/lot-accounting.R:365; R/backtest-runner.R:545). Reusing the canonical builder avoids a second arithmetic oracle, but this is additional cold entry/reader work, not an optimization; timing remains unmeasured, and its extra basis arithmetic causes F1.
6. **Quadratic validators.** No pairwise validator: names and alignment are vectorized; construction validates via FIFO depth, vectorized across instruments (R/lot-accounting.R:122). Existing block and scalar event-order loops grow with opening lots (R/lot-accounting.R:1080; R/lot-accounting.R:894); their reason is the mandated successive-double FIFO and event-order arithmetic. They are newly called by this check but unchanged, and are not claimed to be a constant-time or grouped-sum reduction.
7. **Scalar writes into an environment-held vector.** Absent: book and applied columns are function-local list/vector storage with copy-on-modify, with indexed writes and amortized segment growth; no environment-held scale-growing vector is subassigned (R/lot-accounting.R:1008; R/lot-accounting.R:1082; R/lot-accounting.R:1093). This does not claim that every local write avoids copying.

## What I found clean

- The cause is real. The runner builds its lot book from carried lots at
  R/backtest-runner.R:545 and installs configured positions separately at
  :557. The whole close requires abs(net) == quantity at
  R/lot-accounting.R:762; the base validator used sum() and all.equal() at
  tolerance 1e-12. Its acceptance of a two-ulp mismatch exceeds the dust
  cleanup allowance. The reproduced sale leaves the documented short lot.
- Apart from F1 and F2, the new discriminator implements decision (2):
  nonzero positions are selected first (R/config-validate.R:177), carried
  input is normalized, both name directions are checked, and numeric values
  are compared without names or tolerance. The builder preserves FIFO input
  order through consecutive blocks and successive additions
  (R/lot-accounting.R:317; :847; :1068). Three lots .1, .2, .3 therefore
  accept literal 0.6000000000000001 and refuse literal 0.6. Zero positions
  need no lots; normalized empty input and NULL lots retain position-based
  construction (R/backtest-config.R:466; R/lot-accounting.R:342).
- An extra lot outside the universe, an empty lot ID, and a negative opening
  against positive lots refuse with the existing configuration message.
  The name guard prevents a foreign axis reaching the builder. A tiny
  negative mismatch accepted by the base tolerance now refuses, as the exact
  rule requires. Permuted matched instrument order accepts. These probes ran
  in both debug modes on both builds.
- Ordinary mismatches refuse in ledgr_config() before run registration or
  store creation by the runner (R/backtest-config.R:346; R/backtest.R:199;
  R/backtest.R:234; R/backtest-runner.R:335). Existing tests and runner rows
  confirm zero run rows. Both reader wrappers remain intact: reopened runs
  report ledgr_invalid_run with the validation refusal as parent
  (R/run-store.R:1190); linked walk-forward inspection reports
  ledgr_walk_forward_invalid_session with that parent
  (R/walk-forward-inspection.R:519). No compatibility reader was added.
- The complete diff changes only R/config-validate.R under R/. The lot
  kernel, whole close, dust bound, disposition, runner, walk-forward and
  identity/storage representations are unchanged. Existing tests and frozen
  fixtures are unchanged; three blocks are added to the two topic files.
- Own-producer carry has one builder, ledgr_walk_forward_carried_opening().
  It replays the ledger with the canonical kernel, reads lot-derived
  positions, and gathers each held instrument's live lots in FIFO order
  (R/walk-forward.R:1283; R/accounting-replay.R:553;
  R/walk-forward.R:1331). The held-ID filter drops tiny positions and their
  lots together; the empty branch supplies NULL lots; short holdings already
  refuse (R/walk-forward.R:1302; :1318). Boundary fills, dispositions and
  untouched openings reach this same builder; pending and frozen fields do
  not change quantities. No own-producer mismatch or Type 2 concern was
  found. All three measured histories and the two-window session reproduce.
- The fractional-delisting witness checks independent zero PnL arithmetic,
  exact quantity/position and cash relations, final zero value and no live
  lot (tests/testthat/test-valuation-and-terminal-outcomes.R:314). The
  hand-over witness uses Reduce(), not the candidate's lot reduction, and
  checks the held position and the later whole disposition
  (tests/testthat/test-walk-forward-fold-lifecycle.R:101). A nonexact
  hand-over fails its exact relation or run admission. The refusal witness
  demonstrably fails on the base. The original pre-Cut-44 delisting failure
  is evidenced in cut_review_46.md:249; I did not rerun an unavailable
  pre-Cut-44 build. F3 is the gap in the new witnesses.
- All four committed case files have 18 rows; debug off equals debug on
  within each build. Independent debug-on reruns equal their committed
  files exactly. The base's ticket delisting is whole, its hand-overs are
  exact, its one-ulp and 0.6 openings are admitted, and its two-ulp cases
  reproduce the delisting refusal and tiny short lot. The candidate changes
  only the five quantity-mismatch case rows, each to the specified early
  refusal; other rows agree. The README says the base record preceded the
  product edit; Git commits the record and product together, so Git alone
  does not independently establish that within-session chronology.
- Decision (7) and round 2 R1 are registered correctly in the four protocol
  files. matrix.csv has two cells, eight pairs each; protocol.R produces
  32 slots with no protocol problem. The three-lot opening, 50 instruments,
  500 weekdays, cash, zero cost, seed and hold strategy are fixed identically.
  Snapshot sealing and experiment construction precede both clocks; run
  timing includes the complete call; reopen timing first creates a DONE
  run and closes its handle, then reopens with the existing snapshot handle;
  returned handles close after their clocks (workloads.R:40, :44, :49, :54,
  within dev/bench/timing/protocols/cut46-carried-opening-1/). Base and final
  candidate identification and host requirements are delegated to the shared
  harness as registered. The large threshold sentinels are disclosed as
  validity checks, not a performance claim. No window was run.
- The new contract sentence implements decision (6), subject to fixing F1
  and F2. NEWS.md:159 describes the combined Cut 44 and Cut 46 behavior
  correctly; it sits under the existing Other changes section rather than
  a separate fixes heading, as the ticket evidence states. The macro-plan
  entry correctly attributes the original witness repair to Cut 44
  (inst/design/ledgr_v0_2_3_spec_packet/macro_plan.md:2329), and the packet
  README correctly leaves Cut 46 in implementation (:27).

## What I ran and verification counts

All R commands used the prescribed R 4.6.1 Rscript executable and literal
arguments, with debug set before package load. Supplied libraries were
read-only. No installation, load_all(), package check, timing workload,
private-data access, commit, push or branch change occurred.

| Execution | Debug | Result |
| --- | --- | --- |
| run_topics.R, candidate, both touched topic files | 0 and 1 | Each: valuation 212 expectations, lifecycle 172; total 384, zero failures, errors or skips |
| run_topics.R, base, both touched topic files | 0 and 1 | Each: valuation 212 clean; lifecycle 160 counted expectations, 2 failures and 1 error; total 372, zero skips; the refusal block stops at the two-ulp delisting error |
| run_cases.R, base and candidate | 1 | 18 cases per build; all rows equal the corresponding committed record |
| ws76_review_probe.R, base and candidate | 0 and 1 | Ten direct validation cases, run preparation, duplicate public run, two overflow public runs, successful exact-three-lot run/reopen; results reproduce F1/F2 in both modes |
| Protocol parser and slot-plan construction only | both builds/modes | 0 protocol problems, 2 cells, 32 planned slots; no timed operation executed |

Probe outputs are in scratch directories ws76-review-proof-base-85fbbd32-d0,
ws76-review-proof-base-85fbbd32-d1, ws76-review-proof-cand-a-d0 and
ws76-review-proof-cand-a-d1 (probe.txt). Case reruns are in
ws76-review-cases-base-85fbbd32-d1 and ws76-review-cases-cand-a-d1.
Initial exploratory probe outputs are separate; the proof directories use
the corrected final probe. R emitted locale-setting startup warnings.
The expected base test failures generated testthat problem artifacts; these
were moved intact to scratch basenames ws76-review-topic-problems and
ws76-review-testthat-problems.rds. No deletion was performed.

I independently counted the success markers on all 77 topic lines in each
supplied suite log: 8,734 dots in suite-cand-a-d1-c.log and 8,734 in
suite-cand-a-d0-c.log, with no failure/error/skip marker. Their summaries at
line 80 agree; each child exits 0 at line 81. I did not rerun the whole suite.
debugcmp-c.log:1 reports identical debug results for 12 workloads and 57
outputs, with child status 0 at :2. That log contains no per-workload/output
listing, so those two cardinalities are reported, not independently
recountable from the log. The lint-a findings.csv has only its header
(0 finding rows), its summary.csv has 0 data rows, and metadata.csv:9 records
232 source files with mode blocking at :7. No lint or debug-comparison rerun
was needed to identify the defects above.

Read-only Git inspection verified HEAD and the complete requested diff;
diff --check passes. Initial ownership checks required explicit git-dir and
work-tree arguments, without a Git configuration edit. Final status and an
ASCII check verify that this report is the only worktree addition.
