# Workstream 76 close review, round 2 (Cut 46, LDG-3339)

Date: 2026-12-20
Mode: Type 1, focused
Reviewer: Codex (GPT-6); independent clean-context session; not the round 1 author
Reviewed commit: 9f70a93b510a315473d26c3874ff96d03a70b83b
Reviewed range: 2cbcfadc..9f70a93b
Brief: drafted by Claude; the brief says the maintainer has not read it.
Under inst/design/rfc_cycle.md:356, the review remains provisional until the
maintainer reads brief and response together and accepts the framing.

Verdict: PASS

F1, F2 and F3 are resolved. Both deliberate deviations from round 1's
replacement text are sound. No new product defect or Type 2 concern was
found. R1 is optional formatting cleanup and does not condition this pass.

## Findings

### R1 - low; blocking: no

The correction adds an extra blank line at EOF in
dev/bench/v0_2_3_cut46_carried_opening/README.md:113. The requested range's
`git diff --check` reports precisely this issue and exits 1. It affects
neither behavior nor the evidence claims.

Optional exact replacement: remove the empty line 113, retaining line 112
(`files, 0 findings.`) and its terminating newline. No further review is
needed for that mechanical cleanup.

## What I found clean

- F1: R/config-validate.R:253 now catches
  `ledgr_lot_state_invariant` and uses the existing invalid-config refusal
  at :259. The narrower catch is sufficient for input-driven book failures
  on this path. Normalization supplies aligned atomic columns, positive
  finite double quantities and finite double prices
  (R/backtest-config.R:467, :476). The preceding name check and the builder's
  unique axis make every matched position valid; consecutive blocks have
  distinct positions (R/lot-accounting.R:317, :332, :1068). The importer
  supplies the opening operation, zero sides and zero fees, satisfying both
  production and debug input checks at R/lot-accounting.R:464. Opening
  prices may have either sign; neither input check requires positive prices
  for openings. Thus `ledgr_invalid_lot_fill` is not reachable from these
  normalized inputs. The simple fill path cannot serve an opening
  (R/lot-accounting.R:626), so its debug `ledgr_internal_error` comparison
  cannot fire here either. In the general kernel, fill-overflow and
  disposition refusals are guarded by their operation codes
  (R/lot-accounting.R:918, :939). Non-finite opening arithmetic raises the
  caught invariant at :1048; the final construction validator also raises
  that class (:142, :365, :454). I found no other input-driven condition
  class escaping this builder for finite normalized carried lots. Unexpected
  runtime failures remain visible rather than being relabeled as mismatches.
- The durable F1 cases at
  tests/testthat/test-walk-forward-fold-lifecycle.R:160 and :161 exercise
  quantity-times-price overflow in both forms. The second case deliberately
  has matching quantity 2 and position 2: even an exact net cannot admit an
  unbuildable book. The shared assertion checks class and exact message
  (:174), followed by zero run rows (:177). Separate public-run probes also
  confirmed both original mismatching overflow examples refuse with
  `ledgr_invalid_config`, without registering a run, in both debug modes.
- F2: the duplicate-name guard precedes both set comparison and named
  indexing (R/config-validate.R:251). The added case preserves both supplied
  values and duplicate names
  (tests/testthat/test-walk-forward-fold-lifecycle.R:167); it receives the
  same class/message and zero-row assertions. Independent validation,
  preparation and public-run probes all refuse it in both modes. The
  correction does not aggregate or silently select one duplicate.
- F3: the actual `ledgr_run_open()` at
  tests/testthat/test-walk-forward-fold-lifecycle.R:189 exercises stored
  JSON decoding, preparation and configuration validation. The existing
  literal assertions for position 0.6000000000000001 and quantities
  c(.1, .2, .3) remain at :193 and :194. This meets round 1's explicit
  alternative. R/run-store.R:1171 prepares empty decoded alias_map_order
  before calling validate_ledgr_config() at :1190; validating the raw
  decoded object would bypass that real reader preparation. The reopened
  handle is closed on exit. The separate probe also closes the original
  handle before reopening and reports DONE in both modes.
