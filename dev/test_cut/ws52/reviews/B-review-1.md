VERDICT: CHANGES_REQUIRED

Reviewed at `cut29-review` commit 28bb8300 (merged tree). Nothing in the worktree was changed.

## Defects

B1. `tests/testthat/test-fold-context.R:36` (LTB-0664). The block calls `ledgr_validate_strategy_targets(target, c("A","A"), allow_empty = TRUE)`, which is the package form. The pin records the fold form (`cut18_witness.R:315`: `axis_ok = ledgr_targets_axis_ok(axis), axis_attr = list(names = axis)`). Without `axis_ok`, the fast-path gate the title names never runs. Consequence: a fault that makes `ledgr_targets_axis_ok()` accept duplicates (for example, dropping `!anyDuplicated(ids)` at `R/strategy-contracts.R:142`) goes unseen. I probed this: called with `axis_ok = TRUE`, the validator silently returns `c(A = 1, A = 1)`. The fold form with the real predicate passes against the frozen class and message. Fix: call the fold form exactly as the pin did.

B2. `tests/claims.yml` LCL-0664 and `test-fold-context.R:31` cite `contract-execution-decision-and-fill-contexts`. That section says nothing about target names or a duplicated axis. The rule is `contract-strategy-outputs` ("missing, extra, duplicate ... targets fail with `ledgr_invalid_strategy_result`"), which is bundle F's topic. Fix: re-anchor the claim, and either move the block to the strategy-outputs file or leave a note in the header.

B3. `dev/test_cut/ws52/mapping/preparation.csv`, row `test-history-integration.R:287` (LTB-0302), is marked `not fold core`. The old block installs a fold probe and asserts that P1 and P2 fire while P3 to P5 stay silent, and that no run table changes. `contract-context-inspection` defines this: inspection "drives the shared fold core through P1 ... and P2 ... P3 through P5 never run". This is fold core. A second case is `mapping/context.csv` row `test-pulse-context-accessors.R:80` (LTB-0061). Its first assertion is the P2 `buyable` plane (an unpriced unrestricted member stays buyable; `contract-context-prepared-views`, LR-06), which is fold core. Only its rebalance assertion is helper scope. Consequence: LDG-3298 and run 2 would treat these as out of the fold-core proof, so a P3-P5-during-inspection fault, or a fault that makes the `buyable` plane depend on price, would have no fold-core owner. Fix: reclassify both as fold-core retains, each with its specific gap.

B4. Several `no pin record` retain reasons are not the real obstacle. Ownership, count and order witnesses need no pin record: decision (5) puts them in the negative layer, and LTB-0665 and LTB-0668 are such witnesses written by hand. Three examples:
- `test-position-facts-context.R:405`: "prepared once per run and candidate", with a literal 1/1/1 and 2/2/2 count oracle. This is a `contract-context-pulse-data` rule.
- `test-flat-lazy-context.R:1`: build-once and unforced enumeration through `build_counts`.
- `test-hold-owner.R:10`: a single owner called once.

Each could be carried cheaply as a negative witness. Consequence: the mapping sends LDG-3298 looking for pin records that will never exist, and the stated reason is untrue. Fix: rewrite these reasons as "convertible negative witness, deferred to in-place conversion", or convert them. Then re-scan the other 56 `no pin record` rows for the same pattern.

B5. `tests/testthat/test-fold-preparation.R:42-48` (LTB-0653). `first$trend` is forced (line 42) before the second context binds `trend` to another feature. The later `first$trend` assertion therefore re-reads a column that is already built (contract: "each requested column is built at most once in one view"). The only fresh read after the second binding is `first$return_2`, a concrete ID that bypasses the alias map. Consequence: an alias resolver shared between contexts, which corrupts only the earlier context's later alias reads, goes unseen. The title ("cannot change an earlier resolver") is not witnessed. Fix: read `first$trend` for the first time after building `second`. I probed this order; it passes on the clean build.

## Minor

B6 (minor). `test-fold-context.R:51-56` (LTB-0665). `bars` and `positions` are mutated only after `ctx$hold()` and `ctx$close` have forced them. A context that held a lazy reference to the caller's inputs would already be forced, so this witness cannot see that fault. Fix: mutate the inputs before the first read (probed; passes).

