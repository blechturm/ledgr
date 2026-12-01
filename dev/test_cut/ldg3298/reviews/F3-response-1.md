F3-1 - fixed: Lazy/accessor and strict-series fixtures stay fast in LTB-1188/1189. LTB-0100 keeps one-run parity and fn-only preparation fast. Pure reads, quantities, construction/query counters and document/inspection checks stay fast in LTB-0089/0117/0531/1192; paired multiple-run comparisons alone are review in LTB-1191/1193/1194/0091. Every split scope/profile narrowing is in the table; see test-fold-context.R.

F3-2 - fixed: Added readable feature-name preparation to the same mocked counter set, expecting one for the run and two for the sweep: `test-fold-context.R:820` (LTB-1163).

F3-3 - fixed: Deleted test-history-integrated-proof.R / LTB-0411; ledger ends LCL-0401 at accepted F4 re-registration LCL-0031 / LTB-0036, with the unsupported split clause explicit in the narrowing table.

F3-4 - fixed: Claim scopes and ledger assertions now describe actual checks; retained the cheap construction refusals and schedule counters in `test-fold-context.R:1197` (LTB-0531). Every removed clause is in the narrowing table; no absent formals/source scan is credited.

F3-5 - fixed: Corrected block rules and claim sources for facts, substrate/counts, walk-forward and worker staging. LTB-0531 uses contract-availability-disclosure (pure query at contracts.md:1302), with contract-execution-decision-and-fill-contexts in the header (explicit inputs at :696); contract-config-construction describes internal config construction, so it is not the rule checked here. The dividend proof is deleted.

F3-6 - fixed: Merged ordinary restart into LTB-1159 and fn-only preparation into LTB-0100. LTB-0084 and the document/inspection portion of old LTB-0091 retain a profile stop: their cheap assertions stay fast while target LTB-1128 is review. The several-run callback portion is explicitly separated in review LTB-0091; see test-fold-context.R and ledger/F3.csv.

F3-7 - fixed: Reduced the substrate merge to owner/limit refusals, masks and literal answers; discarded repeated count campaigns. Consolidated history-identity refusals on the existing payload/strategy in `test-fold-preparation.R:1374` (LTB-0301). Split fixture setup out of LTB-1128; its remaining distinct retained-buffer and candidate inputs keep their own independent oracle.

F3-8 - fixed: Removed copied print-layout assertions from `test-pulse-context-accessors.R:183` (LTB-0094).

F3-9 - fixed: Removed duplicate_bars, round_trip, the singleton loop and unused local helper values; the attached strategy is now asserted. Shared entrance/foundation helpers have one F3 definition in helper-shared-fixtures.R; callback capture uses one function. Blank runs removed.

F3-10 - fixed: Ledger assertion cells for LTB-0123/0265/0302/0531 describe actual expectations; narrowing notes identify removed checks.

F3-11 - fixed: Renamed historical identifiers/run IDs throughout the seven files, retained the independent live-buffer-leak reason, repaired split fixture literals and wrote a true workload reason above each review/heavy marker. Equivalent existing history helpers live under plain names in the F3 shared section.

F3-12 - fixed: The header points to test-context-strict-features.R; LTB-0304 and LTB-0409 are reference, LTB-0298 invariant, with matching claim oracle classes.

F3-13 - fixed: context_config directly calls the committed run's ledgr_config builder. LTB-0287 is fast because it executes no run. The report names each lost old fault detection for it and LTB-1106.

F3-14 - fixed: Strict-series scope is separate at `test-fold-context.R:1391` (LTB-1189); worker claims each describe their own entrance; LCL-0285 is kept on the precompute donor row and LCL-0295 explicitly covers the history-identity refusals.

F3-15 - fixed: Recorded the reused_lookup losses for all six named blocks in reports/F3.md; cumulative preview retains genuine other detectors. Run 2 remains the confirmation step.

