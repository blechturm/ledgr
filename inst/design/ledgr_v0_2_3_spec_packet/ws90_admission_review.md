# WS90 admission correction review

Role: record, independent Type 1 code review, 2026-12-23.
Status: accepted. The maintainer accepted the admission review framing.
Reviewer: fresh Claude CLI Fable 5.2, high effort, read-only.
Authority: maintainer request following the bytecode spike and M1 clarification.
Range: `da9abdd0..e4c46f11`. One invocation. No blocking findings or re-review.

## Brief

Mode: Type 1 independent code review of the WS90 admission correction at e4c46f11. Codex drafted this provisional brief at the maintainer's request. Is this implementation ready under the accepted M1 decision? Independently challenge whether its inputs and evidence are right. Review this patch, not release certification. No gate retry or waiver. Distinguish correction readiness from WS90 close.
Read AGENTS.md, inst/design/rfc_cycle.md Briefs, inst/design/ledgr_v0_2_3_spec_packet/tickets.yml timing_admission and LDG-3385, relevant contracts, dev/spikes/strategy_bytecode/README.md and review.md, R/strategy-identity.R with relevant R callers, tests/testthat/test-strategy-provenance.R and dev/bench/v0_2_3_cut52_helpers/call-probe.R. Inspect the patch via the single permitted Bash command: git -C C:/Users/maxth/Documents/GitHub/ledgr diff da9abdd0 e4c46f11
Installed Windows R 4.6.1 script verify saw live compiled calls 1/25/70 with frozen WS90 economics, published handoff passed and debug comparison matched 57 outputs. Full suite in progress. Do not rely on these claims as your own execution.
For findings give file:line, supported workflow, user consequence and promise at stake. Respect the accepted standard R evaluation boundary, no sandbox. Distinguish blocking failures from optional observations. Return PASS, REVISE or NEEDS_TYPE_2 and concise Markdown by stdout, including verification limits. No edits, delegation, other shell, network, private research or H1 files, unrelated data, libraries, .tmp or credentials. Read-only review.

## Independent response

**Verdict: PASS** for correction readiness, with no blocking findings. This is provisional: the brief is Codex-drafted, and I read code and records only and ran nothing. WS90 does not close on this patch.

## What holds

- **Scope matches `timing_admission` (tickets.yml:11372–11377).** The compile at R/strategy-identity.R:88–96 runs after the identity (line 76) and the stored JSON (line 86) are derived. Preflight, recovery, storage and the worker check are untouched.
- **Identity and storage are unchanged.** Nothing hashes or stores the function object; only the source text and JSON reach the store.
- **Entry checks still pass by reading.** `identical()` at R/strategy-identity.R:107 ignores bytecode, and `cmpfun` keeps the formals, the body expression, the locked enclosure and its provider and composition attributes. Re-admission deparses a compiled closure to the same text.
- **Signals compile the inner function only.** The rebuilt wrapper carries the same quantities; a wrong rebuild would be refused at every run entry (R/strategy-identity.R:113–114).
- **The evaluation boundary is respected.** The enclosure stays locked with base as parent, and compiled code is standard R evaluation. The constructs where bytecode can diverge (`assign`, `eval`, `get`, frame access) are already Tier 3.
- **The probe's inputs are right.** `call-probe.R verify` uses the same book, rule text, parameters, seed, opening and cost as the spike's script case, so the frozen digest is the correct reference. The digest is blind to compile state by design; the correction witness is `stopifnot(compiled(f))` at call 1 (call-probe.R:46), which would fail on `da9abdd0`.
- **The product change equals the spike's `admit.patch`** apart from the comment, so the spike's five-shape and worker observations transfer to the extent the base tree is the same.

## Optional observations (none blocking)

1. **No suite witness for the correction** (tests/testthat/test-strategy-provenance.R:58–62).
   - Workflow: small sourced strategies on run, fold and sweep.
   - Consequence: the new test also passes on the parent commit, so removing the compile later leaves the suite green and brings the per-call slowdown back unnoticed.
   - Its second assertion compares a record derived before the rebuild, so it does not exercise the rebuild.
   - Promise: the M1 1.000 target. The dev probe is the only guard.
2. **`ledgr_pulse_snapshot()` now compiles a strategy it never calls** (R/pulse-snapshot.R:236–239, via R/experiment.R:362).
   - Workflow: interactive pulse inspection.
   - Consequence: a small added cost with no benefit, outside the registered cells and unmeasured.
   - Promise: M1 "every comparable operation". This is a maintainer call.
3. **Signal construction gains a second settings check and wrapper build** (R/strategy-identity.R:91–93). This lands on the path where first setup is already an open M1 concern (spike README:72).
4. **Compile errors would surface unclassed** (R/strategy-identity.R:92,95). Explicit `cmpfun` has no fallback, unlike the JIT. I have no reproducer and did not pursue variants.
5. **`compiler` is not declared in DESCRIPTION.** This matches the existing use at R/fold-loop.R:1225 and adds no new class of dependency.

## Correction readiness versus WS90 close

- **The recorded window measures a different tree.** The LDG-3385 evidence (tickets.yml:24971) names `22613550`. The ticket requires rerunning affected evidence after a correction (24937), while `timing_admission` authorises no new gate attempt. Close needs a maintainer disposition.
- **The registered small-rule cells now favour the candidate.** In the harness scope, plain and transition stayed interpreted on both arms (bench README:1632–1634). After this patch only the candidate is compiled there, so a ratio at or below 1.000 in those cells can hide per-pulse cost.
- **Construction cost is not settled.** The spike had two pairs at one-tick resolution, and transition against base was 54.67 → 55.33 ms. The separate report of helper-specific cost is still owed.
- **H1 remains FAIL.** Retained bytecode adds a little memory (the invariant grew 105,888 → 124,408 bytes in the spike), and wire bytes were never measured.

## Verification limits

- I did not reproduce the 1/25/70 compiled calls, the handoff, the 57-output debug comparison or the full suite, which is still in progress.
- I could not confirm that `R/` at `da9abdd0` equals `22613550`; only the reviewed diff was inspected.
- Compiled state on schedule, walk-forward and promotion paths, and on workers at this commit, is by reasoning plus the spike fork.
- R compiler and `R CMD check` behaviour is from knowledge, not execution.
- `timing_admission` landed in the same commit as the code. The maintainer should confirm it records their decision when rereading the brief and this response together.

## Executor disposition

- Keep the executable bytecode check in the development probe. It fails on
  installed `22613550` at call one and passes on `e4c46f11`. The package
  assertions cover exact output and recorded quantities. They cannot detect
  an interpreted callable. No product hook or suite inspection of function bodies.
- Confirmed one explicit compile for snapshot-form pulse inspection and zero
  for inspection of an existing experiment. The two unscored comparisons
  against fixed base showed no adverse direction. Keep this existing action
  under M1. No special inspection path. Retain the checked signal constructor
  and keep its cost in ordinary setup. No waiver for the first-use question.
- No supported compiler failure was demonstrated. Keep diagnostics visible.
  R ships `compiler` as a base package. Windows package checks reported OK.
- Git comparison found no changes under R, src, DESCRIPTION or NAMESPACE
  from `22613550` to `da9abdd0`. The executor also tested installed
  `e4c46f11` directly, including two workers and fresh trusted re-admission.
  See [the admission evidence](../../../dev/bench/v0_2_3_cut52_helpers/README.md#ws90-admission-correction).
  No new timing or H1 gate. Prior results remain tied to their measured tree.
