# Protocol cut28-switch-1

The Cut 28 timing record of LDG-3292 item 9: the lean-core switch timed
against v0.2.2, the pin and the lean core in the harness. Records, not a
gate (LDG-3292 acceptance, "Records, no gate"; macro plan rule 16); the
widened record of amendment_ws49e (3) and amendment_ws49f (2), kept as WS14
input. The method is `cut26-loop-1`'s; this file states every change.

## Arms

| arm | commit | what runs |
| --- | --- | --- |
| v0.2.2 | `7539be45` (tag `v0.2.2`) | the released package |
| pin | `7f65733f` | the old fold, end of Cut 27 |
| lean | `7f65733f` plus the overlay `dev/lean_core` at `0277f184` (tag `pre-lean-core`, tree `8bed3501`) | the lean loop as WS16 closed it, over the pin build, debug off, every function `cmpfun`-compiled, as in `cut26-loop-1` |
| switched | `aeeb87d7` | the Cut 28 candidate |

The switched arm installs from `aeeb87d7`, a fixed commit. Its `R`, `src`,
`DESCRIPTION` and `NAMESPACE` trees are the same at the cut28-switch head
`4deaedab` (`11026822`, `b8e90af3`, `42d937d5`, `7a3be5ea`).

## Records and pairings

The harness pairs two arms per record. Three records pair each arm against
the switched arm. They run back to back in one session, in this order:

| label | base | candidate | overlay | cells | ratio reported by check.R |
| --- | --- | --- | --- | --- | --- |
| `pin-switched` | `7f65733f` | `aeeb87d7` | descriptors, fixture | all 12 | switched / pin |
| `lean-switched` | `aeeb87d7` | `7f65733f` | `dev/lean_core`, descriptors, fixture | all 12 | lean / switched |
| `v022-switched` | `7539be45` | `aeeb87d7` | descriptors, fixture | the 8 crossover cells | switched / v0.2.2 |

"descriptors, fixture" means
`dev/bench/v0_2_3_lean_tuning_profile/descriptors.R,dev/spikes/r_floor/fixture.R`,
which every arm reads for the bars and the v0.2.3 experiments (unchanged
since `cut26-loop-1`).

The lean arm is paired with the switched arm directly, so no
ratio-of-ratios is needed. Overlay code runs only in the candidate arm, so
in `lean-switched` the lean arm is the candidate and the switched arm the
base; the record's README also reports the inverse, switched / lean.

The runner exports an overlay at its own commit, and the switch deleted the
lean execution sources from `dev/lean_core`. So `lean-switched` runs from a
harness commit whose parent is `0277f184` and whose only change adds this
folder with identical text (a local branch, `cut28-switch-1-lean`). Its
`dev/lean_core` tree is `0277f184`'s, and the harness files and the two
overlay files are the same there as at the cut28-switch head. The other two
records run from the cut28-switch commit that adds this folder. All three
write under `dev/bench/timing/records/cut28-switch-1/<label>/`.

