# Cut 56 · Native candidate assembly

## Qualification on unchanged ed259ed0

Windows R 4.6.1, debug off, tibble 3.3.1. Same package and schema
as the [investigation](../../spikes/sweep_cost/README.md) C arm. No
change to the fold, clocks, transport policy or persistence. Only the
private one-row container is eligible to disappear.

- Run `columns.R <rows.rds>` against the base. Intercept the arguments
  of the original constructor in an isolated process. Include early
  failure, incomplete and completed evaluations, plus six standalone
  and twelve training records. Include signed zero, nested warnings,
  missing cells and ordered affected IDs. `rows.R <rows.rds> base`
  replays the baseline. Use `candidate` on the new installation. Require
  all 46 fields in order, including attributes and clocks, then the
  whole tibble and every column at one, mixed, reversed and 1,000 rows
  (`identical(num.eq = FALSE)`). A deliberately stripped instant fails.
- Sweep and training join at `R/sweep.R:380-395` and
  `R/walk-forward.R:628-685`. Failed feature resolution and caught execution
  errors both use the failure constructor. Completed and stopped evaluations
  share the success path. The warning list is updated before dispatch returns
  (`R/sweep.R:1406-1542,1862-1915,1930-2077` on base). The transport envelope,
  retention and subsequent metadata stay outside the assembler.
- `verify.R <scratch> <sweep|walk> base reference` records actual complete
  native outputs. Repeat in fresh processes with `base check`. The same
  executable with arm and repetition reads the immutable reference after
  measuring. No hooks here or in the [timing protocol](../timing/protocols/cut56-assembly/protocol.md).
  The full public workflows check all 1,000 candidates, both training
  windows, lowest key among 500 exact ties, previous pair, 18 test scores,
  test seeds and ledgers, restored grid and both deterministic work digests.
  `trace.R <arm> <sweep|walk>` alone instruments the two sides of the bind.
  Its four byte counts are current working set, current private commit and
  their respective process peaks. Its times do not qualify anything.
- Fresh stores have distinct paths, live sweep IDs and UTC save/selection
  timestamps. Check their type, presence and applicable owner relationships
  before normalizing. Compare handle contents via run IDs, configs and
  reopened results. Only nonmissing engine, result and fill extraction
  times are zeroed after type and range checks. All keys and test run IDs
  remain exact. Clocks do not determine the expected facts. No historical
  wall time is used as an acceptance threshold. The later replay of the
  Cut 52 ws90-final attempt 2 through the unchanged timing checker passed.
  The shared protocol reader accepted both eight-pair cells. No A/A gate.
- During control development a quoted ranking expression was invalid.
  Use `desc(final_equity)`. The second sweep exposed the saved creation
  time and the issues view's live sweep ID. Both are now checked explicitly.
  These were development probes outside the registered measurements.

Both full-size reference and fresh-process check passed for each workflow
on ed259ed0. Row replay passed. The isolated first training bind increased
working set from 229,924,864 to 509,128,704 bytes. This is attribution only.

## Allocation decision

The [manual](../../../inst/design/manual/optimization_coding_style.qmd)
calls out per-candidate decoration. In collapse 2.1.8 source,
`src/data.table_rbindlist.c:245,520` counts rows and allocates the
target vectors. Use plain named records and one final tibble. No shared
mutable buffer across workers. The changed private worker result requires
H1. Keep input staging and the WS9b transport decision independent.

Starting with the same plain records, mixed to 1,000, five repetitions
per method. Median milliseconds and separate profiled R allocation bytes,
excluding construction of the inputs. Exact results passed on both versions.

| Assembly | collapse 2.1.8 | 2.1.9 | Rprofmem bytes |
| --- | ---: | ---: | ---: |
| Decorate each, bulk bind | 12.910 | 10.550 | 955480 |
| Explicit preallocated columns in R | 8.250 | 9.750 | 339040 |
| Bulk columns, decorate once | 3.323 | 2.902 | 527568 |

Explicit indexed writes allocate less here, but add an interpreted pass
over 46 fields per candidate. Bulk allocation wins on elapsed time and
avoids that pass. These are exploratory assembly costs. Installed workflow
speed and process memory require separate measurements.
