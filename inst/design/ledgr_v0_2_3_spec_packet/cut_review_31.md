# Cut 31 draft review

Verdict: **CHANGES_REQUIRED**. Independent clean-context Codex, Type 1
ownership and input check followed by ticket-grain review, against the draft
based on `be3c3397`. Agent-drafted brief; this review is provisional until the
maintainer reads and accepts the framing and the final Cut 30 handoff is
reconciled. This is not permission to implement. No separate Type 2 decision
is needed if the public precompute shape is preserved.

## Required draft patches

1. **LDG-3312: separate the intermediate representation from the exported
   return.** H2 already calls removal of the exported precompute's `payload`
   member a shape change (`holistic_review_codex.md:16`,
   `R/precompute-features.R:115`), at odds with pure subtraction. Preserve
   that member; remove the conversion round trip for projection, and prove
   implicit sweep, explicit precompute/reuse and pulse inspection. Name the
   feature-engine provenance delta, preserve stale-precompute refusal, and
   assess other identities separately (`R/features-engine.R:75`,
   `R/precompute-features.R:208`). Removing the public member would be a
   separate choice.
2. **LDG-3313: make the three witnesses distinguish the actual change.**
   Compare the canonical membership count on distinct effective/knowledge
   clocks with overlapping revisions, including an admitted case and a
   precise limit refusal (`holistic_review_codex.md:97`). A carry case must
   have different positions at the last decision and after a later fill, so
   terminal replay positions are not a passing substitute
   (`R/walk-forward.R:1299`). H14 vector-formats the accepted reconstruction
   equity timestamps rather than reusing strings; preserve ISO UTC bytes and
   empty shape (`R/public-api.R:197`).
3. **LDG-3316: name the already-admitted short substrate.** A prepared
   bar-native substrate can supply a self-truncating calendar; a test that
   merely picks an already-refused short case is insufficient
   (`R/history-prepare.R:129`, `R/history-substrate.R:266`). Require
   same-snapshot short and full twins, the real later required pulse and
   pre-fold classed refusal, preserving declared-session and continuation
   semantics.
4. **LDG-3318/3320: pin distinct gate boundaries.** The experiment-store
   and saved-sweep row versions are distinct (`R/experiment-store-schema.R:1`,
   `R/store-gate.R:3`, `R/sweep-persistence.R:375`). Require the older store
   gate and the incompatible row gate separately, and carry the contract,
   golden catalogue and literal expectations through the bump. The TEMP
   decoy must still look exactly current after the transition and yield
   `missing_marker`. Exercise exact stored identity names in the independent
   run registration/resume and session readers
   (`R/run-registration.R:101`, `R/walk-forward-inspection.R:453`).
5. **LDG-3321: make the inventory flag failure-sensitive, not just
   count-sensitive.** Use otherwise valid counts while removing both
   provenance fields with config still scheduled, and while introducing a
   self-consistent recorded schedule that disagrees with config. Evidence is
   already read in groups (`R/strategy-schedule.R:427`,
   `R/run-store.R:173`). Preserve the completion/valuation column tail
   (`tests/testthat/test-persistence-run-discovery.R:20`), identify bad rows
   in printed output even with archives and truncation, and keep store-level
   refusals and single-run readers strict (`R/run-store.R:913`,
   `tests/testthat/test-verification-store-and-codebase-gates.R:36`).
6. **LDG-3323: sharpen the handoffs and witness explicit shutdown.** Cut 29
   routes four articles, not four examples
   (`dev/test_cut/evidence/ldg3298/README.md:64`). Its precise disposition
   identifies fresh-process preflight's unintended `tools` load and the
   disconnected collapse wrapper (`dev/test_cut/ldg3298/FIX_ROUND_3.md:15`).
   Give LDG-3302's dead JSON-text config-validator candidate an explicit
   disposition, not a new product-defect claim. The driver tracker found
   all connections disconnected and drivers already invalid before shutdown;
   witness explicit ownership/shutdown separately
   (`dev/lean_core/parity/evidence/ldg3292/i8/README.md:225`).
7. **WS57/LDG-3325: bind a comparison that survives Cut 30.** The
   historical Cut 28 oracle imports a retired fold helper
   (`dev/lean_core/parity/oracle_candidate.R:124`,
   `dev/lean_core/parity/oracle_points.R:72`). Debug comparison is
   off/on, not base/candidate (`tools/debug-comparison.R:129`). At handoff
   name the actual retained plain-suite pins and public result extractors
   verified on unchanged Cut 30, filling only gaps with fixed-input
   side-by-side evidence. The existing Cut 28 on-demand two-pass scan can
   serve WS57 before LDG-3324 finishes re-rooting the living entry point.

## Verified and clean

- The five directly authorized Cut 30 defects and seven numbered Cut 28
  routes have receiving tickets. WS57, WS58 and WS59 have sensible boundaries.
- LDG-3317's first-error/no-partial-write witness, LDG-3319's C-locale writer
  witness and LDG-3322's authority-first treatment are correctly scoped. The
  current risk implementation and public witness already appear aligned
  (`R/risk-model.R:380`, `tests/testthat/test-target-risk-transformation.R:113`).
- No reason to expand the worker backend, repeat the fault campaign, add a
  timing gate or rerun private workloads. The maintainer's inventory flagging
  choice stands; do not make a local run defect a whole-list refusal.
- Read-only source probes verified a TEMP decoy wins a two-part `main`
  lookup and loses an explicit catalogue lookup, a self-truncating
  bar-native clock admits a short substrate that an independent full
  calendar refuses, and partial `$` matches a near-miss key that exact
  `[[` does not. No suite, private workload or Claude checkout was used.

## Draft author disposition

All seven findings were applied to the proposed tickets. Draft scope remains
planning only. The exact accepted Cut 30 baseline, surviving parity cases
and any new handoff deltas still need reconciliation before Cut 31 acceptance.

Focused confirmation (same independent reviewer): **PASS**; all seven
draft findings are addressed and no draft correction remains. This does
not replace final Cut 30 handoff reconciliation or maintainer acceptance.
