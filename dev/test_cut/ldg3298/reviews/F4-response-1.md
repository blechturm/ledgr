F4-1: fixed - restored the original economics:584 input and every exposure/basis/prefix/clock/stop-row literal in test-fold-availability.R, LTB-0064; corrected the ledger and block-specific fault credits.
F4-2: fixed - restored fast LTB-1237, LTB-1246, LTB-0217, LTB-0454 and LTB-0228; durable arms have separate review blocks/claims, and the report names every remaining qualifying move.
F4-3: fixed - LTB-0034 again checks MODELED print()/summary() for live and reopened runs on the original dividend input, plus the original API/source checks.
F4-4: fixed - removed availability_v201_membership_fixture and the unused availability-file pit_consistency_stored definition.
F4-5: fixed for owned definitions and literals; shared-helper references stopped at the ownership boundary - renamed pending-dividend, fractional-lot, dated-action and availability scenario/inspection helpers and historical run/source IDs; unowned shared-helper references are listed below.
F4-6: fixed - both fold headers now name real per-file neighbours and existing blocks; ca_day again states the pin calendar's input shape.
F4-7: fixed - LTB-1233 explains every normalization and again rejects a perturbed scenario-summary diagnostic count.
F4-8: fixed - LCL-0064 has the consistent absorbed end LCL-1218, LCL-0019 is kept at F2 LTB-0023, and owned scopes are single sentences without repeated titles or ticket words; two additional F5 re-registration handoffs are stopped below.
F4-9: fixed - applied the accepted disposition using fix brief decision 5, removed LTB-0068 and its empty legacy file, and recorded LCL-0067:narrowed>LCL-0041 with the exact lost checks below.
F4-10: fixed - restored the original kept validator regexp/class and class-only checks in LTB-1202/LTB-1204; recorded fixtures were not edited.
N5-6 (F4 portion): fixed - replaced every generic moved-block profile comment with that block's actual work and removed the markers from restored fast blocks.

For the integrator

- Decide the narrowing table below once for this review round, as FIX_BRIEF_1.md decision 5 requests.
- Rename inherited availability_v201_* helpers and ledgr.v201.* option keys consistently in the unowned helper-availability-v0-2-0-1-references.R and helper-availability-v0-2-0-1-witnesses.R, then their callers. F4 renamed all owned definitions, but the brief prohibits editing these shared helper files. Frozen fixture names, literal engine metadata and the spike_arm absence oracle remain unchanged.
- Fast timing exceeds the 1.5 s budget at 5.730/4.890 s after the required restorations; the report supplies file clocks and remaining review moves.
- Finish the accepted F5 re-registrations for LCL-0043/LCL-0051/LCL-0058 at LTB-0169 and LCL-0044/the memory clause of LCL-0058 at the replacement for absent LTB-0137. The integrated registry has none of these claims, and LTB-0169 currently interrupts before its disposition. F4 cleared the false kept labels in recovery:101/:154 and stopped those end states without editing F5's targets.
- Claims-index command result: passed on the final integrated tree; the generated view is left for the integrator to regenerate.
- Verification: all final fast blocks pass off/on; full files pass off/on as detailed in the report; refreshed fault preview detects 48/48 combined conditions. No product changes and no commit.

| Old claim | New claims | Clause removed from that claim | Evidence retained |
| --- | --- | --- | --- |
| LCL-0067 | LCL-0041 | Query/decode-once counts, parent-only preparation and source-shape checks | Three empty-report cases in LTB-0052; mixed-acquisition values already there; internal-shape assertions removed by the accepted disposition |
| LCL-0217 | LCL-1263 (fast), LCL-1258 (review) | Planner and composition clauses now have separate scopes | All planner corner cases in fast LTB-0217; complete and stopped composition boundaries in review LTB-1265 |
| LCL-0226 | LCL-1267 (fast), LCL-1259/LCL-1260 (review) | Cash-prefix/reopen/rerun and quantity/bar-native clauses now have separate scopes; the obsolete promise of a bar-native thrown class is not repeated | Original cash-prefix assertions in fast LTB-0228; original quantity/bar-native assertions in LTB-0451/LTB-0452 already expect INCOMPLETE |
| LCL-0463 | LCL-1259, LCL-1260 (review) | Report-only exercised counts and strict zero counts now have separate scopes | Report-only counts in LTB-0451; strict zero-choice counts in LTB-0452 |
