# Review of direct comparisons 1 and 2: corrections, round 1

Role: review findings of the WS3/WS9 agent on the drafts of preparation 20
(`parity/direct_comparisons.md`, the edit to `parity/maintainer_table.md`,
`pin_direct_1_*`, `pin_direct_2_*`), 2026-12-30. The rules of
`codex_task_prep_20.md` apply unchanged. Read each finding against the
files before changing anything; if a finding is wrong, say so with the
evidence instead of applying it.

What the review found sound and does not ask to change: the stored-value
comparator (literal values, unique keys, a difference defaults to "possible
behavioural difference" and stops); the P&L attribution by both endpoints
against the two rule results; the recovery adapter and its three guards;
the binding of the restart stores.

## Findings

1. **Both-missing pairs are counted as agreement.** The four-state counts
   put 566 paired missing values of comparison 1 and 46 of comparison 2
   under "independently established agreement". The table has kept
   both-missing apart since preparation 17, and nothing was compared in
   such a pair. In every count of both documents give value agreements and
   both-missing pairs as separate columns; "independently established
   agreement" means value agreements only. The keyed files already carry
   `both_missing`; derive the counts from them, do not recount by hand.
2. **Three kinds are homed in class 1 with no compared value.** K105, K107
   and K108 are missing on both sides of the one failed-strategy row. They
   stay in class 5 with the standing K109 has ("absence only"). Bring the
   class counts, the before/after table and the sentence on K96 to K108 in
   line. State plainly in the closing section that the ten kinds that do
   move are ten fields of one diagnostic row, so that the drop in
   outstanding kinds is not read as ten independent closures.
3. **The 45 empty unions are not a comparison with the compared build.**
   `pin_direct_1_unions.R` sets their current value to the harness's own
   copy of the hash rule applied to an empty vector. No workload ran on
   `40343f75` and the product did not produce the value. By the brief's
   definition an attributed difference needs both sides read. Record them
   as: recorded union read and empty (its hash reproduces under the pin
   rule); current side unavailable evidence, because the workload was not
   run on the compared build; and, as a note beside the state, that Cut 55
   / LDG-3404 changes the rule, so the hash value cannot agree and what is
   not observed is that the current union is empty. If the product gives
   the hash of an empty union by a public route, take the value from the
   product and say so; otherwise say it is the harness's copy, checked
   against the product on the two non-empty cases only.
4. **The two non-empty unions: the member fingerprints differ too.**
   `union_values.csv` shows recorded members `22c6d365...`, `c67c5cfa...`
   and current members `172240c4...`, `68136c1c...`. The documents speak
   only of the union hash. Say that both levels differ. Name the owner of
   the fingerprint rule change with its ticket line, quoted; do not assume
   that the lines cited for the union hash cover it. Say that the recorded
   sweep did not run, that the strategy was substituted, and why the union
   does not depend on the strategy, citing the compared build's own lines
   (`git show 40343f75:R/sweep.R`, the union is taken from the candidate
   features; the comment in the script cites a line of another commit).
5. **Close the pin side of those two.** That the recorded members belong to
   the same declarations rests on reading the recipe source. In a separate
   session with the pin library, run the pin's public feature precompute on
   the same bars, declarations and grid. Its two fingerprints must equal
   the recorded union and its union hash the recorded value. This is a
   check against the record under the digest condition, not a new pin
   value. If the pin has no public route for it, say so, and state the two
   as: current regenerated, pin read from the record, declarations matched
   by recipe source only.
6. **Remove "0 unavailable and 0 untested" for the unions** and the
   sentence that all 47 "were regenerable". After findings 3 to 5 the union
   line reads, for the maintainer: 47 recorded occurrences; how many have
   the current side observed from the product; how many differ at member
   level, at hash level; the owner; what is not observed.
7. **Show that comparison 1's comparator can fail.** The rerun shows that
   it reproduces, not that it detects. In scratch copies: substitute one
   current P&L value in `s2_cost_chain` (the run must stop with a possible
   behavioural difference, not attribute it), substitute one value in a
   rule witness (the difference must lose its attribution), remove one
   current key (unavailable) and duplicate one key (refused). Keep the
   outputs and name them in the document.
8. **Provenance of the two session stores.** Keep the sentence that
   `failures` and `s2_cost_chain` carry no commit identifier. Add what
   binds them: full equality of the ledger columns and five equity columns
   with the `40343f75` capture, which is a match of values, not a recorded
   build identity. If a log or record of preparation 6 names the build that
   wrote those session folders, cite it.

**Correction to finding 4 (2026-12-30, after the answer).** The reviewer
read the two columns of `union_values.csv` the wrong way round: the
recorded members are `172240c4...` and `68136c1c...`, the current ones
`22c6d365...` and `c67c5cfa...`. The finding itself stands (members and
hash both differ); the separate pin precompute of finding 5 confirmed the
direction. See `parity/direct_review_answer.md`, item 4.

## What to produce

The corrected two documents and scripts, the new scratch evidence under
`E:/ledgr-tmp/pin-port-all/prep20/review-1/`, and a short closing report:
per finding applied, not applied and why, and the corrected counts. No
commit. If a correction cannot be done as written, or a possible
behavioural difference appears, stop and say so in the first line.
