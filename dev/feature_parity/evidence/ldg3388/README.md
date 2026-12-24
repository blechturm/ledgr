# TTR history and preparation · WS93 · 2026-12-22

Windows x64, R 4.6.1, TTR 0.24.4, DuckDB 2.0.1. Use the [WS92 build](../ldg3387/README.md)
before changing the adapter. The candidate adds the WS93 edits in
R/indicator-ttr.R, R/history-features.R, R/features-engine.R,
R/backtest-runner.R and R/run-resume.R. The engine moves from e8677360
to e8174fc9. Format 131 stays in force for this workstream.

## Before changing the catalogue

Run [screen.R](screen.R) with the WS92 installed library first on R_LIBS,
LEDGR_INTERNAL_DEBUG=1 and two arguments, the absolute repository root
and a fresh output directory. Save standard output, including the ERROR
lines. Use matching test helpers and the original spike fixture.

- [694 comparisons](screen.csv) across 109 IDs. Each row counts changed
  eligible cells after altering or deleting the older prefix. For the 264
  retained bounded comparisons (`keep`), each isolated provider window
  also matched exactly, including missingness. The isolated count is
  unused for other forms. No shared prefix or adapter differences.
  The first differing position and values are observations on this host.
  The rerun printing 17 significant digits matched all original IDs, tags,
  widths, counts, positions and [21 failed comparisons](short.txt).
- All failures were MACD(12,1,9), old width 9. On the ten-bar input the
  longer average needed 12. On twenty bars at least one of the prefix
  or deletion calls was too short for the signal. Preserve these failures
  separately from complete comparisons. The corrected minimum is 20.
- The Stage 4 pair, two Spike 3 ties, seed 37, a flat interval, both RSI
  spreads and the WMA pair are included. SMA ATR changed 37 cells on each
  tie. Both SMA RSI pairs straddled 50 at bar 16 with identical last 15
  closes. The first WMA(1) value after deletion became missing. These
  witness the old claims failing. No fixed provider value or trade is a gate.

## Candidate

The [adapter topic](../../../../tests/testthat/test-context-ttr-adapter.R)
checks provider values and validity at ordinary and minimum periods. The
ordinary first-finite check stays. The expanded cases use raw TTR output,
including the one-observation variance warning where applicable. A shared
test cache exercises sibling selection. Standalone and bundled MACD take
the longer period in either order. The three sealed trade pairs use their
own provider decisions. The WMA cases include both lifetime barriers and
public history evidence. The earlier catalogue failed the new expectations.

The [feature path topic](../../../../tests/testthat/test-context-feature-path.R)
covers admission, later refusal, lookalikes, clean retry and rollback.
The [original sealed witnesses](../../../spikes/external_indicator_contract/sealed.csv)
remain unchanged. Run [saved.R](saved.R) in three fresh processes, with the
mode and the same absolute temporary RDS path as arguments. Use WS92 for
`save` and WS93 for `read` and `absent`. Each passed. Unchanged WMA(2) matched.
The old SMA(3) and reversed MACD now refuse conflicting rules with
`ledgr_indicator_history_contradiction` under either fingerprint.
An injected stale version refused, and DPO, SAR and ZigZag refused
in certification and durable preparation. The last process verified TTR
absent after restricting library paths and got the missing-dependency
condition for the saved definition and both constructors.

The independent review found a mismatch with the old SMA(3) and an
unchanged TTR installation. After inactive rows 4–6, day 7 inspection
returned NA but the run and sweep used 13.33333. The base fingerprint
matched the new catalogue while the old active fingerprint fell through
to custom. A first correction checked former catalogue rows alone.
The focused review reproduced the same error with a formerly custom
SMA MACD(26,12,9) explicitly bounded at 34. On 76 flat closes of 10,
with rows 40–42 inactive, day 43 inspection gave NA but run and sweep
gave zero, triggering a round trip. Candidate reconstruction now checks
the effective rules of any newly registered adapter and rejects an old
catalogue claim that no longer resolves. A genuine 36-bar override
remains custom. Both old fingerprints also refuse a conflicting carry
declaration.
Run [conflict.R](conflict.R) with the repository root and the same RDS
path. Both old definitions refused on admission and through a factory
on inspection, precompute, sweep and run. Rebuilding restored NA on all
paths including reuse, with zero fills in both durable runs.

The replacement proof in [census.R](../../census.R) passed for 163 bound
and 166 excluded helpers, including the two new bound helpers. Eighteen
debug-on topics passed 4,707 expectations without warnings or skips.
After strengthening the refusal and parameter cases, the two feature
topics plus run discovery and state reconstruction passed 3,278 checks
without warnings or skips. This overlaps the wider run. A separate direct
TTR check on exactly the required input length returned aligned results
for all 107 ordinary and minimum cases. After both review corrections, five
debug-on topics passed 3,105 checks without warnings or skips (feature
path, resolution, strict features, TTR adapter and execution identity).
The final installed build passed the saved, conflict and census probes.

Run [definitions.R](definitions.R) once with WS92 and once with WS93.
Pass the repository root and a new CSV path each time. Pass the first CSV
as the third argument on the second run. All 54 cases retained IDs, carry
and raw provider output. Fifteen changed only active fingerprints (the
fourteen moves and WMA at one). Six reversed MACD forms changed both
fingerprints and width, three of them also changing class. The other
33 kept both fingerprints.

Comparing the 158 rows from [identity.R](../../identity.R) with WS92
changed five catalogue-related entries (active fingerprints for SMA ATR,
MFI and parameterized SMA, plus declarations for the first two), two
engine fields and the separately generated saved-sweep snapshot ID.
Emitted function bodies, formals and captures were unchanged. WS95 owns
complete-candidate parity, identity, performance and release checks.
