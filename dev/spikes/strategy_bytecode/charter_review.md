# Bytecode spike charter | Independent Type 2 review

Role: record, WS90, LDG-3385. Claude CLI Fable 5.2, high effort,
fresh read-only session. Condensed by Codex from the independent response.
Status: under review. The [charter](charter.md) remains a draft.
Authority: provisional until the maintainer accepts the framing under
[RFC briefs](../../../inst/design/rfc_cycle.md#briefs). No execution authorized.

**REVISE before execution.** Claude endorses a bounded spike. Its shape,
prerequisite, two forms, kill condition and frozen gates are sound. The
design under test and the decision about costs need clarification.

## Findings from Claude

1. **F1. Setup needs a baseline.** The two forms of `22613550` isolate
   added compilation cost. M1 judges each operation against `19c05266`
   (`tickets.yml:11280-11287`). Claude proposes a contemporaneous reference
   to that build. Settle how to judge compilation moved from execution
   into construction before running the comparison (`charter.md:25-30,89-95`).
2. **F2. Historical timing is too imprecise to decide full recovery.**
   The observed gap was roughly 1 µs. A 10 ms tick over 60,000 calls
   is 0.167 µs per call. Compiled controls differed by 0.33–0.50 µs
   (`call-observations.txt:161-164`). Claude proposes directly observing
   bytecode in parent and worker at invocation, with contemporary timing
   controls and resolution declared in advance (`charter.md:73-95`).
3. **F3. Name the compilation point.** The shared builder is reached by
   preflight, composition, the inner signal callback and recovery
   (`R/strategy-preflight.R:112`, `R/strategy-definition.R:155`,
   `R/strategy-composition.R:63`, `R/signal-strategy.R:214-221`,
   `R/strategy-identity.R:189`). Compiling there violates the preflight
   constraint. Claude suggests after preparation at admission and after
   verified recovery. Specify handling of the inner callback and compiler
   notes or errors so supported code gains no unintended warning or refusal.
4. **F4. Exercise a case where all compilation cost is new.** Add the
   small child-environment `plain` rule. Base stayed interpreted through
   call 252 (`call-observations.txt:209-214`). The larger JIT case
   already compiles during execution (`call-observations.txt:183-185`).

**Optional F5–F8.** Extend the prerequisite to cost and serialization
round trips. Narrow the cases and clocks where the protocol permits.
Mark the disposable build distinctly. Name the executor and reviewer.

**Limits.** Claude read files only. It did not run R, inspect private
H1 data or raw slots, or verify Git state. Compiler behavior beyond
the observations remains unverified. [Public observations](../../bench/v0_2_3_cut52_helpers/call-observations.txt)
and [measurement limits](../../bench/v0_2_3_cut52_helpers/README.md#ws90-independent-review-correction-2)
are the evidence cited above.

**Codex assessment.** Retain all four concerns. Resolve F1 within the
[two-alternative limit](../../../inst/design/spike_protocol.md#8-seed-smell-test)
and keep the mechanism observation in F2 separate from proof of speed.
Neither recommendation waives M1 or authorizes another gate attempt.
