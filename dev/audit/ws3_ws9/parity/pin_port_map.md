# Pin outcomes: porting map for the 230 unported workloads

Role: preparation record, WS3/WS9, 2026-12-29. Made by reading only (a
clean-context agent read the recorded runner under `dev/lean_core/parity/`,
its workload files, the two removed test helpers in git history, and the
exports at this branch's tip). Nothing was run. The five crossover workloads
are already ported ([pin_port.R](pin_port.R)); every count below is by static
reading and is not an observation.

## Answer

All 235 recorded workloads reconcile with the recorded runner. Of the 230
not yet ported:

| Class | Workloads | What it needs |
| --- | ---: | --- |
| Committed run, exported functions only | 126 | Nothing beyond the recipe. About 103 need a strategy repair (below) |
| Sweep, exported functions only | 27 | The recipe. 22 of them recorded in-memory tables that have no public reader |
| Several paths (sweep, then one run per candidate) | 7 | The recipe |
| A fixture copied from history or from `dev/` | 4 | About 160 and 80 lines of pure data construction |
| One experiment field with no exported argument (`max_pulses`) | 5 | Still read by the product |
| Explicit fold list (walk-forward) | 4 | An internal constructor; the exported fold makers may not reproduce the recorded unequal test windows |
| Other single internals | 9 | Each exists today |
| The fold seat rebound without the probe | 8 | Engine internals, all present |
| The fold probe | 38 | The probe helper is gone, and two of its five anchors in the fold body have changed |
| Retired at the switch | 2 | Not portable: the control they test was retired |

So 160 can be expressed through exported functions, 4 more with a copied
fixture, and 64 drive engine internals.

## Two obstacles that decide the effort

1. **Strategy admission.** Most recorded strategies are built by a factory
   that captures data (a plan, a mode, a kept set) or reads an option.
   v0.3.0 admission refuses both. About 103 of the 126 public run workloads
   need the captured value moved into `params` or written out. The dense
   port already met this and repaired it the same way, with a flag that
   reproduces the refusal. Whether a captured plan fits typed parameters is
   undecided by reading.
2. **Tables with no public reader.** The recorded outcome holds more than
   the readers return: the stored completion, coverage, summary, telemetry
   and provenance tables, the in-memory sweep tables, and the probe tables.
   The port compares what the public readers return and lists the rest as
   not compared, as the crossover port does.

## The two removed helpers

| Helper | Last readable at | Needed by |
| --- | --- | --- |
| Availability witnesses | `git show b4d4a680^:tests/testthat/helper-availability-v0-2-0-1-witnesses.R` | 2 workloads; fixture and strategy only, pure data |
| Fold probe | `git show 7825d049^:tests/testthat/helper-fold-probe.R` | 38 workloads |

Tag `pre-test-rebuild` keeps both. The probe matches exact statements in the
fold body; two of the five it needs have changed since, and the output
handler's buffer initializer gained an argument, which also affects 16
recorded wrappers.

## Differences to expect, and to attribute rather than accept

Documented near the runner and in [README.md](README.md):

- Prices in the last digits, and what follows from them in cash and equity
  (exact prices). Expected wherever a fixture's prices are not rounded:
  constructed, witness, scheduled, sizing, declared-session and feature
  workloads. The crossover fixture is rounded, which is why it showed none.
- A final-bar warning became a recorded row; one sizing row per run.
- Typed ledger columns; `run_id` first in fills and trades; native
  diagnostics detail; no strategy-state table.
- Identity and snapshot hash rules, and everything derived from them.
- Walk-forward test runs aligned to folds, with folds that have no test run.

## Order

| Step | Workloads | Count | Running total |
| --- | --- | ---: | ---: |
| 1 | Public runs that need no strategy repair | 23 | 23 |
| 2 | Public runs with a captured plan or mode | 93 | 116 |
| 3 | Public runs with harder repairs | 10 | 126 |
| 4 | Output-freeze workloads with several paths | 7 | 133 |
| 5 | Public sweeps | 27 | 160 |
| 6 | Copied fixtures | 4 | 164 |
| 7 | The `max_pulses` field | 5 | 169 |
| 8 | Explicit fold lists | 4 | 173 |
| 9 | Other single internals | 9 | 182 |
| 10 | Fold seat without the probe | 8 | 190 |
| 11 | Fold probe | 38 | 228 |

Steps 1 to 6 are a port in the sense of the crossover one. Steps 7 to 11
exercise engine internals, not the released surface. Whether they belong in
a release parity port at all is a scope question for the maintainer: they
were witnesses of the engine switch, and porting the probe means rebuilding
a tool against a fold body that has moved.

## Undecided by reading

- Which recorded strategies pass admission as written, and whether typed
  parameters can carry a captured plan.
- Whether public readers open runs that ended failed, incomplete or
  running. The pin recorded a reader refusal for ten such paths.
- Whether indicator IDs and warm-up in the recipes are unchanged.
- Which accepted change appears in which family. Only the crossover and
  dense results are observed.
