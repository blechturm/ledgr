# Diagnostic Records Amendment Synthesis: Final Review

- Reviewer: Claude (author of seeds v1 to v4; did not write the synthesis),
  2026-12-13.
- Mode: Type 1 final review (verification, not design), RFC cycle stage 8.
  Brief drafted by Claude and issued by the maintainer.
- Target: the [synthesis](rfc_diagnostic_records_v0_2_3_synthesis.md) (Codex, 2026-12-13)
  as written, before acceptance, against the tree at `244d65e6`.
- Installation note (Claude, 2026-12-13): the maintainer accepted the
  synthesis with three changes. The installed synthesis carries them and
  the two corrections below; its acceptance note lists each. Statements
  here about the gate describe the text as reviewed.

Verdict: **PASS with corrections.** Two citation corrections. No design
problem found. Nine choices in the text are the synthesis's own and are
listed for the maintainer; four gate cells cannot be shown to pass today.

## Checked and correct

- **M1 to M5.** M1 and M2 become the memory and time gates of Section 5.
  M3 is Sections 2.2 item 6 and 2.3: anchors are trusted, checked for
  completeness and for consistency with the ledger, never recomputed. M4 is
  the full-table ratio. M5 is the last paragraph of 2.5 and the appended
  contract sentence. The corrected rule wording of the maintainer's
  decisions (diagnostic results and commit only) is what Sections 2.2, 2.5
  and 3 state.
- **"Not decided here".** Each item is settled or routed with a rule:
  anchor completeness is required (2.1, 2.2 item 6); the rounding bound is a
  cut-entry obligation with entry and close criteria (2.3, Section 5), which
  meets the cycle's amendment discipline; unproved holds stay stored rows
  (2.1); 1,536 MiB is the ceiling (Section 5); the optional index goes
  (2.6); the faster explain is adopted conditionally (2.5).
- **Code at `244d65e6`.** Exact nets: `ledgr_facts_moves` and
  `ledgr_facts_positions_at`, `R/fold-facts.R:221-249`, consumed at
  `R/fold-loop.R:1040`. Sequence is base plus ordinal and decision order is
  `(ordinal - 1) * axis size + run position`: `R/fold-loop.R:1051,1053`.
  Fills store the planned net as `position_after` (`:1065`), so "not the
  planned fill net" is right. Dust snapping: `R/lot-accounting.R:776-789`.
  Persisted-state proof and transaction rule:
  `R/diagnostic-decoder.R:88-134,285-327,449-455`. Attempt clearing:
  `R/run-resume.R:14-31`; the new tables must be added there. Explain's
  economic-time positions by full replay:
  `R/availability-results.R:314-349`. Codec rule 1
  (`R/diagnostic-codec.R:3`), store schema 128
  (`R/experiment-store-schema.R:1`), refusal class
  (`R/store-gate.R:77`), integrity keys and the optional index
  (`R/db-schema-current.R:342-343,402-404`).
