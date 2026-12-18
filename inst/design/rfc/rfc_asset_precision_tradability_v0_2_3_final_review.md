# WS10 precision synthesis: independent final review

2026-12-11. Type 1; clean-context Codex session, independent of the
Claude synthesis author. Coordinating-agent drafted brief under the
maintainer's instruction to obtain final review. Initial verdict:
**CHANGES_REQUIRED**, with no Type 2 findings. The review did not
edit artifacts before returning its findings.

| Finding on the initial draft | Evidence and correction applied |
|---|---|
| F1: search set and zero budget omitted | Windows R confirmed a subnormal witness where `A/P` is in range but `g(K+1)*P` still appears affordable, and a positive grid point can appear free at zero budget. Section 3 now binds both maxima to `[0,K]`, the represented quotient bound and exact zero-budget target/hold. |
| F2: ambiguous inputs and exits | `strategy-helpers.R:656-708,770-781` provides the scaled weighted allocation or named add amount and existing validation. Section 3 pins those, recognizes that P3 sees the post-risk target, and separates an exact-zero target from a guaranteed fill. |
| F3: cut checks could not attribute economics | Section 5 now separates the price arms and the same-snapshot sizing control, admits causal cash effects on other instruments, pins both importer lanes/direct seal and Windows/Ubuntu, and retains the native held-delta, skip and lifecycle witnesses. |
| F4: execution identity and retired rounding seam | Same-snapshot exact-price economics need an explicit native identity/version disposition. Sections 1 and 5 require it without changing Rule 5. Section 6 names affected contract groups, the resolver option and its test users; the header now says stage 7. |

Clean on initial review: existing fee basis/order, unchanged volume and
action threshold, the synthetic arithmetic evidence boundary, and the
private final-core replay still due. No private data or workload opened.

## Focused confirmation

**PASS.** F1-F4 closed, no new blocker. Independent Windows R rerun
still detects the uncapped search, a positive quantity appearing free
at zero budget, and the nominal held-add overspend. No reviewer edits
or private workloads. Maintainer acceptance is next.
