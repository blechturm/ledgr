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
