# Workstream 74 close review, round 6

Date: 2026-12-19.
Mode: Type 1, limited to R5-1, defects introduced by its correction, and
preservation of the R4-1 repair.
Reviewer: Codex (GPT-6), independent clean-context reviewer.
Reviewed commit: 8af4c52c, as identified by the brief; supplied diff
268fefb8 to 8af4c52c.
Brief: drafted by Claude, the implementing agent. It states that the
maintainer had not read it and directed the correction on 2026-12-19.

Verdict: **PASS**.

R5-1 is closed. The append-time position overflow again refuses with the
contracted class and message, including at the first row of its batch,
for both signs and both debug modes. R4-1 stays repaired. No new defect
was found in this correction. This verdict does not reopen the chosen
whole-close rule, net from live lots, R4-2 or R4-3, or settle timing.

## Findings

None. No R6 correction is required.

## What is clean

- **The lost append-stage refusal and ordering are restored.**
  `R/lot-accounting.R:847` still performs the historical net-plus-append
  operation. The added `is.finite(net)` condition at
  `R/lot-accounting.R:871` prevents the live-lot sum from replacing its
  infinity with a finite result. The late-overflow decision at
  `R/lot-accounting.R:920` therefore sees it. Independently rerunning
  round 5's exact case, and its negated opening with side -1, on
  `cand-lot-e` produced `ledgr_invalid_lot_fill`, message
  `Invalid fill input for lot accounting.`, in fresh sessions with debug
  off and on. Both match `cand-lot-c`; `cand-lot-d` admits the single fill.
  With the later B sale whose appended basis overflows, e and c attribute
  the refusal to row 1 for both signs; d attributes it to row 2. Reversing
  the two rows leaves the refusal at row 1 on all three builds. Input
  books remain identical after calls. These results satisfy
  `inst/design/contracts.md#contract-execution-fills-and-lots`
  (`inst/design/contracts.md:912`) and preserve the first failing row
  relevant to publication precedence under
  `inst/design/contracts.md#contract-execution-accounting-events`
  (`inst/design/contracts.md:670`).

- **The extended topic case witnesses R5-1 on the prior build.**
  The new setup at `tests/testthat/test-fold-accounting.R:483` first
  checks the opening book, then requires the contracted refusal and row 1
  at `tests/testthat/test-fold-accounting.R:490`. On e the whole topic has
  339 expectations and zero failures, errors, warnings or skips, separately
  in both modes. On d, both modes have exactly one failure: the assertion
  at `tests/testthat/test-fold-accounting.R:492` gets row 2 instead of 1.
  No setup or expectation was weakened. The new witness extends the
  existing overflow topic with explicit inputs and a literal expected
  ordinal, consistent with `tests/README.md:40` and `tests/README.md:79`.

- **R4-1 remains repaired at its own row.**
  `tests/testthat/test-fold-accounting.R:470` retains the mixed-sign book
  and a valid B fill before A's overflowing survivor sum. Its refusal is
  still `ledgr_invalid_lot_fill` at row 2 in both modes. Independent
  single-fill and batch probes also checked the sign-reversed case.
  The accumulator at `R/lot-accounting.R:875` remains before the overflow
  decision; its non-finite result reaches that decision at
  `R/lot-accounting.R:910`. The new guard excludes a net already
  non-finite, rather than excluding a finite net whose survivor sum will
  overflow.

