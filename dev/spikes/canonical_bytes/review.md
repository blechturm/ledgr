# Spike 3 · Independent execution review

**PASS. Red supported under the [comparative rule](charter_v2.md#L116-L131).
No blocker.** Fresh Claude CLI Fable 5.2, high effort, Type 1 round 1,
2026-12-22. Condensed by Codex from the review of `c4393f9c`. The
maintainer accepted the Codex-drafted [framing](../../../inst/design/rfc_cycle.md#briefs)
on 2026-12-22. The brief asked
whether the evidence supports the verdict and what the RFC may infer.

**Reproduction.** Claude reran [check.R](check.R), the gutted writer
and [profile](profile.R). All four CSVs reproduced. The gut exited 1
at [pairs.csv](evidence/pairs.csv#L17) lines 17, 89, 161 and 233. Unequal
orders with different trades produced equal bytes and hashes. All 288
original pair comparisons agreed on equality. Only direct versus grid
was equal. Call counts and sizes matched. The observed run took 690 ms,
the eight-candidate workflow 1,152 ms. The median broad encode-plus-hash
gap was 0.42 ms, about 0.06% of that run. [Original observations](cost.md)
were 606 ms, 989 ms and 0.51 ms respectively.

## Nonblocking findings

1. **F1 · Partial cost estimate.** Only 40 of 121 [sweep lookups](cost.md#L19-L29)
   were priced. The other 81 requests covered 34 keys. Direct writes also
   fall outside the trace. Assigning them a quantity cost would be a
   sensitivity illustration only. Their actual costs remain unknown.
2. **F2 · Debug on.** [The runner](runner.R#L9) enables debug before
   [package load](../../../R/ledgr-package.R#L74). Counts and workflow
   percentages cannot establish production performance.
3. **F3 · Scale.** [Cut 43](cost.md#L3-L9) supplied a synthetic benchmark
   universe, 100 short IDs and one sweep size. No 1,000-candidate or
   [cache reset](../../../R/config-canonical-json.R#L54-L57) result follows.
4. **F4 · Reproduction scope.** [Each invocation](worker.R#L80-L92)
   builds its own first-process reference. The CSV retains lengths and
   equality results. A consistent same-length byte change across invocations
   could go undetected. Claude suggested recording the existing digest.
5. **F5 · Domain.** Limit the claim to nine admitted plain inputs.
   [JSON](writers.R#L12-L17) and [native](../parameter_identity/encoding.R#L13-L20)
   differ on classes outside that domain.

## NEEDS_TYPE_2 · RFC handoff

6. Decide how to admit [Latin-1 text](evidence/admission.csv#L10) equal
   in R to admitted UTF-8 text. Today's refusal precedes both writers.
7. Decide how to replace [remaining consumers](dependencies.md), including
   external metadata, provenance input and store validation. This result
   addresses retaining the dependency solely for identity.
8. Treat the usefulness of human-readable hash inputs as a design choice.
   This experiment measured no inspection benefit.

**Limits and recommendation.** One formatter, locale and Windows setup.
No debug-off or raw byte comparison against the freeze, independent build
audit or exhaustive dependency trace. Codex separately verified the commit,
pair counts and matching profile CSVs. Claude recommends accepting the
bounded verdict, tightening the record and closing without another round.

**Reconciliation by Codex.** [Cost limits](cost.md) address F1–F3 without
extrapolation. F4 adds the existing digest to each observation. The repeat
and negative check are recorded in [the inventory](README.md#reconciliation).
F5 limits the claim to nine plain inputs. F6–F8 return to the
[seed](../../../inst/design/rfc/rfc_native_representation_v0_2_3_seed.md)
in Sections 3, 7 and 1 respectively. This closes the execution review.
