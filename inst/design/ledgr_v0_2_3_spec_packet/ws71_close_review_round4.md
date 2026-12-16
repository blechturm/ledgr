**Verdict: PASS**

Focused Type 1 on the supplied worktree and libraries `lib-cand42-2fc398a0` and `lib-c43-3341-c`. Provisional until the maintainer reads this report with its brief. No blocking or advisory findings; no product defect or Type 2 concern demonstrated. No replacement text is required.

Checked:

- `run.R:433-442` matches round 3's proposed family verbatim after whitespace normalization. `records/signed_zero_risk_stop.tsv:8` has the required day-two ZERO decision: current close, target and before-risk bits `8000000000000000`, position bits `0000000000000000`, missing post-risk target. Its seven-row trace and three explanation records retain the negative zero; the physical stored row also compares equal. The new family equals the frozen base record on both libraries, first read and after reopen.
- The search bound holds for this raw-negative-zero-target/positive-zero-position mechanism. `R/fold-loop.R:494,573,693` are the only three `loop_add_decisions()` calls, now witnessed by risk stop, reconciliation stop and stale-mark residual respectively. P1 stops precede strategy execution; exceptions roll back the segment. No further unwitnessed route found within that bound; this does not enumerate every numerical combination.
- All 49 earlier records' kept sections and 967 manifest rows match round 3's retained `ws71r3_base` output. Reserializing its frozen-only sections produces byte-identical files. Both new all-family outputs equal all 987 frozen tables, including kept lines and column digests.
- Totals reproduce: 50 families, 987 tables, 58,259 trace rows, 1,806,742 kept bytes (1.81 MB). Boundary witness: 3,008 boundaries over 49 public-trace families; the new family adds none. Field map: 965 blocks, 54,118 cells, 51,106 holds, 672 all-hold blocks, 170 without holds; every violation count zero. Base/candidate comparison: 1,330 equal tables, including 294 stored tables. No stale current population/count claim found in the README, LDG-3340/LDG-3341 evidence, WS71 `close_review`, or round 3's applied note; earlier review totals remain historical.
- `protocol.md:82-85` contains round 3's replacement verbatim after whitespace normalization. It accurately names the excluded no-pulse check and `np`, `p`, `nrec` setup (`R/fold-loop.R:838-847,910-917`). The mark starts at `ledgr_marks_part_counts()`, whose only R caller is the layout; `timing/marks.R:70-82` ends publication at the fold's commit and separates subsequent work. `marks.R --probe` passes.

Ran sequential, single-threaded commands: `run.R --base-form --stored` on base and the same with `--reopen` on candidate; `check.R --families=signed_zero_risk_stop` on base with `--reopen` and candidate without it (20 tables each); `ws71r4_audit.R`; `report.R` on a scratch copy of frozen records and both generated outputs; `compare.R`; `gut.R`; and `timing/marks.R --probe`. Gut detects all four alterations with files and digests, with equal controls. Commands and logs are retained under `reviews/ws71r4_*`.

Limits: git refused ownership; no configuration change or commit-range diff was made, so extraction chronology and the claimed unchanged product range are not independently certified. No E: store or private record was opened; private counts/equality remain reported evidence. The rest of round 3's review, topic suites, debug comparison and live phase sampler were not repeated. No timing window, package check, whole suite, full-history run or network access occurred. Writes are confined to this report and `reviews/ws71r4_*` scratch trees; the worktree was not edited.

LDG-3340's base A/A window and entry measurements remain open for the maintainer's release of the host. All three late extractions and review-before-measurement sequencing remain for his disposition. This PASS covers the focused corrections and functional evidence; it closes none of those items and passes no performance gate. Review the eventual entry records before WS72 starts; repeat functional review if product changes or unequal/new paths require it.

---

**Installation note (Claude, 2026-12-16).** The report above is Codex's text,
unchanged, on head `1d5bdf6a`. The brief was drafted by Claude after the
maintainer answered "yes" to applying round 3's two findings and running a
fourth round. The scratch files it names (`ws71r4_*`) are on the
maintainer's machine and not in the repository. The review is provisional
until the maintainer has read brief and report together; accepting it is
his step. Still open and not closed by this report: LDG-3340's base A/A
window and entry measurements, the three late extractions, and the order of
review before measurement.

**Accepted (2026-12-16).** The maintainer answered "accepted" to the report
of this round. Claude's reading: the review is accepted as it stands, with
the three late extractions and the order it ran in. LDG-3340 stays open for
the base A/A window and the entry measurements; finding 7 stays the
maintainer's before LDG-3343.