- **Other examined overflow stages and finite results are preserved.**
  A deterministic comparison reused round 5's 376-case probe on c, d and e
  in both modes. All 370 finite successful results are exactly identical
  across the three builds, including complete books, slot layouts and all
  applied columns. These include mixed-sign openings, partial closes,
  remainders, and a 300-fill history exercising growth and compaction.
  The only d/e differences are the four restored append-overflow
  refusals; the only c/e differences are the two signs of R4-1.

  A separate 1,256-case batch comparison exercised both signs of all 622
  finiteness-boundary candidates from the prior probe, plus opened-basis,
  closing-basis, realized-P&L, event-basis, event-realized and compensation
  cases using finite carried values. Every c refusal matches e exactly
  in class, message and first failing row, in both modes. The 464 d/e
  differences restore c's earlier refusal row. All e outputs from this
  comparison, the 376-case probe and the stage probes are identical
  between modes. These are sampled comparisons, not exhaustive claims.

  Closing-stage evidence remains retained at `R/lot-accounting.R:830`
  and read at `R/lot-accounting.R:915`; scalar totals and compensation
  still feed the same decision at `R/lot-accounting.R:920`. No examined
  overflow can be erased by the corrected sum. In additional corrupt-book
  probes, an unrelated cached basis was made infinite before exercising
  closing-net, append-net and survivor-sum overflow, for both signs.
  All three stages on e refuse in both modes with
  `ledgr_lot_state_invariant`, message `Invalid applied lot rows.`
  The corrupt-book classification at `R/lot-accounting.R:924` and
  production applied-value check at `R/lot-accounting.R:1047` remain
  effective. This preserves
  `inst/design/contracts.md#contract-execution-fold-carrier`
  (`inst/design/contracts.md:348`) and the corrupt-book rule at
  `inst/design/contracts.md:922`.

- **The correction record agrees with the verified behavior.**
  `dev/bench/v0_2_3_cut44_precision/README.md:1252` accurately describes
  R5-1, the guard, and the prior build's row-2 failure. Its topic count at
  `dev/bench/v0_2_3_cut44_precision/README.md:1267` is independently
  reproduced. The last LDG-3353 evidence entry at
  `inst/design/ledgr_v0_2_3_spec_packet/tickets.yml:19221` records the same
  correction and keeps round 6 and timing open. The supplied lifecycle
  and policy records contain 28/0 and 217/0 respectively. The supplied
  whole-unit control has SHA-256
  `603ac2e265c5fd502c84d065933e4d0241060afe4a43ec9c38ef71497354e4b4`,
  matching `dev/bench/v0_2_3_cut44_precision/records/digests.csv:328`.
  The other recorded verification results remain implementer evidence;
  no discrepancy was found in the material checked.

- **The correction adds no execution path or adverse coding shape.**
  Against the seven criteria at
  `inst/design/manual/optimization_coding_style.qmd:94`, the only product
  change is a vectorized eligibility condition before the existing depth
  loop. It adds no frame construction, per-ID table filtering, parsing,
  JSON, discarded computation, pairwise validation or environment-held
  buffer writes. It adds no loop, helper, execution-mode branch, identity
  field or persistent format. Eligible rows keep the same FIFO reduction
  and pending-append order at `R/lot-accounting.R:873`. This is a style
  assessment, not a performance result.

## Execution and limits

All ledgr loading used only the named installed libraries c, d and e;
`LEDGR_INTERNAL_DEBUG` was set before loading in fresh Rscript sessions.
No ledgr source was loaded and `load_all()` was not used.

Ran the topic file on d and e in both modes; the 376-case comparison on
c, d and e in both modes; the named append, survivor, closing and
corrupt-book stage probes on all three builds in both modes; the
1,256-case overflow comparison on all three builds in both modes; and
comparisons of their saved outputs. Inspected the supplied control digest
and lifecycle/policy records. Authorized scratch scripts and outputs use
the `reviewer-r6-` prefix; the earlier probe script was reused unchanged.

Did not run the whole suite, package build/check, timing jobs,
`tools/debug-comparison.R`, lint, the 3,000-history random search,
lifecycle/policy runners, Ubuntu execution or `lot_attribution.R`.
R4-2 and R4-3 were not reopened. The README's whole-suite and private-replay
claims were not independently rerun. R emitted locale startup warnings;
the topic tests themselves reported no warnings.

Git refused the read-only status command as an unsafe repository. No Git
configuration was changed; commit identity is the brief's supplied record.
No private data, vendor inputs or private research checkout was accessed.
The shared cut directory was not recursively listed or searched. Only
this report was written in the reviewed worktree; no commit, push or
branch change was made.
