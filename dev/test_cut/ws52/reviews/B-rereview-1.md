VERDICT: PASS

Re-reviewed at `cut29-review` commit 1a1d756c. Nothing in the worktree was changed.

## Round-1 findings

- B1 resolved. `test-fold-context.R:39-40` now calls the fold form (`axis_ok = ledgr_targets_axis_ok(axis)`, `axis_attr = list(names = axis)`), as `cut18_witness.R:315` does. In round 1 I probed `axis_ok = TRUE`: it returns `c(A=1, A=1)` with no error. With the fold form, a predicate that accepted duplicates would now fail `expect_s3_class` and both literal checks.
- B2 resolved. LCL-0664 and its declaration cite `contract-strategy-outputs`, and the header explains why the block is placed in this file.
- B3 resolved. Both rows are now fold-core retains with the gap named: `mapping/preparation.csv` `test-history-integration.R:287` (the P1/P2 probe and unchanged table counts) and `mapping/context.csv` `test-pulse-context-accessors.R:80` (exact LR-06 `buyable`).
- B4 resolved. `:405`, `test-flat-lazy-context.R:1` and `test-hold-owner.R:10` now read "convertible negative witness, deferred to in-place conversion". The other former no-pin-record reasons are split into convertible witnesses (28) and wider reference/refusal scopes (30). The samples I read are specific and true.
- B5 resolved. `test-fold-preparation.R:17-23`: `first$trend` is now forced for the first time after `second` binds `trend` and its column is edited.
- B6 resolved. `test-fold-context.R:54-55`: the caller's bars and positions now change before the first `hold()` and `close` read.
- B7 resolved. LTB-0650, LTB-0651 and LTB-0652, their claims and B's copies of A's frozen tables are gone; `fixtures/preparation/` holds only `refusals.csv`. A's LTB-0600 (`test-fold-pulse-seeds.R:68-82`, fast) compares the full intents, so the feature projection is carried there.
- B8 resolved. Context PROVENANCE, the `oracle_class` of LCL-0663 and LCL-0669 all describe full-rule coverage. The non-fill runs now go through the shared invariant (LTB-0669) and lookahead (LTB-0670) checkers with scenario-owned facts.
- B9 resolved. Both PROVENANCE files give repo-relative extractor commands.
- B10 resolved. LCL-0651 was removed with B7.
- B11 resolved. Ten pin-recorded refusals are in place: LTB-0654 and LTB-0655 (preparation, 7) and LTB-0671 (context, 3). Each case in `dev/test_cut/pin_refusals/{preparation,context}.R` builds the same input with the same call as its test. `ledgr_test_expect_refusal()` compares the full class chain and the message exactly. The anchors (feature-resolution, indicator-computation, pulse-data) match the contract text.

## New findings

BR1 (minor). `dev/test_cut/ws52/mapping/context.csv` row 5 (`test-flat-lazy-context.R:44`) is still a `not fold core` retain ("feature-map constructor validation"). The bundle's own fold-core block LTB-0654 (`test-fold-preparation.R:29-30`) now asserts the same input, `ledgr_feature_map(close = ledgr_ind_sma(2))`. It checks the exact class chain and the literal reserved-field message, which is stronger than the old class plus regex. Row 4 (`:1`) also says its unknown/retired-name refusals "still require their own oracle coverage", although LTB-0671 now supplies the pin literals (the old block asserts the class only). Consequence: LDG-3298 would keep row 5 as a redundant non-fold detector, on a reason the bundle itself contradicts. No detection is lost. Fix: map row 5 to LTB-0654, and in row 4 name LTB-0671 as covering the refusal part.

## Checked

- Both files pass with debug 0 and 1, with 0 skips (preparation: 3 blocks; context: 12 blocks).
- Fast-profile time, summed per block with `test_file`, debug 0 / debug 1:

  | File | Fast | Review |
  | --- | --- | --- |
  | preparation | 0.10 s / 0.13 s | none |
  | context | 0.25 s / 0.27 s | 14.5 s / 13.6 s |

  Review time roughly doubled since round 1 because LTB-0663 was split into reference, invariant and lookahead blocks, each executing fresh, as decision 2 requires.
- Re-extraction into a scratch directory (`--refusals` included) reproduces all 11 B frozen files byte-identical. The extractor verifies the case-file and RDS digests.
- Every pin-compared run B owns gets both checkers: `context_retained` (LTB-0661/0662) and both s4 cases (LTB-0669/0670), all in `review` with reasons. The cutoff (2020-01-06 16:00) is unchanged, and `lookahead_reach` replaces the old inline reach check.
- The preview was rerun under `ws52-out/b/fix1`. After B7, the feature faults (`feat_alias_swapped`, `feat_value_perturbed`) are credited by assertion to LTB-0660 (confirmed in the raw output). `targets_axis_check_skipped` goes to LTB-0664 and both owned missed faults go to LTB-0668/LTB-0663. The five clean combinations pass, and the controls get no credit.
- No regression: LTB-0660 and LTB-0664 to LTB-0668 are unchanged apart from the fixes, and no assertion was weakened. The two replaced rows (LTB-0666/0667) stand.
