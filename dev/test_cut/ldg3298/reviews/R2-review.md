CHANGES_REQUIRED

R2-1 (major) — C:/Users/maxth/ledgr-wt/l98-rev/tests/testthat/test-fold-finalisation.R:947. LTB-0481 absorbs LCL-0208 but executes only the gapped flat_test_state layout. The old LTB-0208 also required DONE for overlapping and reverse-ordered layouts. Rejecting either now passes, and the absorbing scope explicitly drops them. Restore both layouts and their session/fold assertions; record this unreported narrowing.

R2-2 (major) — C:/Users/maxth/ledgr-wt/l98-rev/tests/testthat/test-fold-finalisation.R:1553. Absorbing LTB-0166 changes BBB's final close from 40 to NA. Its day-7 freeze exit and literal equity curve ending at 1344 disappear; LTB-0173 instead ends at 1388 with BBB still frozen. LTB-0169's different restart cannot preserve that independent oracle. Restore the original seven-session case and restart comparison, or retain its detector pending a decision. F5 does not report this loss.

R2-3 (major) — C:/Users/maxth/ledgr-wt/l98-rev/dev/test_cut/ldg3298/ledger/F5.csv:46. LCL-0171 is absorbed into LCL-0278, whose LTB-0280 injects fill/handler failures without any terminal facts. It cannot detect swallowing an error in terminal-mark preparation, or changing cash/lots before DISPOSITION append, which the removed LTB-0171 checked. NEEDS_TYPE_2: the accepted re-registration input is not equivalent. Retain the former witness until the maintainer settles that mapping.

R2-4 (major) — C:/Users/maxth/ledgr-wt/l98-rev/dev/test_cut/ldg3298/ledger/integrator.csv:7. The integrator absorbs LCL-0043/0051/0058 into LCL-0169 and LCL-0044/0058 into LCL-0278 by growing scopes. LTB-0169 interrupts on January 3 before its January 5 disposition (test-fold-finalisation.R:1425); LTB-0280 never produces DISPOSITION. Neither proves interruption/failure after that event, and the latter never checks a failed candidate's retained returns or a disposition-bearing sibling. These are integrator claim edits, not author assertions. NEEDS_TYPE_2 for the accepted re-registration inputs; keep the smallest original witnesses pending correction.

R2-5 (major) — C:/Users/maxth/ledgr-wt/l98-rev/tests/testthat/test-derived-state.R:104. LCL-0072's accepted re-registration, completed by the integrator, points to private ledgr_rebuild_derived_state(). The removed public-wrapper test required positions/cash/pnl/equity_curve, two universe-position rows on an empty ledger, and three persisted equity rows. The replacement asserts an empty private position vector and never calls that wrapper; dropping its zero-position rows or pnl field can pass. NEEDS_TYPE_2 for this equivalence assumption. Retain the small public witness until its distinguishing assertions have a real owner.

R2-6 (minor) — C:/Users/maxth/ledgr-wt/l98-rev/tests/claims.yml:1257. LCL-0034 is recorded wholly absorbed into LCL-0258, whose scope covers marker refusals, excluding the surviving current-catalogue validator boundary and zero-write assertions. Similarly LCL-0202 ends only at LCL-0809 although terminal-evidence validation lives under LCL-0810. The assertions exist, but these absorption records do not cover the old scopes. Record all actual absorbing claims and scopes; identify the intentionally removed catalogue-count clause separately.

R2-7 (minor) — C:/Users/maxth/ledgr-wt/l98-rev/tests/testthat/test-persistence-durability.R:18. N2 declarations omit faults throughout, including blocks credited with registered detections in its preview. For example LTB-0012 defaults to no faults despite its seven credited faults. The declared fault metadata therefore disagrees with the evidence. Populate it from the verified per-block detections, excluding reported losses.

R2-8 (minor) — C:/Users/maxth/ledgr-wt/l98-rev/tests/testthat/test-execution-identity.R:15. Its Not tested here pointer names deleted test-canonical-json-byte-format.R; test-risk-model.R:15 and test-fold-risk.R:13 likewise name deleted test-risk-config.R. Replace them with test-json-durable-bytes.R and test-execution-identity.R. Also remove the bundle attribution at execution-identity:11 and budget narration at fold-finalisation:1546; they violate the required comment form.

R2-9 (note) — C:/Users/maxth/ledgr-wt/l98-rev/tests/testthat/test-persistence-telemetry-and-recovery.R:124. LCL-1527 declares contract-strategy-reproducibility, which specifies tiers/preflight rather than the unused collapse wrapper's settings. N2 explicitly acknowledges the absent contract clause. NEEDS_TYPE_2: settle that accepted keep's authority before counting it as contract coverage; an unrelated anchor does not resolve it.

| Claim | Clause lost or omitted from absorption | Block | Named in report? |
| --- | --- | --- | --- |
| LCL-0208 | Flat-state overlap and reverse-order success | LTB-0208 -> LTB-0481 | No |
| LCL-0166 | BBB's second resumption, original equity oracle and restart case | LTB-0166 -> LTB-0173 | No |
| LCL-0171 | Terminal preparation failure preserves committed account state | LTB-0171 -> LTB-0280 | No |
| LCL-0043 | Durable recovery after a disposition already occurred | LTB-0054 -> LTB-0169 | No |
| LCL-0051 | Same exactly-once disposition recovery/reopen witness | LTB-0054 -> LTB-0169 | No |
| LCL-0044 | Post-disposition memory failure discards artifacts and spares sibling | LTB-0055 -> LTB-0280 | No |
| LCL-0058 | Both post-disposition recovery/containment halves | LTB-0054/0055 -> LTB-0169/0280 | No |
| LCL-0072 | Public reconstruction shape and empty-ledger universe positions | LTB-0072 -> LTB-1311 | No |
| LCL-0482 | Explanation performs no JSON parse | LTB-0491 -> LTB-0490 | Yes, F5 |
| LCL-0531 | No strategy-intent JSON helper; typed-row clauses absent from absorbing scope | LTB-0541 -> LTB-0259 | No |
| LCL-0034 | Catalogue-count bounds removed; validator/zero-write clauses omitted from absorbing scope | LTB-0039/0040/0041 -> LTB-0260 | No; count removal named in ledger |
| LCL-0202 | Terminal-evidence validation omitted from absorbing claim; still tested by LCL-0810 | LTB-0202 -> LTB-0809 | No; second detector named in ledger |