- The correction changes no other production source, kernel, runner,
  walk-forward path, identity representation or existing fixture. It adds
  no loop to the carried check. Round 1's seven-shape walk remains applicable:
  the full book is still built and discarded for its net (shape 5), and
  the unchanged FIFO-depth and event-order loops retain their stated
  arithmetic reason. No new shape or execution branch is introduced. I did
  not reopen round 1's other clean points. The accepted inputs remain the
  configured nonzero positions and the normalized supplied lots, whose
  relation is independently witnessed by literals and public refusal/reopen
  behavior; no design concern arose from the correction.
- The new close_review record preserves F1 to F3, their consequences, both
  deliberate deviations and the corrected verification counts
  (inst/design/ledgr_v0_2_3_spec_packet/tickets.yml:10559). The review.reason
  still includes exact matching, JSON acceptance and the timing-disposition
  route (:10598). LDG-3339 records completion while workstream 76 remains
  in_progress pending close review (:20407, :10558). The README explicitly
  distinguishes the first candidate from the corrected build (:100).
  Earlier counts and waiting language are retained as historical evidence,
  followed by their correction or disposition, not claimed as current work.
- The timing disposition is recorded in commit 8466833d and in cut 46's
  timing_disposition (tickets.yml:9422): the maintainer answered "yes, skip
  it". Ticket evidence closes part (h) by that disposition (:20486).
  dev/bench/timing/protocols/cut46-carried-opening-1/protocol.md:3 and
  dev/bench/v0_2_3_cut46_carried_opening/README.md:82 consistently say the
  protocol remains unrun and no timing record exists. The close_review
  field calls timing later disposed of, not measured. This satisfies
  decision (7)'s explicit alternative; no timing result or speed claim is
  asserted. The seven-shape review remains separate and present.

## What I ran and verification counts

All R executions used the prescribed R 4.6.1 Rscript executable with literal
script arguments, installed cand-b read-only, and debug selected before
package load. Each used with_tmp.R with a new scratch folder:
ws76-r2-topics-d0, ws76-r2-topics-d1, ws76-r2-probe-d0 and
ws76-r2-probe-d1. Only those newly created temporary folders were used on
the scratch drive. R emitted locale-setting startup warnings.

| Check | Result |
| --- | --- |
| run_topics.R, both touched topic files, debug 0 and 1 | Each mode: lifecycle 176 expectations, valuation 212; total 388; 0 failures, errors, warnings or skips; child exit 0 |
| Existing ws76_review_probe.R, cand-b, debug 0 and 1 | Each mode: 10 direct validation cases, 1 duplicate preparation, 3 refused public runs, 1 successful three-lot run/reopen; only template and roundtrip run rows exist; child exit 0 |
| Independent recount of suite-cand-b-d0.log and suite-cand-b-d1.log | Each: 77 topic lines, 8,738 success dots, no other test markers; summaries agree: 0 failures, errors or skips; child exit 0 |
| Supplied debugcmp-b.log | Reports identical debug results for 12 workloads and 57 outputs; child exit 0 |
| Supplied lint-b CSVs and lint-b.log | findings.csv: 0 data rows; summary.csv: 0 data rows; metadata.csv: 233 source files, blocking mode; log agrees |
| Read-only Git inspection | HEAD and full requested diff verified; initial worktree clean; range diff --check has only R1 |

Probe outputs are in scratch basenames ws76-r2-probe-cand-b-d0 and
ws76-r2-probe-cand-b-d1 (probe.txt). The reused probe additionally parses
the registered protocol (0 problems, 2 cells, 32 planned slots), without
executing any timing workload. Its remaining record comparisons and
8,734-dot/lint-a recounts explicitly concern the old round 1 artifacts;
they are not the corrected-build verification counts above.

I independently recounted the corrected suite logs, rather than only
copying their summaries. The debug-comparison log has no per-output listing,
so 12 and 57 are reported cardinalities, not independently recountable
from that log. The 233-file lint count is likewise metadata-backed; the
zero finding rows were independently counted. I did not rerun the whole
suite, debug comparison or lint. No timing window, package check,
load_all(), installation, commit, push or branch change was performed.
The report is ASCII; it is the only worktree addition.
