# WS52 / LDG-3297: review round 1 fixes

You are the author of one bundle of ledgr's fold-core test rebuild (an R backtesting package).
All six bundles are merged; a cross-reviewer has reviewed yours. You now apply that review.
Every rule of `dev/test_cut/ws52/BRIEF.md` still binds: the product is frozen, the three layers,
the claim form, the budgets, the worktree rules. Read it again first.

Your worktree holds the merged state of all six bundles at the integrator's head. Edit only
your own bundle's files (its topic files, its claims, its pin selections and fixtures, its
mapping and preview rows, its report and its helper section) unless a rule below names
another file.

## Inputs

- Your review: `dev/test_cut/ws52/reviews/<X>-review-1.md`. Apply every finding.
- The integrator's decisions below. They override any finding they conflict with.

## Integrator decisions (binding)

1. **Refusal messages are recorded from the pin** (maintainer decision, 2026-11-30). For every
   negative block whose literal message is not in contracts.md or already in a pin record:
   - Write `dev/test_cut/pin_refusals/<topic>.R` defining `cases`, a named list of functions of
     no arguments. Each builds its own input (temporary files under `tempdir()`, with the
     pin's public API or `ledgr:::` internals that exist in the pin) and makes the call that
     refuses. The pin's source is at `C:/Users/maxth/ledgr-wt/pin-src-7f65733f`; read it to see
     which API exists there, never to copy a message.
   - Record them on the installed pin engine (from a directory outside the worktree):
     `Rscript --vanilla <worktree>/dev/test_cut/pin_refusals/capture.R --pin-lib=C:/Users/maxth/ledgr-wt/pin-lib-7f65733f --repo=<worktree> --topic=<topic> --out=C:/Users/maxth/ledgr-wt/pin-outcomes-7f65733f-refusals`
     It writes `<topic>.digest.csv` beside your case file. Rerun it after any case change.
   - Add `write(pin_refusals("<topic>"), "refusals.csv")` to `tools/pin-reference/<topic>.R`
     and run the extractor with `--refusals=C:/Users/maxth/ledgr-wt/pin-outcomes-7f65733f-refusals`
     (plus `--pin`, `--fifo`, `--topic`).
   - In the test, `ledgr_test_expect_refusal("<fixtures dir>", "<id>", <the same call>)`
     asserts the class chain and the message exactly (see `helper-shared-fixtures.R`).
   - If the pin records `none` (the pin accepted the input: a refusal newer than the pin),
     assert the class only, say so in PROVENANCE, and keep the old block `retain`ed for its
     message. If the current product's class or message differs from the pin's record, do not
     edit the record or the test to pass: report it under "Decisions" with both texts; it is an
     accepted-difference question for the maintainer.
   - Messages copied from pin or product source are not allowed; replace them.
2. **One owner per reference scenario.** Each pin-anchored run gets exactly one invariant block
   (the shared checker, all rules) and one lookahead block (the shared lookahead checker), in
   the topic file of the bundle that owns the scenario. Other topics using the scenario do
   not repeat them. Owners: `costed_run` fold-accounting (F extends it); `surface_seeded` A
   (pulse-seeds); `tight_cash_run` C (carrier); `context_retained` B (context);
   `sizing_notice` F; every scenario a bundle builds in its own file belongs to that
   bundle. Each run your blocks compare with the pin, cached or not, must be checked by both
   checkers somewhere; a lookahead block runs a second time, so it goes to the `review`
   profile with that reason. A run that ends before a cutoff can be chosen, or a negative
   run, needs no lookahead; say why in a comment.
3. **Scenarios with their own input.** A reference scenario may now carry `bars`, `facts`,
   `snapshot_id` and `snapshot_args` instead of `fixture` (see `ledgr_test_scenario_input()`
   in the helper); the lookahead checker halves its bars and keeps its facts. Use it for
   facts-bearing pin workloads. Cached references must be self-contained; a scenario built
   from file helpers runs uncached through `ledgr_test_scenario_run()` or
   `ledgr_test_lookahead_violations(name, cutoff, def = <def>)`.
4. **A frozen table is extracted once**, in its owner topic's fixtures directory. Another topic
   reads it with `ledgr_test_frozen("<owner dir>", "<file>")`; do not extract a second copy.
5. **Duplicates to drop** (the kept block carries the claim; remap your mapping rows to it):
   - D: LTB-0751 (C's LTB-0705 replays all ten W4 cases) with `availability/affordability.csv`
     and its selection; LTB-0758 and LTB-0759 (C's LTB-0707 and LTB-0713); LTB-0760 moves to
     C as the `tight_cash_run` lookahead block (C writes it; D drops its copy); D's
     `tight_cash-*` and `s3_stop_refuse` frozen copies (read fold-carrier's if still needed).
     Remove the dropped claims from `tests/claims.yml`.
   - B: LTB-0651 and any block repeating A's `surface_seeded` reference or invariant
     (LCL-0650's feature-value assertions stay if they assert something A's blocks do not,
     reading A's frozen files); B's byte-identical copies of A's frozen files.
   - F: LTB-0854 (fold-accounting's LTB-0573/0574).
   - A: add the `surface_seeded` invariant and lookahead blocks if your file lacks them.
   - C: add the `tight_cash_run` lookahead block.
6. **Mapping rows that overclaim.** A row whose new block misses part of the old block's
   assertions becomes `retain` with the specific gap named, unless you add the missing
   assertion cheaply (fast profile, well under 0.2 s). Never mark a row replaced on the
   strength of a block executing, an ID resolving, or a destination another bundle owns
   without reading that destination's assertion.
7. **Disputes.** If you believe a finding is wrong, do not apply it; write why, with the
   evidence (a run, a file and line). The re-reviewer decides.

## Deliver

- The fixed files.
- Fault preview rerun (the brief's command, clean first) for every block you changed or
  added; update `dev/test_cut/ws52/preview/<topic>.csv`.
- `Rscript --vanilla tools/generate-claims-index.R` passes.
- Each topic file passes with `LEDGR_INTERNAL_DEBUG` 0 and 1.
- `dev/test_cut/ws52/reviews/<X>-response-1.md`: one line per finding ID: `fixed` (what
  changed, file:line), `retained` (mapping row and gap), or `disputed` (why, evidence). Then
  the new fast-profile time per topic file (debug 0 and 1), and "Decisions" for anything the
  maintainer must decide (pin record differs from the product; a gap with no cheap fix).

Don't commit. Scratch and fault outputs go only under `C:/Users/maxth/ledgr-wt/ws52-out/<x>/fix1`.
