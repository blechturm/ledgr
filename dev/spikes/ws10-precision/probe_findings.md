# WS10 precision probes: Windows evidence

2026-12-11. Release `cd056d51`, installed product `b9a257e8`, Windows
R 4.6.1 and DuckDB 2.0.1. Run in quiet R windows after Cut 39 released
its benchmark host. This is diagnostic evidence, not an accepted rounding
rule or a new format, parity gate or performance record.

## Prices and equity

The scratch runner tested baseline, exact OHLC import only, exact fill
prices only, and both. It removed only those rounds in a disposable R
process, left volume and the cost chain alone, and used native seal,
verified open and run. The two cost arms were zero cost and spread with
notional fees. There was no private data in the synthetic tests.

| Workload | OHLC rows changed by removing import round | Fill keys and quantities | Largest absolute equity delta across all arms |
| --- | ---: | --- | ---: |
| Synthetic equity, 16 instruments x 500 sessions | 8,000 / 8,000; root changes | exact (2,444 zero-cost, 2,461 with costs) | 0.000080894 |
| Sharadar, short 2024-01-02 through 2026-09-04 re-projection | 0 / 363,652; root unchanged | exact (259 zero-cost, 261 with costs) | 9.3132e-10 |

The Sharadar arm used the adapter's pre-rounding projection for 552
instruments on the same qualified canonical build, not a rescan of
already rounded snapshot bars. No positive price in this selection
rounded to nonpositive, and no raw OHLC bounds violation was hidden by
rounding. Removing the execution round changed the last bits of 92 of
261 spread-adjusted fills, with no changed fees. The zero-cost equity
path matched exactly. These results belong to the short projection and
the tested strategies, not all Sharadar or all equities. The canonical
lake and original benchmark store were opened read-only.

Tiny-price probes make the defect material: both current import lanes
refuse a positive `4e-9` bar that direct seal accepts. Both scratch exact
import lanes admit it and preserve the `1.4e-8` close, without changing
their volume handling; they also refuse the raw bounds violation that
bar-native rounding once masked. With a native sealed next open of
`4e-9`, the current execution round records three `execution_bar_missing`
rows and no fill; the scratch exact-fill arm fills at `4e-9`. With open
`1.4e-8`, the old fill is `1e-8`; the exact arm fills at the stored open.

## Quantity step and arithmetic

On both bar-native and declared-session clocks, `1e-7` was the finest
tested decimal step that gave a single-step buy and sale and a two-step
buy followed by a one-step reduction and full exit. Fills reread exactly
after reopen and the applicable cases finished flat. At `1e-8`, a
one-step buy does not trade; a two-step buy trades, but the one-step
reduction is ignored. The subsequent full exit trades both steps. This
isolates the current fold's action threshold with raw targets, not a
claim about an implemented weighted sizing policy or extreme positions.

The Type 2 multiply/floor/divide rule with downward correction undersized
552 of 10,000 already valid lattice values at seven decimals on Windows.
It is not a suitable default. `1e-7` is an observed execution boundary
for this fixture, not an accepted finest step for the product. Rounding,
safe magnitude and supported precision still need independent arithmetic
and cross-platform evidence. The offline crypto range census completed;
its input and evidence are retained only in the private workspace. It is
not the eventual end-to-end private adapter proof.

Local reproduction and raw synthetic records:
`ledgr-research/.scratch/ws10-precision-evidence/README.md` and record
`windows-cd056d51-synthetic-r2`. The separate Sharadar record has the
aggregate tables and private logs; the earlier scratch trials are not
admitted as import evidence. No product files, contracts or tickets
changed.
