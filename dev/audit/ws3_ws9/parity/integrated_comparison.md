# Change of behaviour against pin 7f65733f, attributed to Cut 61, WS123, LDG-3444
The pin and 40343f75 refused four INCOMPLETE runs. Integrated 5bec69a3e opens all four. No other refusal changed between the two current builds. This conclusion excludes attribution of the 139 open walk-forward differences against the pin. I verified `git show 1305acead` in R/run-store.R and inst/design/contracts.md and checked integrated tickets.yml lines 29985-29995.
Both clocks now require proof of the bound snapshot, exact equity timestamp prefix and recorded stop. Only `ledgr_run_terminal_evidence_invalid` with “INCOMPLETE without an availability-aware terminal contract” qualifies.

Against 40343f75, only those four openings, 16 withheld rates and schema 137 format changes were identified. [All other compared values matched](E:/ledgr-tmp/pin-port-all/prep23/review-2/integrated/build_check.csv), including 530,473 capture values and 76,540 overlapping export fields. The 127,078 and 15,242 paired absences and 134 one-sided export fields earn no equality credit. The port matched 15,965 column records and 151 run outcomes. The 20 changed column records describe the same openings and rates.

[Class and message keys](E:/ledgr-tmp/pin-port-all/prep22/opened/refusals.csv) supersede the initial stop at reconciliation_stop/run. The affected workload and run IDs follow.

- `reconciliation_stop` / `lw-recon-stop`
- `s4_cash_quantity_refused` / `s4-s4_cash_quantity_refused`
- `s4_cash_refused` / `s4-s4_cash_refused`
- `s4_quantity_refused` / `s4-s4_quantity_refused`

[Reader values against pin storage](E:/ledgr-tmp/pin-port-all/prep23/review-2/integrated/reader_values.csv) include [10 equity rows, six ledger rows, 49 diagnostics and four completion rows](E:/ledgr-tmp/pin-port-all/prep22/opened/rows.csv). No closed trades were available. I joined fills to FILL events, returns to equity, mark evidence to decisions and reconciliation to diagnostic detail by sequence. Native detail replaces JSON under LDG-3406 (integrated tickets line 28074).
The pin lacks 240 availability fields, 144 metric fields, 20 equity projections, 20 completion fields, ten period returns and six fill fields. None of the shared values differed.

## Results
Counts give agreements / both missing / attributed differences / unavailable / untested. The port gives matched records in the first position, with value evidence reported separately below. Missing pairs earn no agreement. The review replaces only the pin port-column counts in the historical files below.
[Counts by workload home, kind and workload](E:/ledgr-tmp/pin-port-all/prep22/state_counts.csv), [classes](E:/ledgr-tmp/pin-port-all/prep22/classes.csv), [kinds](E:/ledgr-tmp/pin-port-all/prep22/kinds.csv) and [totals](E:/ledgr-tmp/pin-port-all/prep22/totals.csv) separate overlapping populations. Do not add rows.

