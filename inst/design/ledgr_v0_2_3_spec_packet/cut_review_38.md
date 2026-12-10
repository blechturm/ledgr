# Cut 38 draft review, round 1

Independent clean-context Claude CLI (Opus, high effort), 2026-12-10.
Mode: Type 1, independent input check and cut grain check.
Reviewed release/v0.2.3 c3e0d4af plus the initial Cut 38 documentation diff.
Verdict: **CHANGES_REQUIRED**. No unresolved product or oracle design choice.

The review confirmed a single scoped ticket, separate installed Sharadar
and dense run/sweep cells with no pooling, an active feature pin on both
arms, existing feature-engine provenance, preserved cutoff/overwrite/
terminal/refusal behavior, and diagnostic-grid work after the reprofile.

| Finding | Required patch |
| --- | --- |
| F1, high | Name the likely timing miss in the measured inputs and macro plan. The 195/320 ms savings (5.83%/9.72%) are for feature prep only, 186/271 ms versus unchanged control. Control itself was 46 ms faster in paired medians (5/6) and 42 MiB lower in phase peak; the combined arm's 41 MiB decrease is inside A/A noise. The 9.10 s Cut 36 run needs about 455 ms (5%); 271-320 ms implies 3.0-3.5% if nothing else moves. |
| F2, medium | Bind revert on a miss, tie, contradictory record or output/harness difference. Use per-cell paired-median working-set rise versus median absolute A/A peak difference as the return trigger, not a prior memory waiver. On revert reuse the baseline record without NEWS/WS3 or retained-candidate reruns; review either retained reprofile or revert. |
| F3, medium | Name the comparison path as canonical under the manual's fast-path rule; prove contiguous integer indices, require a registered differential for NA/errors and edge indices, record the exit condition and a row next to M-7 in the history representation map. A contiguous-only domain change is not part of this proposal. |
| F4, medium | Witness all three faults: an inclusive end visible despite precedence, raw first terminal start different from the resolved mask, and an endpoint/length-only contiguity proof fooled by repeats and reordered columns. |
| F5, low | Pin baseline c3e0d4af, installed product f147b19b, engine 09e335e5. |
| F6, low | Route but do not perform the diagnostic-grid measurement in LDG-3334. |
| F7, low | Name ledgr_precomputed_engine_mismatch, keep the changes inline unless the maintainer approves a binding change, and use the exact rounded A/A peak figure (47.5 MiB). |

**D1, before acceptance.** The inherited 5% end-to-end keep bar is a
sound rule but the measured candidate projects to a miss. Choose
(a) keep the gate and authorize measuring a likely revert, (b) set a
new Cut 38 keep threshold explicitly before preregistration, or
(c) defer this candidate and proceed to the diagnostic-grid
measurement. Reviewer recommends (b) or (c). A feature-only win is
not grounds to mark an end-to-end failure as passing.

The reviewer read AGENTS.md, the draft, Cut 36/37 records, the manual,
representation rows M-7/L-5/T-2, the relevant contracts, both helpers
and their callers, and identified the bound list and loop_expand().
It independently recomputed the timing and peak statistics from 24
aggregate slots and checked rotated arms and equal output digests.
It did not run code or verify Git equality/census counts, open per-arm
logs or private inputs, edit files, implement or benchmark.

Draft author applied F1-F7 and independently checked the R/src Git
equality and aggregate census. The maintainer chose (b) on 2026-12-10:
2.5% on the short-window Sharadar run for Cut 38 only, before
preregistration. The noise, other cells' no-regression, parity, memory
and miss/revert rules are unchanged. Focused confirmation follows.