B7 (minor). LCL-0650 and LCL-0651 duplicate bundle A. `fixtures/preparation/surface-fills.csv` and `surface-equity.csv` are byte-identical to `fixtures/fold-pulse-seeds/surface-seeded-fills.csv` and `-equity.csv`. `feature-columns.csv` is a projection of A's full `surface-seeded-intents.csv`, which LTB-0600 already compares exactly in fast. LTB-0605 runs the same invariant checker on the same workload in fast. B's copies add no detection and cost about 1.7 s of review time. Placement also conflicts: A runs this TTR workload in fast, while B puts it in review, citing the claims runner's all-skipped refusal (`test-control-plane.R:664`), which applies equally to A. Fix: drop B's fills/equity comparison, the two frozen copies and LCL-0651. Keep the feature projection read from A's frozen intents (or declare LCL-0650 on A's block). The integrator should settle one placement for TTR references.

B8 (minor). Text left stale by the integration change. The last paragraph of `fixtures/context/PROVENANCE.md` says the lot rules do not apply and that only cash/fee rules run on the non-fill cases. The `oracle_class` of LCL-0663 in `claims.yml` says "with applicable shared cash and fee checks", and `reports/B.md` says the same. The block now runs the full checker (`test-fold-context.R:206`), with lot rules covering openings and dispositions. Fix: update all three texts.

B9 (minor). Both PROVENANCE files give a regeneration command that points at the author's worktree (`C:/Users/maxth/ledgr-wt/ws52-b/tools/...`). fold-accounting's PROVENANCE uses a repo-relative command. Fix: make it repo-relative.

B10 (minor). LCL-0651 is anchored to `contract-context-indicator-computation`, which has no cash, fee or lot rule. The block is the shared invariant on a run. Fix: anchor it to the topic's feature-resolution section (or drop it with B7).

B11 (minor, note). The rebuilt topics carry none of their central contracted refusals: `ledgr_unknown_context_field` for unknown and retired names, `ledgr_invalid_feature_map` for alias conflicts and reserved shadowing, and the indicator-declaration classes. Contracts.md gives these classes but no literal messages, and no pin record captures them, so the negative rule (class plus literal) cannot be met. The retained old blocks assert class only. This is a gap in the method, not an authoring error. It should be settled in LDG-3298: add the literal message to contracts.md, or accept class-only with a reason.

## Checked and sound

- Reference layer: all 11 frozen CSVs re-extracted with `tools/extract-pin-reference.R --out=<scratch>` from the pin come out byte-identical. No block computes an expected value with ledgr. Accepted differences for witness_surface_seeded, witness_retained_context, s4_moves_growth and s4_acq_fills touch only `runs` and `run_telemetry` (`o1_final/accepted.csv`), and the selected tables are IDENTICAL in `check_d0.csv`. `R3|helper_axis_invalid` has no row in `accepted_cut18.csv`. Selections are small: 42 KB in total, of which 4 KB duplicates bundle A (B7).
- Negative layer: the one refusal (LTB-0664) asserts the class vector and the pin's literal message. There are no class-only refusals in these files.
- Replaced rows: 2 of 2 read (`test-flat-lazy-context.R:52` to LTB-0666, `:64` to LTB-0667). Both new assertions are strictly stronger (exact named vectors instead of `is.na` and names only).
- Retain rows: all 97 reasons read. They are block-specific. Old blocks read against their reasons: 9 (`test-flat-lazy-context.R:1,44,96`, `test-position-facts-context.R:346,405`, `test-pulse-context-accessors.R:80`, `test-history-integration.R:287`, plus the two replaced rows). Findings are B3 and B4.
- Claims: 13 of 13. `promised_profile` matches the block profile for all 13. Scopes match except the anchors in B2 and B10 and the stale oracle text in B8.
- Fault preview: 39 conditions are plausible for the assertions read. LTB-0650's declared faults are confirmed in the raw outputs. Both owned missed faults are credited by assertion (LTB-0668 nets, LTB-0663 diagnostics). Every old-detected fault that the new files miss has a retain row.
- Form: titles are sentences, and there are no ticket, cut or bundle IDs in either test file. There are no dead helpers. The heavy blocks sit in review with reasons. The inline lookahead in LTB-0663 is justified by its in-block odd input.
- Measured with `testthat::test_file` on the installed build, summing per-block `real`:

  | File | Fast, debug 0 | Fast, debug 1 | Review, debug 0 | Review, debug 1 |
  | --- | ---: | ---: | ---: | ---: |
  | preparation | 0.01 s (1 block) | not run | 2.86 s | not run |
  | context | 0.24 s (5 blocks) | 0.21 s | 7.38 s | 7.44 s |

  All 13 blocks pass, with 0 skips.
