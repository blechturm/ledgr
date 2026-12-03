# Bundle E: response to cross-review round 1

Files: `tests/testthat/test-fold-finalisation.R` (F), `tests/testthat/test-fold-corporate-actions.R` (CA),
`dev/test_cut/ws52/mapping/finalisation.csv` (MF), `mapping/corporate-actions.csv` (MC), `tests/claims.yml`.

## Findings

- **E1** fixed: MF row LTB-0198 (`test-run-continuity.R:20`) is now `retain`; its note names the gap (failure and
  interrupt during feature preparation, before fold entry; an exit guard installed too late passes LTB-0808/0809).
- **E2** fixed: MF row LTB-0207 (`test-run-continuity-ii.R:307`) is now `retain`; gap: empty CREATED and RUNNING
  rows and an empty prior ledger (LTB-0808 has only a FAILED attempt with opening events).
- **E3** fixed: MF row LTB-0162 (`test-terminal-outcomes.R:2`) is now `retain`; gap: the expired explicit lifetime
  last_mark and the stored policy identity (LTB-0800's last_mark is a current mark; config identity is not selected).
- **E4** fixed: MF row LTB-0170 (`test-terminal-outcomes.R:631`) is now `retain`; gap: two lifetime terminals on one
  pulse and the default haircut (LTB-0800 has separate pulses and a last_permissible default; LTB-0818 is
  scheduled acquisitions, in review).
- **E5** fixed: MF row LTB-0166 (`test-terminal-outcomes.R:308`) is now `retain`; gap: interrupt and restart during
  overlapping freezes. The false "resume half retired" reasoning is removed.
- **E6** fixed: MF row LTB-0206 (`test-run-continuity-ii.R:271`) is now `retain` (the named owner tests calendar
  time-of-day bounds, not sealed-date clamping, interior boundaries or range-bearing refusals).
- **E7** fixed: MF row LTB-0167 (`test-terminal-outcomes.R:367`) is now `retain` (LTB-0097 never observes a frozen
  holding the fold supplies; LTB-0807 checks only the increase refusal).
- **E8** fixed: MC row LTB-0356 (`test-fact-pipeline-followups.R:365`) is now `retain` (LTB-0284 has no
  corporate-action known-when-effective case).
- **E9** fixed (integrator decision 1): the seven literals now come from the pin's recorded refusals.
  `dev/test_cut/pin_refusals/finalisation.R` (8 cases) and `corporate-actions.R` (7 cases) build their own input
  and make the tests' calls; `capture.R` recorded them on `pin-lib-7f65733f` (all refused, no `none`); the
  extractor wrote `fixtures/finalisation/refusals.csv` and `fixtures/corporate-actions/refusals.csv`
  (`tools/pin-reference/finalisation.R:52-55`, `corporate-actions.R:36-41`). The tests call
  `ledgr_test_expect_refusal()` (class chain and message exactly): F LTB-0810 (reopen_missing_completion),
  LTB-0812 (six merge cases), LTB-0813 (commit_conflicting_duplicate), CA LTB-0823 (seven carried-instant cases).
  Separately, F LTB-0809's error attempt now asserts the message recorded in `conditions.csv`
  (`s5_restart_opening`/attempt1) instead of the class only. "Run interrupted before completion." stays: it is
  contracts.md's literal (contract-persistence-fold-evidence, Early exit). The current product matched every
  pin record; nothing goes to Decisions on this point.
- **E10** fixed: F LTB-0809 sets `opening_cash` and runs the shared checker on the rerun after the interrupt;
  LTB-0810 runs it on the INCOMPLETE run and on its repeat (opening cash 5000).
- **E11** fixed (integrator decision 3): every pin-compared run that returns a backtest now passes the shared
  lookahead checker through `ledgr_test_lookahead_violations(name, cutoff, def = <def>)` with the scenario's own
  bars, facts and snapshot arguments: F LTB-0824 (19 runs: every terminal, valuation, freeze, reconstruction
  input, the restart rerun after its failed attempt and the INCOMPLETE repeat after its first run) and CA
  LTB-0825 (17 runs, the carried opening included; the carried workload moved into `ca_workloads`). Each cutoff
  leaves a held position valued after it, so the reach rule holds; INCOMPLETE runs cut before their achieved
  end. Negative runs (FAILED before a backtest) are exempt, with the reason in a comment. Both blocks are in the
  review profile (each run runs twice more). New claims LCL-0824 and LCL-0825
  (contract-execution-decision-and-fill-contexts).
- **E12** fixed: F LTB-0810's repeat runs under `with_mocked_bindings()` that make `ledgr_store_append`,
  `ledgr_run_restart_nonterminal` and `ledgr_run_equity_prefix_commit` (every append, the restart's deletion and
  the equity commit) fail if called; the frozen comparisons stay. The result readers run after the mock scope
  (they append temporary tables).
- **E13** disputed in part, and sent to the maintainer (Decisions 1): the recorded case cannot be rebuilt on the
  current product. A probe (`C:/Users/maxth/ledgr-wt/ws52-out/e/fix1/probe_capacity.R`) runs the pin's
  `s4_life_capacity_p1` input as a one-candidate sweep with the handler's room lowered to k through
  `init_buffers()` (the pin's handler seam), with and without the fault (captures forced FALSE): at k = 2 and
  k = 3, fault or not, every case reaches the day-4 strategy (`ledgr_strategy_error`), never the pin's
  `ledgr_event_buffer_capacity_exceeded` at k = 2. The pin also lowered the loop's own fill limit
  (`lean_entry$capacity`); the current fold takes its limit and the capture room from `max_events <- max(1L,
  n_pulse * n)` (R/fold-loop.R:86-88, 188; R/fold-facts.R:62), a local with no seam, and a real run cannot
  exceed it with lifetime events alone (the recorded workload notes "No real run lowers the room"). The fault
  only drops the capacity reservation and the boundary advance (R/fold-loop.R:632, 687); in debug the stale
  boundary still validates later captured rows. So no recorded case can witness it without a new product seam.
- **E14** fixed: LCL-0821 now cites contract-snapshot-point-in-time-facts and covers the two clock refusals
  (LTB-0821); the overflow refusal is its own claim LCL-0826 / block LTB-0826
  (contract-execution-accounting-events, whose literal message it is). LCL-0815 and LCL-0817 cite
  contract-persistence-fold-evidence. Registry (`tests/claims.yml`), declarations and CA's header anchors changed
  together; `tools/generate-claims-index.R` accepts them.
- **E15** fixed: MF row LTB-0199 (`test-run-continuity.R:148`) no longer says "not fold core"; it keeps the
  unproven cap case as its retain reason.

Other changes the integrator decisions required:

- Decision 2: LTB-0814 no longer repeats the shared checker on s3_freeze_exit and s3_stop_refuse (LTB-0804
  owns them); it keeps it on s3_sizing_unpriced, which only it runs.
- Decision 4: LTB-0822 reads the compiled event-kind refusal from `fixtures/fold-entry/compiled-refusals.csv`
  (row `s5_compiled_event_kinds`/`stop_on_error`), its one extraction; my selection no longer writes
  `fixtures/corporate-actions/compiled-refusal.csv` (see Decisions 2).

Count: 14 fixed, 0 retained as a finding, 1 disputed in part (E13, its gap sent to the maintainer). The
mapping rows E1-E8 name are now `retain` rows (25 retained in finalisation, 22 in corporate actions).

## Checks

- Both files pass with `LEDGR_INTERNAL_DEBUG` 0 and 1 (all 16 and 12 blocks).
- Fault preview rerun, clean first, both whole files (`preview/finalisation.csv`, `preview/corporate-actions.csv`):
  clean passes in all four conditions; finalisation 25 of 27 and corporate actions 19 of 21 detected, the same
  sets as before. The new lookahead blocks detect 13 (LTB-0824) and 10 (LTB-0825) faults.
- `Rscript --vanilla tools/generate-claims-index.R` passes.

## Fast-profile time (fast blocks only, installed build; cold / warm second pass)

| File | debug 0 | debug 1 |
| --- | --- | --- |
| finalisation | 2.20 s / 1.22 s | 2.22 s / 1.21 s |
| corporate-actions | 2.19 s / 1.16 s | 2.14 s / 1.20 s |

Unchanged by this pass (every new block is in review). Review profile, measured while other bundles ran:
finalisation 81 s / 89 s (debug 0 / 1), the lookahead block 48-58 s of it; corporate actions 73 s / 82 s,
lookahead 46-53 s. The lookahead blocks run every reference run twice more, uncached, because the workloads use
file helpers and are not self-contained references.

## Decisions

1. **E13 gap.** `lifetime_capture_population_dropped` cannot be witnessed by a recorded case on the current
   product (evidence under E13). Options: (a) accept it as an owed gap, recorded here and in the report;
   (b) a module-level test calling `ledgr_facts_run_state()` on a lifetime-only execution and asserting the
   capture flag, which has no pin oracle; (c) a product seam lowering the fold's fill limit (product change,
   outside this cut).
2. **Stale fixture.** `fixtures/corporate-actions/compiled-refusal.csv` is no longer produced by my selection;
   I did not delete it (no deletions on this machine). LTB-0822 now checks a strict subset of fold-entry's
   `s5_compiled_event_kinds` block on the same record; drop it if one owner per refusal is wanted.
3. **Cross-bundle re-extraction (decision 4).** fold-carrier's selection extracts ledger projections of my
   workloads `s3_stop_refuse`, `s4_terminal_refuse`, `s4_dividend_mixed` and `s4_cash_overflow`, which my
   fixtures hold whole; one side should read the other's file. Not mine to edit.
4. **Digest and line endings.** `capture.R` and the extractor digest the case files as checked out; this
   worktree checks out CRLF (`core.autocrlf=true`, `* text=auto`), so I wrote my case files CRLF before
   capturing. A checkout with LF endings would fail every topic's case-file digest check.
5. No pin record differs from the current product: every recorded refusal matched class chain and message.

## E13 (round 2)

Fixed; the round-1 dispute is withdrawn. The re-reviewer is right: `ledgr_facts_run_state()`'s `max_events`
argument (R/fold-facts.R:62) is the capture budget, so no new product seam is needed. My round-1 probe lowered
only the handler's room, which this check never reads.

- New block `LTB-0827` / claim `LCL-0827` (contract-execution-event-staging, review profile: two one-candidate
  sweeps, 0.75 s warm, too slow for the fast lane) in `tests/testthat/test-fold-finalisation.R`, declaring
  `lifetime_capture_population_dropped`. It rebuilds the pin's `s4_life_capacity_p1_run` input (A held 10, its
  lifetime ending on session 4 with no corporate-action plan, B bought on sessions 1 and 2, the strategy failing
  if called on session 4). Under `with_mocked_bindings()` it lowers the capture budget (`max_events` of
  `ledgr_facts_run_state()`) and the handler's room to k, and runs it at k = 2 and at the k = 3 control.