F3-16 - stopped: Fast budget remains 17.61/17.33 s against 3.5 s; fold additions are 4,991 lines against 9,805 input lines. Cheap fast assertions stay fast per the binding decision; no rule is dropped to meet either aim. See reports/F3.md for timings and the limiting oracles.

Verification: seven files, 90 blocks, debug 0 and 1, zero failures/errors/skips; clean selected-block preview plus 16 fault conditions; claims generator and whitespace/scope checks pass. No commit.

For the integrator

Apply the narrowing decision once using the table below. LCL-0401's accepted re-registration is F4's LTB-0036 / LCL-0031; F3 does not edit F4's file or enlarge its scope. The other-owner consolidations still stopped in the ledger/report require their receiving owner. The old helper-history-fixtures.R and helper-indicator-history.R remain untouched; their plain-named equivalents used by F3 are in the F3 shared-helper section, so the integrator can remove obsolete old definitions after checking other callers. Regenerate tests/claims-index.md after integration; the delivered generated index passes locally.

| Claim | Clause removed or narrowed | Evidence retained |
| --- | --- | --- |
| LCL-0535 -> LCL-1129 | Fast profile for the durable runtime/inspection and saved-buffer comparison. Its run portion needs several durable executions. | Fixture columns, once-only builds, unforced names/str and accessor refusals stay fast in LTB-1188; readable names prepare once per run and candidate in LTB-1163. |
| LCL-0091 -> LCL-1176 | Fast profile for the several-run callback surface comparison. | Document enumeration and the original inspection-only eligibility witness stay fast in LTB-1192. |
| LCL-0521 (split with LCL-1183) | Its runtime mixed-cadence run/sweep clause moves to a review claim because it requires several durable executions. | Constructor refusals, zero-cash admission, plan disclosure, pre-attached schedules and pure query/cache counters remain fast in LTB-0531; runtime valuation/schedule parity is LTB-1194. |
| LCL-0263 -> LCL-0262 | Removed call-form/formal checks, explicit metric kernel and the three retired condition names; disposition retains only retention refusal. | LTB-0264 refuses the earlier retention schema. |
| LCL-0262 | Stored resume variants for missing/noninteger rule, missing snapshot hash and missing history; the source classifier/self-test moved to its tool owner. | Direct validator variants remain; one persisted older-rule rerun, reopen, telemetry and provenance refusals remain. |
| LCL-0296 | Package/documentation caller census, API-formal census and the old dense-experiment refusal. | LTB-0302 proves P1/P2 only, no durable writes, restricted context fields and experiment versus snapshot-only history. The accepted product supports bar-native experiment inspection. |
| LCL-0123 | Mocked zero realignment count for already aligned signals (oracle pruning, scope unchanged). | Eligible-only warmup, alignment, refusal and is.na-dispatch results remain in LTB-0123. |
| LCL-0401 -> LCL-0031 | Cross-split comparison using adjusted versus as-traded dividend units; the deleted fixture never contained a split. | Accepted re-registration at test-corporate-action-cash.R:259 is now test-fold-corporate-actions.R / LTB-0036, owned by F4. |
| LCL-0288 -> LCL-0324 | Frozen-compiler count equality, per-header application count and the deterministic scaling census. | Random canonical resolver parity, owner/limit refusals and literal masks remain in LTB-0334; the LTB-0335 replacement LTB-0337 separately checks canonical counts, literal status limits and refusal order. |
| LCL-0325 -> LCL-0327 | Equality to frozen BASE status compilers; the disposition requires replacing that undercounting oracle. | Canonical status counts, literal limits and first-family refusal order remain in LTB-0337. |
| LCL-0119 -> LCL-1176 | Eligibility-plane build-once count, absent from its original block too; fast profile for its several-run callback comparison. | Inspection vectors/masks stay fast in LTB-1192; held-only and empty callback planes remain in review LTB-0091. |