| Evidence | 40343f75 to integrated | Pin to integrated |
| --- | ---: | ---: |
| [87 capture sets](E:/ledgr-tmp/pin-port-all/prep23/review-2/integrated/cells.csv.gz) | 530473 / 127078 / 16 / 0 / 0 | See individual comparisons |
| [Port records](E:/ledgr-tmp/pin-port-all/prep22/port-joined/build.csv) / [pin columns](E:/ledgr-tmp/pin-port-all/prep23/review-2/integrated/port_review.csv) | 15965 / 0 / 20 / 368 / 0 | 11000 / 82 / 2248 / 2480 / 523 |
| [Reader refusal fields](E:/ledgr-tmp/pin-port-all/prep22/opened/refusals.csv) | 0 / 0 / 8 / 0 / 0 | 0 / 0 / 8 / 0 / 0 |
| Newly readable fields | 0 / 0 / 0 / 2067 / 0 | 1241 / 386 / 0 / 440 / 0 |
| [Direct events](E:/ledgr-tmp/pin-port-all/prep22/direct/event_rows.csv) | In captures | 18288 / 27 / 339 / 299 / 0 |
| [Exact replay](E:/ledgr-tmp/pin-port-all/prep22/replay/pin.csv) | 13568 / 1061 / 16 / 0 / 0 | 3888 / 1061 / 9696 / 0 / 0 |
| [Identity](E:/ledgr-tmp/pin-port-all/prep22/identity/pin.csv) | 650 / 0 / 0 / 0 / 0 | 0 / 0 / 650 / 0 / 0 |
| [Stored cells](E:/ledgr-tmp/pin-port-all/prep22/stored/physical_values.csv) and [47 unions](E:/ledgr-tmp/pin-port-all/prep22/union/union_values.csv) | 4451 / 578 / 0 / 15102 / 0 | 3243 / 897 / 1910 / 14081 / 0 |
| [Recovery](E:/ledgr-tmp/pin-port-all/prep22/recovery-pin/keyed_values.csv) | 206 / 46 / 0 / 0 / 0 | 206 / 46 / 0 / 0 / 0 |
| [Other exports including metadata](E:/ledgr-tmp/pin-port-all/prep22/build-joins/) | 76540 / 15242 / 8 / 134 / 0 | See totals |

[155 runs](E:/ledgr-tmp/pin-port-all/prep22/port-joined/integrated_runs.csv) include 22 with conditions. [All capture exceptions](E:/ledgr-tmp/pin-port-all/prep22/conditions.csv) and [restart refusals](E:/ledgr-tmp/pin-port-all/prep22/refusals/restart_checks.csv) retain classes and messages. Six original strategies still refuse admission. See [port effects](E:/ledgr-tmp/pin-port-all/prep22/identity/exceptions.csv).
[Five crossover](E:/ledgr-tmp/pin-port-all/prep22/cross-columns.csv) and [two restart](E:/ledgr-tmp/pin-port-all/prep22/restart-columns.csv) reruns have 480 / 0 / 40 / 70 / 0 and 174 / 0 / 8 / 66 / 0 pin column results. Four restart statuses match. [Recovery](E:/ledgr-tmp/pin-port-all/prep22/recovery/no_refold.csv) made zero further calls.
[Pin port columns by build](E:/ledgr-tmp/pin-port-all/prep23/review-2/integrated/port_counts.csv) use the preparation 13 restart replacements. A matching summary cannot establish how many columns contain actual values. Empty ranges are unavailable. For this row, untested means the attribution of a compared column remains open.

| Compared with pin | Matched records | Both missing | Confirmed value-bearing among matches in the opening joins | Named owner | Unavailable | Numeric, label or payload open | Compound or positional open |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| 40343f75 | 10,794 | 0 identified | Runs refused | 2,212 | 2,464 | 362 | 161 |
| 5bec69a3e | 11,000 | 82 | 142 | 2,248 | 2,480 | 362 | 161 |

