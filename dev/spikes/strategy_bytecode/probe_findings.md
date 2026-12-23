# Can a compiled copy keep the private environment?

Role: record, prerequisite for the [draft charter](charter.md).
Status: working observation for WS90, 2026-12-23.
Authority: [spike protocol §1](../../../inst/design/spike_protocol.md). No acceptance decision.

From the repository root, set `R_LIBS` to the absolute path of the WS90
installed library (`.tmp/ws90/lib` here), `LEDGR_INTERNAL_DEBUG=0`, then
run `Rscript --vanilla dev/spikes/strategy_bytecode/probe.R`.
Windows x64, R 4.6.1, ledgr 0.3.0 at `22613550`, default compiler settings.

[probe.R](probe.R) sources a short rule at top level, creates a disposable
four-instrument snapshot over 70 sessions and commits a run with fills.
Ordinary inspection verified its hash and returned no function.
Explicit trusted recovery verified the same identity and source. For each
of the admitted and recovered functions, compile a **copy** with
`compiler::cmpfun()` and compare it to its original on a February 4 pulse
where the requested target differs from the holding.

- Both originals were interpreted before and after 100 comparisons.
  Both compiled copies had bytecode. Each retained its original locked
  environment, formals, body and deparsed source. Targets matched exactly.
- Each original serialized to 637 bytes, its copy to 2,147 bytes. These
  are closure sizes in R serialization, not sweep or database sizes.
- Default `identical()` returned TRUE for each pair. With
  `ignore.bytecode = FALSE` it returned FALSE. The normal admission check
  at `R/strategy-identity.R:95-108` cannot prove compiler state.
  Observe the actual callable separately, as in the
  [WS90 boundary probe](../../bench/v0_2_3_cut52_helpers/call-probe.R).

**Conclusion.** The cheap prerequisite holds for this one script.
There was no replacement of the sealed callable or execution of a
compiled copy through the fold. A pulse comparison cannot establish
whole-run equality, worker behavior, setup cost or compatibility with
other supported strategies. [WS90 attribution](../../bench/v0_2_3_cut52_helpers/README.md#ws90-independent-review-correction-2)
explains why rerunning the existing window alone would miss this case.
