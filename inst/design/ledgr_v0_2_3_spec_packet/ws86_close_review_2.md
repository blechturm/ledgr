# Workstream 86 close review, round 2

Role: record, independent Type 1 review, 2026-12-22.
Reviewer: Claude CLI Fable 5.2, high effort, fresh read-only session.
Authority: Cut 52 intermediate delegation, subject to green review.

## Brief

Mode: Type 1 independent focused re-review for Cut 52 WS86 close. Codex drafted this brief at the maintainer's request under delegation. Review framing is provisional.
Can WS86 close after the corrections? Review the findings and count gap in inst/design/ledgr_v0_2_3_spec_packet/ws86_close_review_1.md and any regressions introduced in their resolution. Use AGENTS.md, tests/README.md, rfc_cycle.md Briefs, the Cut 52 measurement_amendment and ws86_timing_disposition in tickets.yml, WS86 and LDG-3376–3378. The maintainer deferred the formal timing and H1 gates to LDG-3385 without waiving the original failure.
Read the relevant current code and articles, tests and fixture provenance, and dev/bench/v0_2_3_cut52_helpers/README.md WS86, counts.R and both count CSVs. Installed product 36d210b8, evidence 531afc75, fixture correction 4d26fe83, first response 014c67b0, full rerun record ce3becc7. Verify the supported workflow, failure and contract for any remaining issue. No new design or repeat full review.
Give a concise PASS, CHANGES_REQUIRED or NEEDS_TYPE_2 with file:line evidence and verification limits. Read-only repository files and searches only. No shell, external services, delegation, edits or output files. Do not access .tmp/, .git/, local libraries, private H1 data or any path outside this repo.

## Independent response

**Verdict: PASS.** WS86 can close after the corrections. I found no remaining blocking issue and no regression from the corrections, so nothing needs Type 2. This is by reading only; I executed nothing and could not diff the commits.

## Round-1 findings

1. **Promotion help — resolved.**
   - `R/promotion-context.R:330-336` and `man/ledgr_promotion_context.Rd:28-34` now describe v4 only, matching the reader refusal at `R/promotion-context.R:397-407` and the parsed fields at `:431-439`.
   - `R/sweep.R:736-743` and `man/ledgr_promote.Rd:50-57` drop the obsolete saved-format case. The comparison described there matches `R/sweep.R:842-854`.
   - No `ledgr_promotion_v3` or "store 130" text remains in `R/`, `man/`, `vignettes/` or the tests.
2. **Leakage article — resolved.** `vignettes/leakage.qmd:219-223,260,287` now agree with each other and with the refusal at `R/strategy-bindings.R:152-155`. The render matches at `vignettes/leakage.md:260,288`.
3. **Self-contained claim — resolved.**
   - `vignettes/research-to-production.qmd:102-107` now states what the tier detects and points to a fresh-ID rerun. The render matches at `research-to-production.md:75-80`.
   - The steps it points to are taught at `vignettes/reproducibility.qmd:239-247`.
   - No strategy "self-contained" or "strongest identity" claim remains in tracked sources.
4. **Evidence committed — resolved.**
   - The session-start status is clean.
   - `ws86-activation/attempt-1/` is present with `status: complete` and both commit pins (`session.csv:11,20,23`).
   - `draws.R` exists and matches the README claims (`draws.R:44-46,57-64,68-76`).
   - LDG-3378 now cites the probe at 531afc75 (`tickets.yml:24489`).
5. **Full suite — recorded.** `README.md:676-700` and `tickets.yml:12936-12941` record 77 topics and 10,513 expectations with zero failures, errors, warnings or skips. The tree has 77 topic files.

## Count gap