The opening joins move 76 ledger and six diagnostic columns from 11,082 matches to both missing, previously zero. Of 296 opening matches, 214 remain. [142 contain compared values](E:/ledgr-tmp/pin-port-all/prep23/review-2/integrated/port_evidence.csv). The other 72 are decision summaries. The exact value-bearing total across all workloads is unknown on each build.
Of the former 2,373 attributed columns, 129 had scoped price witnesses only (K18/21/23/46). They join 187 supplementary columns (K19/20/26/28/32/34/38/40/46), 22 K83 payloads and 24 labels (K115/117/118) in class 5 for whole-column attribution.
[All 398 formerly untested](E:/ledgr-tmp/pin-port-all/prep23/review-1/original_398.csv) were reached. They include those 187, 22 and 24, plus 141 K79/81/82 provenance and attribute comparisons checked only by leaf or shape, 20 positional diagnostics from `failures` checked separately by key, and four K53 columns whose 62 differences have exact Cut 44 replay. Those four now have an owner.
[Both builds](E:/ledgr-tmp/pin-port-all/prep23/review-2/integrated/port_by_workload.csv) leave the same 523 whole-column checks open. The 161 compound or positional records span several classes. Openings add 32 shape and four refusal differences. Eight rate columns change owner from Cut 44 to Cut 64.
[Eight volatilities and eight Sharpe ratios](E:/ledgr-tmp/pin-port-all/prep22/withheld.csv) in incomplete fe_declared sweeps are withheld under Cut 64 LDG-3448 (integrated tickets line 30218). All previously differed from the pin. Eight repeat in priority exports. Annualized return was missing on both builds in all eight cases.
The unchanged replay establishes 9,680 conditional rows. It cannot establish the 16 withheld rates. No prior direct numerical or reason agreement changed.
Cut 44 LDG-3346/3347 (checkout tickets line 13041) owns conditional arithmetic, 226 quantities, 113 deltas, 570 P&L values and 1,338 distinct equity inputs. Direct events reproduce preparation 18. They lack 250 pin worker and 49 current overflow fields.
[81 seeds](E:/ledgr-tmp/pin-port-all/prep22/records/seeds.csv), [54 fact references](E:/ledgr-tmp/pin-port-all/prep22/fact-joins/pin.csv) and identities differ. All 23 fact multisets and 127 capture checks agree. Identity rules match 650 pin and 603 current occurrences. The other 47 reflect changed port inputs.
[Owners by key](E:/ledgr-tmp/pin-port-all/prep22/identity/pin.csv) include Cuts 52/54/55/57/58. Two public precompute unions differ under LDG-3404 (checkout lines 27534-27536). The other 45 current unions remain unobserved. The earlier preliminary identity export lacks 134 fields.
Structural owners include LDG-3406/3408 for diagnostics/completion and LDG-3423 for overflow wording (integrated lines 28074/28157/29041). [Historical scope](maintainer_table.md) remains explicit.
Schema 137 changes ledgr_schema_metadata.value for experiment_store_schema_version and ledgr_diagnostic_codec_rule_version, run_diagnostic_coverage.codec_rule_version and run_diagnostic_pulses.member_digest. These are format fields (LDG-3458/3449, lines 30221-30243).

## Execution
I checked first-parent history and 31 changed R files. The installed marker was 5bec69a3e7e5846789bbb221d46d12dae865450d. I reused the recorded recipes, seeds, IDs and gated pin records. No pin rerun or old-store conversion. The [launcher](pin_integrated_run.R) redirects fixed scratch paths and build checks, redacts escaped paths and retains fresh stores. [Additional reads](pin_integrated_opened.R) use the same handles. The recovery comparator's output guard was redirected in memory.
[Wall seconds](E:/ledgr-tmp/pin-port-all/prep22/times.csv) follow. Captures took about 102 then 281.89. I scrubbed escaped home paths in the first batch. All 87 exports were readable despite a trailing launcher parse error. A redundant index attempt stopped at 0.23 without credit. Port took about 100 through the initial stop then 440.60. Opened cases took 15.54, storage check 0.77 and extra projections 15.39. Crossover took 110.55. Direct events took 0.93.
Identity stages took 14.11, 6.95, 88.07 and 12.93. Union inputs took 0.12, checks 0.26 and identity join 3.59. Restart refusals took 5.59, records 1.44, paths 0.73 and surfaces 0.64. Union precompute took 16.68, restart 7.30, second cost store 5.64 and replay 41.29. Fact endpoints took 83.21, constructors 19.61 and join 0.55. Stored comparison took 28.87 and recovery 3.97.
The [retained comparator and opening joins](pin_integrated_compare.py) use the saved keyed captures and two-sided exports. [Build guards](E:/ledgr-tmp/pin-port-all/prep23/review-2/integrated/guards.csv) flagged an equity substitution, seven missing fields for a removed key and a duplicate. [Opening guards](E:/ledgr-tmp/pin-port-all/prep23/review-2/integrated/opening_guards.csv) flagged all three probes. All requested rerun groups ran. Missing original evidence remains unavailable.