- Oracle: the pin's recorded candidate rows (`candidate_id`, `status`, `error_class`, `error_msg`) of
  `s4_life_capacity_p1_run` and `s4_life_capacity_p1_ok_run`. They go through the verified extractor
  (`tools/pin-reference/finalisation.R` section 4, `fixtures/finalisation/life-capacity.csv`, PROVENANCE
  updated). Both `sweep` tables are IDENTICAL in `o1_final/check_d0.csv` and `check_d1.csv`. The values are:
  `ledgr_event_buffer_capacity_exceeded` with "Ledger event buffer exceeded the run's maximum event capacity."
  at k = 2, and the session-4 `ledgr_strategy_error` at k = 3. The comparison is exact on canonical text.
- Fault preview (`preview/finalisation.csv`), clean first, file `test-fold-finalisation.R`:
  - Clean runs pass, 17 blocks, at d0/b65536 (registered) and d1/b65536.
  - `lifetime_capture_population_dropped` fails LTB-0827 by assertion at d0/b65536 and at d1/b65536, with the
    site reached.
  - The other faults' rows are from the round-1 run, before LTB-0827 existed.
  - Finalisation now detects 26 of 27 faults.
- Mapping: the LTB-0162 retain row (the block where the missed fault was placed) names LTB-0827 as its
  detector. The report and claims are updated; `tools/generate-claims-index.R` passes.
- Decisions 1 above is withdrawn.