- **Closed.** `counts-86.csv` covers all 14 operations, including the six paths round 1 found missing.
- **Table matches the CSVs.** Every count named in `README.md:651-664` agrees with `counts-base.csv` and `counts-86.csv`. For example, walk-forward goes from five preflights and two fingerprints to three checks (`counts-base.csv:431,434`; `counts-86.csv:565`).
- **Positive controls exist** at `counts.R:65-74` and `:76-78`.
- **Timings match the raw record.** I recomputed the save, select and walk medians from `raw.csv` and the `matrix.csv` batch sizes; all three match the table.
- **Storage arithmetic holds.** (13,144 − 6,440) / 8 = 838 (`README.md:669-671`).
- **Slower paths are carried, not offset.** Eight serial rows, two workers and save are the same three ratios above one. `README.md:673-674` routes them to LDG-3385, consistent with `tickets.yml:11248-11250,11257`.

## Regression check on the corrections

- **Schema fixture (4d26fe83).**
  - `PROVENANCE.md:15-36` names LDG-3377 as authority and a derivation from the frozen schema-130 files, not constructor output.
  - The three added columns match the DDL at `R/db-schema-current.R:109,141`: ordinals 5, 17 and 18, nullable only on `run_provenance`.
  - Summary counts are 35 + 2,496 + 441 + 54 = 3,026 (`schema-current-golden.csv:2-5`).
- **Format controls keep their invalid cases.**
  - `test-persistence-current-format.R:110-118,158-163` keeps sweep versions 6 and 7 refused and adds store 130 as "older".
  - `test-snapshot-open-and-trust.R:177-190` keeps old, future, malformed and bad-fingerprint cases.
  - `test-target-risk-transformation.R:100-122` keeps the invalid risk row, the promotion economics and the old-sweep refusal.
  - These follow the accepted version bump (`tickets.yml:11212-11215`; `R/experiment-store-schema.R:1-2`); nothing is weakened around a product defect.
- **Advisory teaching.** `vignettes/reproducibility.qmd:252-254` matches the constructor refusal at `R/experiment.R:338-344`. `R/strategy-preflight.R:21-22` matches its Rd at `man/ledgr_strategy_preflight.Rd:40-41`. I saw no new API or behaviour.

## Non-blocking, for the record

- **Suite run timing.** `README.md:692-694` says the last two corrected topics "were read after their edits and also passed separately". That reads as if the full run overlapped the edits. One sentence stating the tree state would settle it; LDG-3385 reruns the suite anyway.
- **Gained calls not in the table.** The same-ID path gains one stored-evidence read (`counts-86.csv:148` against `counts-base.csv:108`; `R/run-registration.R:88`). Smaller gains also appear only in the CSV: one config read on save, open, select, inspect and trust, and a signature call on construct and trust. The table omits these.
- **Uneven controls.** `counts.R:73` asserts promotion with `>=` and has no assertion for select; the CSV shows one call each.

## Unchanged and out of scope

The attempt-1 timing failure stands as recorded (`tickets.yml:11251-11261`). LDG-3385 owns it, the four other ratios above one, the final matrix and the H1 gate (`:24730-24737`). I make no speed or memory finding.

## Verification limits

- I ran no test, probe, render or roxygen. The suite totals, "baseline matched `counts-base.csv`", the stored-byte figures and the render check are the author's record.
- Without git access I could not confirm that 014c67b0 changed only roxygen comments in `R/`, nor diff the fixture against 2740df26. I checked the fixture against the DDL and its own counts only.
- I recomputed 3 of 12 timing rows and sampled the count table against the CSVs rather than every row.
- I did not re-review admission, identity or fold code beyond the sites cited; round 1's reading stands for those.
- The review framing is provisional (Codex-drafted brief), and I wrote no review file under this brief.

## Author verification and routing

Accepted under the maintainer's intermediate delegation. The focused
verdict is PASS. Clarified the exact state during the suite rerun and
the gained calls. Strengthened the counts probe to require each
instrumented result to exist and exactly one candidate check on
selection and promotion, plus one entry check on promotion. Reran both
installed arms with debug off. Both matched every recorded count and
the same byte projection. The WS90 gate and original failure stand.
