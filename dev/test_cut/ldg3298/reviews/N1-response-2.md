# N1 response, review round 2

One targeted speed round preserves all 68 blocks, 67 declared claims and 31 fast / 37 review membership. No assertions, cases or profiles were dropped. No new narrowing is taken. tests/claims.yml needs no round-2 change: the declarations, scopes and promised profiles remain the same.

## Speed

Before and after below are debug-off block seconds from serial full-file checks against the installed build, using the same verifier. They differ from the brief's quiet-host fast-profile census. Unchanged blocks' timing differences are variation; only the described edits receive credit.

| Block | Before s | After s | Change or reason retained |
| --- | ---: | ---: | --- |
| LTB-0252 | 3.23 | 2.33 | Share the empty and failed-commit store schema, retaining distinct snapshot IDs and every count, key, PID and refusal check. The other stores test different identities. |
| LTB-0226 | 2.55 | 2.43 | Unchanged. A two-session input lost context_lost_at_growth reach/detection and was reverted. Keep the fifteen-session execution and both clean/off-session inputs. |
| LTB-1448 | 1.32 | 0.93 | Pure root comparisons use separate in-memory stores; all bars, instruments, ordering cases and mutations stay. No file reader is involved. |
| LTB-1415 | 1.22 | 1.15 | Unchanged. The inferred and overridden metadata differ; its one run checks the manually sealed snapshot is executable. No other fast block covers that complete claim. |
| LTB-0219 | 1.11 | 1.02 | Unchanged. Its single INCOMPLETE run and post-prefix fills are the oracle; other run inputs differ and reconstruction must inspect this run. |
| LTB-1403 | 1.08 | 0.94 | Read through the existing snapshot connection. The three CSV constructions carry different text/instrument inputs and all remain. |
| LTB-1447 | 0.91 | 0.51 | One in-memory schema for all seven original seal cases. Delete each case after its assertions, then rebuild the exact next input, including BBB low and appended ZZZ. |
| LTB-0076 | 1.00 | 0.92 | Unchanged. Repetition checks determinism; the other seed and each disabled-case input are different. There is no durable part to move. |
| LTB-0113 | 0.83 | 0.73 | Unchanged. Integer and double storage must each cross sealing and persist equal bars, sessions and hashes; other fast blocks do not check this equivalence. |
| LTB-0566 | 1.10 | 0.75 | Unchanged. The 500 valid values, 32 edges and every mixed-vector position are distinct oracle cases; no durable setup to share or move. |
| LTB-0042 | 0.86 | 0.79 | Reuse the existing fact matrix and 20-row call-count result. Keep the 200-row comparison, zero row-payload assertion, frozen bytes/hashes and refusal precedence. |

No expensive part moved to review: none offered another fast block covering the complete claim's smallest violation. Fast totals: 19.45 to 16.10 s locally (3.35 s / 17.2% reduction), with debug-on final 15.79 s. The 12 s target is not met; the 4.10 s local overrun is retained for the integrator's quiet-host measurement. reports/N1.md records all six files' fast and total times in both modes.

## Round-1 items closed

- Narrowing decisions: all three rows now say "accepted by the maintainer, 2026-12-02" in ledger/N1.csv. LCL-0023 and the two LCL-0220 ends keep their recorded scope splits. There are no additional narrowings.
- N1-2/N1-5 ledger follow-through: corrected stale ws45 ancestry/forest names and pit_consistency_stored in the LTB-0351/LTB-0245 assertion records; updated the LTB-0042/0043/0044 count assertions to name small_counts. All assertions recorded against N1 targets match their current target text.
- N1-9: preview/N1.csv now points to six fresh final-source LTB-0226 fault detections and three clean conditions. The attempted two-session input failed to reach context_lost_at_growth and was reverted, preserving the original detector. The rejected raw result is retained in round2-preview/attempt-small-context_lost_at_growth_d0_b65536.csv.
- Verification: all six files pass with debug off/on, zero failures or errors, with the two inherited child probes skipped in each mode to honor the one-R-process limit. The claims index generator passes. The three changed test files have matching source digests in both retained final results; their shared helper was unchanged between the runs.

## For the integrator

- N1-4 is still stopped: the work input assigns no receiving owner for LTB-0245. Assign F5 its merge into the current finalisation coverage, verify assertions and claim coverage, then remove N1's complete source and unused restart helper. No maintainer keep decision or receiving assignment appears in the round-2 brief.
- N3 already corrected LCL-0547's end to absorbed>LCL-0252. ledger/integrator.csv still names LCL-1604/LCL-1605 and needs the corresponding correction.
- N6 LTB-1913 remains heavy_protocol; N6 owns its cheap activation half's fast membership. Acceptance of the LCL-0023 scope split does not change that profile obligation.
- Re-time the full fast profile on the quiet host. N1's local total remains above target; the original off-session input stays because the smaller one lost fault coverage. The two child probes still need an environment whose execution rules permit them.
- Existing unresolved partial prunings remain explicit: LTB-0028 preserves current-store reopening and LTB-0351 preserves once-per-family counters. Shared history helper renames remain yours under decision 4.
- No new N1 detection loss is taken. The four previously disclosed faults without N1 detectors and reused_lookup's external N3 detector remain documented in reports/N1.md; integrated run 2 remains required.

No commit was made. Scratch records and scripts are under C:/Users/maxth/ledgr-wt/l98-out/N1.
