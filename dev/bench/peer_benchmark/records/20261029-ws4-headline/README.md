# WS4 corrected headline record: stopped window

Product891c23c8; measurement runtime sourcebbfdba14. Normalized500x1260
input, seed20260530, USD10,000,000, SMA5/10 transition, unit quantities.
All nine workflows completed two cold/warm pairs. All36 completed-arm
native financial controls match their frozen validation controls exactly.
Native durable IDs are suite_cold and suite_warm with1260 strategy-state
rows each; sweeps retain the actual candidate ID,1260 returned pulses,
execution seed and positive native engine time in suite.rds$lifecycle.

The third repetition stopped at spot-FIFO startup when the live guard saw
unrelated Rscript/Rterm processes. The failure file retains names, parents
and creation times. This is a real foreign-R violation, not an affinity
waiver.18 pairs completed; one attempt is host_invalid and26 slots are
unrun_after_host_invalid. No missing observation is zero; no five-repeat
ratio is eligible. This is preliminary, incomplete timing evidence pending
maintainer disposition and independent WS4 close review.

session.json charges7928 prior seconds plus2633.027492 seconds for this
window against the original14400-second dense-lane budget. Earlier work is
not reset. The prior d3373cd7 window remains local and its attempts are also
retained in suite.rds$previous_attempts:41 complete, one host-invalid, three
unlogged slots. Its durable warm result reused a DONE run and is withdrawn;
none of its clocks are promoted into the corrected record.

## Reproduction and inspection

Full native captures and raw sampler logs:
C:/Users/maxth/AppData/Local/Temp/ledgr-peer-ws4-headline-bbfdba14
Qualification: C:/Users/maxth/AppData/Local/Temp/ledgr-peer-ws4-corrected-qualification-3
Fresh close scratch: C:/Users/maxth/AppData/Local/Temp/ledgr-peer-ws4-close-scratch
Close guts: C:/Users/maxth/AppData/Local/Temp/ledgr-peer-ws4-close-guts
Memory/guard witness: C:/Users/maxth/AppData/Local/Temp/ledgr-peer-ws4-host-memory-witness

Current-source checker (absolute paths; use a new scratch/gut directory):

```powershell
& "C:/Program Files/R/R-4.6.1/bin/x64/Rscript.exe" --vanilla "C:/Users/maxth/ledgr-wt/ws3-peer-oracle/dev/bench/peer_benchmark/suite/check.R" --records=C:/Users/maxth/ledgr-wt/ws3-peer-oracle/dev/bench/peer_benchmark/records/20261029-ws4-headline --inputs=C:/Users/maxth/AppData/Local/Temp/ledgr-peer-suite-cut3-normalized-inputs
```

Add --scratch=<new-directory> to execute all nine small native cold/warm
workflows and compare actual fills, equity, holdings, scores, intents and
state where the engine supplies them; add --gut=true --gut-dir=<new-directory>
for changed fill/same equity, false equivalence, omitted peer, wrong record,
actual prior-cash reuse and actual completed-run reuse. The real128MiB child
attribution/affinity witness is suite/memory.ps1 -SamplerMode witness
-WitnessOut <new-directory>; its compact current result is memory_guard_gut.csv.

The worker's required output construction is inside its clocks. Additional
terminal public recovery is checked after both arms on a disposable ledger
copy. Canonical ephemeral and spot-FIFO retain equity and closed-trade PnL,
not the full four-output contract; their times are separate workflow
observations without full-output ratios. The native classification remains
quantstrat/backtrader full agreement; PMwR/PyBroker/bt decision-only; Zipline
score/decision/execution residual. Dollar disagreements are in financial.csv.
No tolerance was widened. All six peers remain in105 required assignments.
Scaling, sessions, portfolio, PIT, authoring and later product-generation
runs are pending. This record makes no external comparative claim.


## Independent review correction round1

Initial review ac323b9f: CHANGES_REQUIRED; the five findings and their focused
corrections are retained in the packet's cut3_workstream4_review.md and
cut3_workstream4_review_response.md. New native scratch/guts are
TEMP/ledgr-peer-ws4-correction1-scratch and TEMP/ledgr-peer-ws4-correction1-guts.
The fully restored library is TEMP/ledgr-peer-suite-cut3-r-library-isolated;
restored_r_environment.csv proves all19 packages are physically isolated.
The original measured library and raw bbfdba14 captures are unchanged.
An earlier installer trial in TEMP/ledgr-peer-ws4-clean-r-library failed on a
Windows archive basename; preserving package_version.zip fixed the installer,
and two fresh complete restores succeeded. Native economics reproduce exactly.
Host-boundary corruption evidence is in host_boundary_gut.csv; full logs are
TEMP/ledgr-peer-ws4-correction1-host-guts. The renderer now rejects a forged
insufficient-repeat ratio flag, and discloses Zipline next-close execution.
No new headline window or missing-repeat acceptance is claimed.


Focused independent Codex review invocation2/correctionround1 PASS at302fb2a7
accepts implementation/preliminary report (LDG3139--3142). Its addendum in
cut3_workstream4_review.md retains fresh independent proofs. Missing five-
repeat evidence keeps LDG3143 and overall WS4 OPEN; no ratio or full
workstream acceptance follows from the implementation pass.
