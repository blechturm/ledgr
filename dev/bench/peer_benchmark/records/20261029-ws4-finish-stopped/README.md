# WS4 finish window: stopped, no promoted timings

Maintainer authorized360 cumulative dense minutes on2026-10-29. The new
runtime was committed at a9de6427; product891c23c8, fixed normalized500x1260
input, seed20260530, all nine workflows and five repetitions unchanged.
The runner was called with -Mode measure -Lane dense
-PriorLaneSeconds11800 -DenseBudgetSeconds21600 and new output
C:/Users/maxth/AppData/Local/Temp/ledgr-peer-ws4-final-a9de6427.

The live guard stopped the first ledgr process when an unrelated Rscript.exe
PID54756,parent22040 appeared. Its process metadata is in the failure JSON;
no affinity violation occurred. The worker was in untimed validation when
killed. Captured cold/warm clock files are retained as invalid_arm_clocks.json
for diagnosis only: neither arm is promoted from this invalid process.
The foreign process had exited by the immediate follow-up host query; its
command line is unknown, and no session owner or cause is inferred.

All45 slots are retained: one host_invalid,44 unrun_after_host_invalid;
zero complete pairs. The window charges59.2948232 seconds plus11800 prior
against21600, leaving9740.7051768 seconds (162.3 minutes). The original
estimated fresh run is106.3 minutes; the timing budget is now sufficient,
but the host was not exclusively available. No automatic retry or pooling
of previous clocks. LDG-3143 and overall WS4 remain OPEN.

The existing accepted implementation/optional reviews and prior preliminary
HTML remain valid for their stated limited scopes. This attempt does not
close the workstream or produce a fresh headline comparison. Full native
captures/sampler files remain at the raw path above; compact metadata here
preserves the stop and every unrun slot. No product/frozen oracle changes.

Independent Codex /root/optional_pair_close_review verified the45 outcomes,
charged/remainder arithmetic, invalid-clock exclusion, no retry and unchanged
product/frozen scopes: PASS for stop preservation only. This is not a WS4
close review; no valid timing evidence was added.
