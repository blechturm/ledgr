# Optional vectorbt versus PMwR dense diagnostic

Maintainer requested an additional vectorbt measurement,2026-10-29.
Native qualification exists before timing: small and large control JSON/CSV
come from actual native forks. Small scratch diff is empty; actual same-bar
execution corruption is detected. The large cash/equity paths are exactly
identical; holdings/decisions/fill keys/quantities match, reported journal
prices do not. No full-trade-equivalent ratio will be published.

Runtime source will be frozen before controlled measurement; planned reviewer
is independent Codex /root/ws4_review. See suite/protocol.md optional section
and the concrete file-plan allocation. Five isolated process pairs per engine,
cold/warm with all full results and fresh signals/books. Native classes own
all fills/accounting. Core vectorbt1.2.0/Numba only; optional Rust/PRO absent.
Raw captures remain under TEMP/ledgr-vectorbt-*; TEMP is
C:/Users/maxth/AppData/Local/Temp. Common normalized inputs use the same
public-simulation seed20260530 and fixed500x1260 fixture as the original suite.
The required six-peer suite/105 denominator and outstanding WS4 repetitions
are unchanged. New pair window precharges11200 seconds against the same14400
second dense budget, with no automatic retry. Product/frozen dense sources
and oracles remain unchanged. This is internal preliminary evidence.