- **Contract quotes.** The three passages Section 3 replaces exist as
  quoted: `contract-persistence-fold-evidence` ("Exact current-close"
  through "absence never means hold."), `contract-result-read-surfaces`
  ("writes no table, projection, metadata or cache"), and
  `contract-persistence-current-format` (schema 128, "Schema-127 and
  earlier", the sentence beginning "Physical diagnostic residuals"). The
  replacements keep "scheduled skips, stops and errors remain physical" and
  the refusal class.
- **Figures against the prototype's result files.** All agree: holds
  49,900 / 168,116 / 3,544,789 with zero difference; anchors 100 / 4,479 /
  74,663; held-nonmember cells 80 / 1,704; validation 0.32 / 0.22 / 0.08 s
  (preparation included, `run.R`) with process peaks 1,291 / 431 / 192 MiB;
  today's validation 3.06 s and 5,281 MiB; reads 3.26 / 7.03 / 3.14 s first
  and 2.91 / 6.32 / 2.66 s later against 1.93 and 3.99 s; point explain
  0.72 s with anchor lookup and 0.26 s (first 1.36 s) with the provider
  kept; 1,346 and 1,644 MiB at 1.5 and 2 million fills, 2.36 s and
  1,639 MiB sliced; the missing anchor makes 499 holds wrong; eight planted
  faults refuse, five of them today too; ties give one anchor of 3; the
  fractional discrepancy and bound of the synthesis's own rerun
  (`2.78e-17`, `3.02e-14`). The v1 response's `0.20000000000000001` against
  `0.20000000000000004` is quoted correctly.
- **Consistency.** D2 is "implemented by the lean core" in seeds v2 and v3,
  as the header says. The per-pulse records synthesis has the Sections 2,
  3, 5 and 6 the installation steps name. Seed v4 proposed that WS17 take
  over LDG-3210 and the v2 response asked for an explicit assignment. Eight
  alternating pairs per cell is the shared harness's existing minimum
  (`dev/bench/timing/protocol.R:76`), not a new requirement. Nothing
  contradicts the accepted D3 synthesis.
- **Installation steps.** Complete for the per-pulse records synthesis, the
  RFC index row, `decisions.md` and the macro plan. One addition: the
  installed copy should carry the same note as the installed responses,
  that the prototype files and the local paths cited stay in scratch.

Not done: no rerun of the prototypes or of the synthesis's probe, no private
data read. Figures were compared with the saved aggregate files only.

## Corrections

1. **Section 2.6, sequence allocation.** `R/diagnostic-decoder.R:519` is a
   line of the decoder's read. The function meant is
   `ledgr_diagnostic_next_seq`, `R/diagnostic-decoder.R:524-537`, which
   takes the maximum of the stored sequences. Replace the citation.
2. **Section 2.4, reduction order.** `R/diagnostic-codec.R:69-156` is the
   reduction's arithmetic. The order itself is set by the read at `:53-57`
   (`ORDER BY diagnostic_seq`) and stated at `:31-33`. Cite
   `:31-33,53-156`.

## For the maintainer: what the synthesis decides beyond M1 to M5

Each is supported by an input unless marked. None was asked of the
maintainer as a question.

1. **Validation time limit: 0.75 s** median on the every-pulse run
   (prototype 0.32 s, today 3.06 s). M2 gave no number.
2. **Memory ceiling: 1,536 MiB** in a fresh process, on the two real runs
   and on the made-up shapes with 1.5 and 2 million fills and a long
   held-nonmember case. The response proposed the figure; applying it to
   the made-up shapes is the synthesis's choice.
3. **The validation may not set the run's peak** on the integrated
   every-pulse run. This reads M1 literally. No input measured it.
4. **Full-table read: at most 1.60 times today's** later read (M4 accepted
   "about 50%"; prototype 1.51).
5. **Whole-history explain: at most 1.05 times today's**, and first full
   and history reads at most 1.05 times today's first reads.
6. **One-time explain: at most 1.00 s later and 2.00 s first.** Today it
   takes 2.4 to 2.7 s, so this requires an improvement nobody decided.
7. **The faster explain, adopted conditionally (2.5).** Two parts: reading
   the position from the anchors in place of replaying the whole ledger,
   and keeping the prepared provider in the process between reads. The
   second is a cache with invalidation rules.
8. **LDG-3210 moves from WS9b to WS17.** A macro plan change.
9. **Off-axis decision rows may carry "typed ordinal residual evidence"
   (2.1).** Not in any seed or response. It may be empty in practice: a
   stored row has its sequence number and the header has the base, so the
   place follows from those. The cut should show a case that needs it or
   drop it.

Also set by the synthesis, each from the responses: the rounding bound must
be derived before implementation tickets are accepted, and returns to the
maintainer if no bound works without replay; holds on corporate-action,
disposition and signed-zero paths stay stored rows until proved; the proof
families go beyond the macro plan's minimum (partial and interval
membership, exits and relisting, signed zero, tied settlements, high
turnover).

## Can the gate be met and closed as written?

Cells with prototype evidence and margin: validation time (0.32 against
0.75 s), memory on the two real runs (1,291 and 431 MiB, including the
prototype's own overhead), full-table read (1.51 against 1.60, thin).

Cells that cannot be shown to pass today:

- **Whole-history explain, 1.05.** The prototype is at 1.58 (6.32 against
  3.99 s). Its split: 2.3 s rebuilding the one instrument's trace, 1.95 s
  ledger replay, 0.43 s provider. No faster variant was run for this read.
  With the anchor lookup alone it would be near 4.4 s (limit 4.19 s); it
  passes only with the provider cache as well, or with a much faster
  filtered rebuild. Both are estimates from the split, not measurements.
- **One-time explain, 1.00 and 2.00 s.** Passes with the anchor lookup
  alone (0.72 and 1.34 s); the provider cache is not needed for it. Without
  the anchor lookup it fails (2.66 and 3.14 s), and 2.5 lets the cut fall
  back to that.
- **Memory at 2 million fills.** 1,644 MiB, and slicing changed nothing
  (1,639 MiB). The text says this is "work to repair"; no input shows how.
- **Validation not setting the run's peak.** Unmeasured. In the prototype
  the validation adds about 290 MiB over the process's earlier high water.

By Section 5 an unmet cell stays open and comes to the maintainer; there is
no waiver in the text. Accepting the synthesis as written therefore accepts
that the cut may return with one of these four.
