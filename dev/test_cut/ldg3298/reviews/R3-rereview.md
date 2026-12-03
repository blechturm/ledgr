CHANGES_REQUIRED

| Earlier finding | Status and evidence |
| --- | --- |
| R3-1 | fixed: LTB-0185 restores `ledgr_feature_map(px = close_feature)` against the recorded `map_concrete_close` refusal. |
| R3-2 | not fixed (partial): LTB-1929 is unconditional and LTB-1743 checks built-ins without TTR. LCL-1937 still has only the skipped-without-TTR LTB-1937; LCL-1720's TTR witnesses still lack the requested execution disposition. Both responses correctly leave that decision open. Obtain the maintainer's explicit disposition; the fix briefs do not supply it. |
| R3-3 | fixed: LCL-0065 names LCL-0520 plus LCL-1917, with real sizing and signal assertions; LTB-0484 again declares the full LCL-0474 scope, including duplicates, positional fallback, empty input and three scales. |
| R3-4 | fixed: LTB-1919's mapping assertions are fast again; the durable run is separately declared by review block LTB-1939. |
| R3-5 | not fixed (partial): the cited N4/N6 blocks now use recorded refusals. However, C:/Users/maxth/ledgr-wt/l98-rev/tests/testthat/test-context-indicator-computation.R:107 still checks only the missing-registry-name class, despite a non-`none` pin record (`get_missing`). Registry-dependent text explains the mismatch but is not an authorized exception. Isolate and restore the registry state and compare the recorded literal, or obtain an explicit disposition. |
| R3-6 | fixed: the headers now name existing integrated files; the cited blocks contain the promised neighbouring assertions. |
| R3-7 | not fixed; stopped reason holds: the product is frozen and the namespace oracle is unchanged. The prescribed fresh-process invocation still fails at C:/Users/maxth/ledgr-wt/l98-rev/tests/testthat/test-strategy-reproducibility.R:32 because preflight loads `tools`. Obtain the outstanding maintainer disposition or separately authorize the product correction. |
| LCL-0112, LCL-0538 narrowing census | accepted by decision: FIX_BRIEF_2 decision 1, maintainer 2026-12-02; both ledger notes record acceptance. |
| LCL-0096, LCL-0426 narrowing census | accepted by decision: FIX_BRIEF_2 decision 1, maintainer 2026-12-02; both ledger notes record acceptance. |

1. R3-N1 (minor) — C:/Users/maxth/ledgr-wt/l98-rev/dev/test_cut/ldg3298/ledger/N6.csv:64 and :68. The cross-bundle absorption evidence names the wrong declarations. LTB-0531 declares LCL-0521, not LCL-1183; that surviving claim must be `kept`, not absorbed. LCL-1172 is declared by LTB-1190, not LTB-0100. Reconcile these rows with F3's ledger and name the actual assertions (including LTB-1194/LCL-1183 only for the durable scheduling portion).

Round 2 drops no inspected case or oracle and makes no further profile moves. The new shared fixture issues independent copies with deferred cleanup. The maintainer-prescribed review comments follow FIX_BRIEF_1 decision 2.

Verification: all seven N4 files and N6's supported-surface, outputs, activation, facts and provenance files pass with debug off/on against the installed build. The separate fresh-process reproducibility check reproduces R3-7. The fact-inspection file was inspected statically; its child probe would invoke the prohibited pkgload path.
