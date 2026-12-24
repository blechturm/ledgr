# Probe · external SMA through ledgr

Windows R 4.6.1, installed ledgr 24299fa7 with debug on, TTR 0.24.4
and the CRAN Windows build of talib 0.9-6. Run [probe.R](probe.R) in
separate R processes with the backend name and a CSV destination.
[TTR observations](evidence/TTR-probe.csv) and [talib observations](evidence/talib-probe.csv).

Each call seals 80 synthetic bars, reads the exact closes back, then
compares a raw backend series, a fresh 20-bar call, R mean and the
strategy's actual input at bar 60. A one-share target only when close
exceeds SMA at that bar, otherwise flat, zero costs, no output carry.
TTR uses the existing adapter. TA-Lib uses a custom history-dependent
definition with a series function. This is not a certified talib adapter.

- At constant 100.10 both bought then sold. Both isolated calls were
  already below the identical price. Prefix isolation alone cannot
  enforce that mathematical tie.
- On the integer tie both isolated answers were 100. With seed 2 both
  full series fell below 100 and traded. Seed 1 changed only the older
  prices. TTR then stayed flat. TA-Lib still bought. Testing only two
  prefixes without also deleting history would have missed its error.
- The observed pulse agreed with the respective full series on all six
  runs. An accurate account of the provider can still produce a trade
  at a mathematical tie.

The ledgr runs use separate processes, although ledgr's dependency
version lookup can load TTR even in the custom run (R/strategy-provenance.R:59).
Keep direct provider calculations isolated from ledgr and each other.
The earlier [compatibility screen](../indicator_compatibility/probe_findings.md)
tested future extension. It did not establish exact boundedness.

After the direct study exposed MFI outside [0,100], the same probe
sealed its two no-flow histories. Only old volume changed. With MFI > 80,
[TTR](evidence/TTR-flow.csv) bought on 168.42 but stayed flat on 26.67.
[talib](evidence/talib-flow.csv) stayed flat on zero both times. These
follow-up trades use the new study's seed 17 price path, distinct from
the earlier Cut 53 fixture. Both TA-Lib runs use custom definitions.
