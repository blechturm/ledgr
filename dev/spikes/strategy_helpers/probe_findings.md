# Can another R process run the same research functions?

**Red for reliable reuse on Cut 51.** A strategy classified as self-contained
bought two shares for its author and one after trusted recovery. Two-worker
and serial sweeps also disagreed. This pre-RFC probe changes no product code.

## Evidence

Windows, installed ledgr 0.3.0 at `1ededc25`, R 4.6.1, DuckDB 2.0.1, mirai
2.7.4, `LEDGR_INTERNAL_DEBUG=1`. [Ten strategies](session.R) used four demo
series on 25 synthetic sessions with three decisions. The [script](research.R)
limits a trade toward a target and fits a fixed two-block, damped Schur
complement estimator on causal return history. This tests composition,
not optimizer accuracy or performance. The same script built two temporary
personal packages differing in version and one private step limit.

1. **A name can hide a different function.** The author's `weights(x)` doubled
   `x$weights`. Preflight accepted the name as Tier 1. With `weights = 1`,
   all three recipient sessions saw two shares on the stored
   run and on same-ID reuse. Fresh execution under a new ID bought one
   with identical strategy and config hashes and no tier warning.
   [Two-worker sweeps](evidence/sweeps.csv) silently diverged from serial.
   Preflight recognises exported names before checking the actual binding
   (R/strategy-preflight.R:285-290,777-793). Execution calls the supplied
   function (R/strategy-provenance.R:25-30). Recovery binds the export,
   here `stats::weights` (R/strategy-extract.R:267-280). Fingerprinting
   captures free variables, not these call targets (R/determinism.R:137-171).
2. **Inline worked.** The [author](evidence/author.csv) bought 2/2/1 shares.
   Inline source survived the move. A nested edit changed both hashes and
   fills to 1/1/1. [Controls](evidence/controls.csv) compare equity, fills
   and diagnostics by column excluding run ID. Sourced calls by name,
   a captured function and visible nested `<<-` were refused before registration.
   Putting a function in a global list passed Tier 2 and ran locally.
   Workers lacked the list and the recovered strategy failed preflight.
3. **A package moved the dependency outside the file.** The packaged
   transition and estimator matched serial sweep equities on workers and
   reproduced with the [same package](evidence/same.csv). [Without it](evidence/absent.csv), default
   source inspection and completed package-run reuse worked. New executions
   failed at the first decision. With [0.1.1](evidence/changed.csv), a new
   run bought 1/1/1 under the old hashes. The untouched estimator still
   matched. A [retry](evidence/retry.csv) of the actual failed transition
   completed with 1/1/1 under the same config. Preflight named the package
   for workers, but stored dependency versions omitted it
   (R/strategy-provenance.R:104-118,167). Tier 2 warns about external state
   and assigns version parity to the user (inst/design/contracts.md:2442-2446).

## Reproduce and interpret

From the repository root with this build on `R_LIBS`, run
`Rscript --vanilla dev/spikes/strategy_helpers/check.R`. It reruns
[probe.R](probe.R) in scratch, guards package scope and reproduced all seven
CSVs. Append `--gut` to remove only the author's masking function in scratch.
The checker exited 1 on five CSVs, only the masked rows changed, and worker
and recovery differences vanished. No ledgr package files changed.
Fresh recipients open closed copies without sourcing the script. Only the
synthetic probe strategies are deliberately recovered with `trust = TRUE`.

**RFC input.** Resolve actual function bindings consistently before claiming
Tier 1. Test declared nested functions, worker lookup, package version policy
and failed retries separately. Preserve inspection without dependencies.
Same-ID reuse alone cannot demonstrate reproducibility. No bundle API,
walk-forward, second host or arbitrary closure recovery was tested.
