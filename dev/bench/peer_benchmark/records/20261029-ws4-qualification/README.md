# Corrected WS4 native qualification

Product891c23c8, normalized12x90 fixture, all six peers and three ledgr
workflows. Nine cold/warm pairs complete. Exact financial/native scratch
diffs pass; the shared checker detects changed fills with unchanged equity,
false equivalence, wrong record selection, omitted peer, actual prior-cash
reuse and actual completed-run reuse. The separate real128MiB child witness
also detects omitted attribution and deliberately wrong CPU affinity.

Native record: C:/Users/maxth/AppData/Local/Temp/ledgr-peer-ws4-corrected-qualification-3
Scratch: C:/Users/maxth/AppData/Local/Temp/ledgr-peer-ws4-final-scratch
Guts: C:/Users/maxth/AppData/Local/Temp/ledgr-peer-ws4-corrected-guts
Memory/guard witness: C:/Users/maxth/AppData/Local/Temp/ledgr-peer-ws4-host-memory-witness

prior_lane_budget.csv charges7928 seconds before the corrected headline
window against the same14400-second lane budget. It includes named controller
records, diagnostic spans and explicitly labelled conservative allowances.
Remaining native measurement budget:107.87 minutes. No prior
attempt is overwritten or promoted as a valid fresh durable warm run.
This is qualification, not a performance report or workstream-close acceptance.
