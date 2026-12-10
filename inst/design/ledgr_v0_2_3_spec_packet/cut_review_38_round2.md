# Cut 38 focused cut review, round 2

Independent clean-context Claude CLI (Opus, high effort), 2026-12-10.
Mode: focused Type 1 on F1-F7, D1 and regressions from the draft patches.
Reviewed release/v0.2.3 c3e0d4af plus the amended packet-only draft.
Verdict: **PASS_AFTER_PATCHES**. This is not maintainer acceptance.

| Item | Confirmed |
| --- | --- |
| F1 | The prototype figures are feature preparation only, and the 3.0-3.5% end-to-end projection is labelled as such; Cut 36's 5% would need about 455 ms at the 9.10 s median. |
| F2 | A failing gate reverts, keeping after a miss needs a new disposition, and a memory rise over the same-cell A/A trigger goes back to the maintainer. The close review covers either retention with a reprofile or a recorded revert. |
| F3 | Canonical fallback, exact differential, exit condition and history representation map are specified; N1 below makes the test route explicit. |
| F4 | All three witnesses must detect their faults: inclusive end, raw terminal start and a weakened contiguity proof. |
| F5 | Baseline c3e0d4af, installed product f147b19b, existing engine 09e335e5, and changed-engine check are named. |
| F6 | Diagnostic grid is named only, with measurements after the reprofile and cut disposition. |
| F7 | Exact mismatch class, inline helper boundary and 47.5 MiB A/A figure are recorded. |
| D1 | Cut 38 alone binds 2.5% paired median wall-time saving before preregistration, also beating same-cell A/A noise. The other cells, parity, memory and miss/revert rules are unchanged. This is not a forecast pass or a waiver after measurement. |

**N1 (low).** The ticket names an inline canonical fallback and an exact
differential but did not say how the test can exercise both paths for the
same observations. Insert after the edge indices in LDG-3334 acceptance
item 1:

> It reaches the inline canonical path on the same observations through
> a non-contiguous request (the reversed request, or the request with one
> observation repeated, as for n = 1), then restores the order or drops
> the repeat; no new argument, option or helper selects a path.

The reviewer read the standing instructions, both functions, Cut 36's
gate, the amended packet, the manual and representation map, and the
aggregate summary. No timings, per-arm/private logs, edits or commits.
No other findings. The draft author applied N1 as written.
