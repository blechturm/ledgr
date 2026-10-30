# WS5 qualification in progress

Frozen product891c23c8; public seed20260530; accepted low-floor repair,
100+log(OHLC), rounding8 and exact geometry mapping. Source remains the
existing suite/geometry.R; it now retains full-precision bound terms in
ordinary RDS sidecars. No input or strategy value was changed by that edit.

All actual CSV keys/dimensions/OHLC/positive prices and funding bounds pass:
10x7200,1166x252,20x23400 and1166x7200. The minute fixture has exactly60
synthetic sessions,390 labels each,14:31--21:00 UTC. It makes no product
intraday/exchange-calendar claim. input_qualification.rds retains every
bound term; CSV is its display projection. Native completed10x7200 ledgr
cold/warm smoke exists at TEMP/ledgr-peer-ws5-first-native-10x7200-20261030.
This is qualification, not a measured performance result.

Input CSVs and sidecars:
TEMP/ledgr-peer-suite-cut3-scaling-inputs-20261030. TEMP is
C:/Users/maxth/AppData/Local/Temp. Dense/session input copies remain unchanged.
The full20-workflow native geometry qualification follows before measured
outcomes or new frozen control tables. Research sweeps must qualify at the
actual shape as well as public durable runs. Native geometry/session
controls, runner extensions, timings, scratch/guts and WS5 review are pending.


## Observed sampler failure and correction

The first whole-geometry qualification at7b546d6a persisted nine complete
processes, then hit a null-valued method error while the1166x252 PyBroker
worker was starting/running. The failing live inventory was not retained;
the exact transient node cannot be recovered. A direct injected missing CIM
creation timestamp reproduces the error at Get-TreeMemory line25. This is
an observer defect, not a native strategy/geometry limitation. The original
raw directory and persisted outcomes remain unchanged. sampler_failure/
outcome_inventory.csv explicitly labels nine supervised complete outcomes,
one started/unsupervised case and ten unrun plan slots; no clock is promoted.

The sampler now drops unknown/reused identities and records a sampling-gap
flag, compares actual OS and CIM creation identities, and pins its expected
root creation time to the launched process. It invents neither dates nor
zero-memory observations. The existing runner retains unexpected-error
stack context if another unrelated unhandled fault occurs. Current tests:
missing/reused-root injection, recovery, real128MiB child/affinity witness,
and a fresh affected PyBroker1166x252 process all pass. Current sampler
proofs/actual debug metadata are copied here. No process was terminated.

The existing memory.ps1 -SamplerMode lifetimewitness owns the reproducible
control/gut; no new helper or product/frozen input change. A complete fresh
qualification under the corrected observer is required; partial old data
will not be silently combined into a measured cohort.
