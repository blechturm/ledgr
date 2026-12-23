# Bytecode spike charter, focused Type 2 re-review

Role: record, WS90, LDG-3385. Fresh read-only Claude CLI Fable 5.2
session at high effort. Condensed by Codex from the independent response.
Status: under review. Round 2 of 2. Maintainer disposition required.
Authority: Codex drafted the brief at the maintainer's request. The
[framing](../../../inst/design/rfc_cycle.md#briefs) remains provisional.
The question was whether [revision 2](charter_v2.md) resolves the
[first review](charter_review.md) and is ready to accept before execution.

**REVISE, one bounded change.** Claude found F1–F4 answered. The
separate fixed-base cost comparison respects M1. Direct observation
and contemporary controls replace an imprecise historical target.
Compilation points and diagnostic handling are explicit. The child
environment control distinguishes new setup work from a shift in cost.
The optional probe, scope, build label and role recommendations are covered.

## B1. Drop or justify compilation at trusted recovery

The first review suggested two compilation sites. On tracing the
published rerun, Claude now recommends **admission alone**. The user
passes the recovered function to a new experiment
(`vignettes/reproducibility.qmd:216-233`). Admission reconstructs its
own callable (`R/strategy-identity.R:12-35`, `R/strategy-definition.R:153-156`,
`R/signal-strategy.R:214-221`, `R/experiment.R:362-363`).
The extra compile in `charter_v2.md:32-37` would charge trusted recovery
and discard that work before fold execution. The approximate 1.68 ms
historical difference on trust_plain and 0.70–0.85 ms standalone plain
compile are from separate measurements. They cannot establish net cost.
If retaining the second site, name its distinct supported use and judge
it separately. Otherwise observe recovery without requiring bytecode
there and check the re-admitted callback in the rerun (lines 73–76).

**Optional recommendations.** Require evidence of a direct-call benefit
beyond same-state variation. Report first and repeated warm construction
separately. Declare setup resolution in advance. Preserve the disposable
diff and build procedure. Confirm the pairwise reading of the protocol.
Add a diagnostic case only if observations warrant one.

**Limits.** Claude inspected source and reports only. It did not run R,
read private files, check installed builds or verify compiler or daemon
behavior. No waiver or third review under the
[spike protocol §7](../../../inst/design/spike_protocol.md#7-review-contract).

**Codex verification after review.** [The handoff probe](probe_handoff.R)
under the [same installed settings](probe_extension.md) gave the same
result for a script, composed transition and inner signal function.
In each case the recovered original was interpreted, the supplied copy
was compiled and the newly admitted callable was interpreted in a
different environment with the same strategy identity. This verifies
discard at construction. No modified fold or worker ran. Recommend B1
with trusted recovery retained as a correctness and cost control.
Revision 2 remains unchanged pending the maintainer's decision.