The candidate installs the lean loop only when the overlay holds
`dev/lean_core`, and refuses unless its build is the lean core's pin
(`load.R`'s `lean_core_pin`, `7f65733f`). The lean source list is
`cut26-loop-1`'s, unchanged at `0277f184`; an unlisted file refuses the slot.

## Workloads

The shapes of `cut26-loop-1`:

| descriptor | instruments | pulses | workload |
| --- | ---: | ---: | --- |
| `10x7200` | 10 | 7,200 | crossover |
| `20x23400` | 20 | 23,400 | crossover |
| `500x1260` | 500 | 1,260 | crossover |
| `1166x252` | 1,166 | 252 | crossover |
| `slice2_10x7200` | 10 | 7,200 | slice 2 |
| `facts_10x7200` | 10 | 7,200 | crossover on a membership universe |

Eight alternating pairs per cell (the harness floor), no repetition inside a
slot, as in `cut26-loop-1`. The shortest cells (`1166x252`, and the fold of
`500x1260` on the lean and switched arms) last under the manual's 3 s; they
stay unrepeated so the shapes match the earlier records, and their ratios
carry the larger short-cell noise.

## Clock endpoints

- `run`: wall time of the `ledgr_run()` call.
- `fold`: wall time inside `ledgr_fold_envelope(execution, output_handler)`,
  the seat `ledgr_execute_fold()` calls.

The fold seat exists with that signature and call site in all four arms,
v0.2.2 included, so the fold clock is timed there too. What runs inside it
differs: the pin and v0.2.2 stage event rows in the output handler during
the loop and flush them inside the envelope (at checkpoints and after the
loop); the switched arm keeps compact records during the loop and writes
them after it, also inside the envelope. The per-stage profile beside the
records attributes the difference. A slot refuses unless the run entered the seat exactly once.

## Work string

`shape|fills|final equity|digest`: the fill count, the last equity row
(17 digits) and the first 12 hex digits of a SHA-256 over the economic fill
columns `ts_utc`, `instrument_id`, `side`, `qty`, `price` and
`realized_pnl`, as plain vectors. The per-row leg `fee` is left out of the
digest (see the fee-split exception below); the exact final equity pins the
cash effect of every fee. `cut26-loop-1` digested the whole fills
table; the bookkeeping columns `event_seq`, `recording_pulse_ts_utc` and
`action` are left out because v0.2.3 changed how a fixed basket's pulse
clock is derived (NEWS, "Every experiment now prepares one execution
substrate": the disclosed `bar_native` clock), which can change the
recording pulse and the event sequence against v0.2.2 without changing a
fill. Digests are therefore not comparable with `cut26-loop-1`'s; counts and
equities are.

Every row of a cell must return the same work string. The checker fails a
record whose arms differ, and any such difference stops the run for a
report.

## Work-string exceptions, stated before measuring

- **v0.2.2 runs the crossover in its own state API.** v0.2.2 has no
  declared `asset_state` and no `ledgr_strategy_result()`. The v0.2.2 arm
  runs the same SMA 5/10 transition through `ctx$vec$feature()`,
  `ctx$state_prev` and `state_update` (`cut28_v022_transition`, as
  `ws4a-timing-1`'s wide shape did, whose v0.2.2 and v0.2.3 results agreed
  in `ws4b-timing-1/v022-release-final`). Its crossover work strings are
  expected to equal the switched arm's.
- **v0.2.2 does not run `slice2_10x7200` or `facts_10x7200`.** The slice-2
  workload sizes through the ctx-first `ledgr_target_rebalance(ctx, weights,
  invest_fraction = )` with a declared portfolio state; v0.2.2's helper is
  `ledgr_target_rebalance(weights, ctx, equity_fraction = )` over
  `ledgr_weights` objects, a different sizing contract (NEWS, the ctx-first
  target verbs). The facts workload carries declared per-instrument state
  across a decision axis that changes every 600 sessions; v0.2.2's
  positional `state_prev` has no such alignment. Neither has a v0.2.2
  public-API equivalent without patching the recipe, so `v022-switched` runs
  with `--cells` set to the eight crossover cells and the workload refuses
  the two shapes on the v0.2.2 API.
- **Identity rule 6** changes `config_hash`, default run IDs and the
  walk-forward identities (contracts.md, the identity paragraph); the work
  string holds none of them, so no difference is expected from it.
- **The switch's fee split** (NEWS, "The stored fills reader splits a fill's
  fee between its closing and opening legs": "A stored leg fee can differ
  from before in the last bit; cash, lots, realized P&L and trade metrics
  are unchanged"; the accepted fee-split amendment, O1). This protocol's
  first text said the split moves only a fill that reverses a position, so
  long-only slice 2 would show no difference. That was wrong. The untimed
  work-string smoke before any record (2026-11-29) found, on
  `slice2_10x7200`, 2,757 of 45,189 fills, all `CLOSE` sells, whose leg fee
  differs between the pin (and the lean arm, which runs the pin's reader)
  and the switched arm by at most 1 ulp (largest absolute difference
  7.1e-15, relative 2.1e-16), with the fee sum bit-identical
  (344176.44620358775) and every other fill column, the fill count, the
  final equity and the ledger row count identical. Rounding the fee cannot
  absorb a 1-ulp difference (it crosses a rounding boundary on some rows),
  so `fee` leaves the per-row digest in every arm; the exact final equity in
  the work string still pins the fees' cash. The crossover shapes have zero
  cost and were identical with the fee included.

## Bounds

None. `thresholds.csv` holds 1000 for every cell only because the harness
requires a positive bound; no cell is gated and a ratio is reported as
measured.

## Host

High performance power plan, recorded from `powercfg /getactivescheme`;
the runner launched from one PowerShell call that sets affinity 0xFFFF
first (runner.R header); no other R process of the operator's during the
window. Run with `dev/bench/timing/runner.R`, then check each record with
`dev/bench/timing/check.R` against this folder.
