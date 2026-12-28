# Draft timing protocol for campaign B, and its first exercise

Role: preparation record, 2026-12-29. The four files under
[ws3-integrated-1/](ws3-integrated-1/protocol.md) are a draft of the
protocol folder for the matched v0.2.2 comparison. They are **not
registered**: nothing is under `dev/bench/timing/protocols/`, no record
exists, and the shared harness is untouched.

## Exercise

Each cell was called once per build in a fresh process, the way the
harness's `measure.R` calls a workload, with the package root as the overlay
([driver](../tools/run_workloads.R)). Installed builds, host DuckDB 2.0.1,
Balanced power plan, shared host. **Not timing evidence**: no pairing, no
host check, one call. Results:
[release](exercise_4bbd890d.csv), [v0.2.2](exercise_7539be45.csv).

| Cell | Work string, release `4bbd890d` | Work string, v0.2.2 `7539be45` | Equal |
| --- | --- | --- | --- |
| `run_10x7200` (two durable books) | 7,971 fills; final equity 10012372.434941748; digest `b63656f4…` | the same | yes |
| `books_12x90_n100` (100 durable books) | 109 fills; 10000016.978217633; digest `144cd08d…` | the same | yes |
| `sweeps_12x90_n100` (100 one-candidate sweeps) | final equity 10000016.978217633; 51 trades | the same | yes |
| `grid_12x90_n100` (one 100-candidate sweep) | final equity 10000016.978217633; 51 trades | the same | yes |

What this establishes:

- The workloads run on both public APIs from one file, branching on what
  the arm's ledgr exports.
- **The intended economic work runs and is equal on both arms**: fill count,
  final equity to 17 digits and the digest of the economic fill columns. A
  zero-fill book would have stopped the slot.
- The three 12 x 90 workflows end at the same final equity, as they should:
  one rule, one input.

Whole-process seconds of that single call, for sizing the window only:

| Cell | Release | v0.2.2 |
| --- | ---: | ---: |
| `run_10x7200` | 9.2 | 26.4 |
| `books_12x90_n100` | 102.2 | 72.8 |
| `sweeps_12x90_n100` | 35.1 | 48.9 |
| `grid_12x90_n100` | 6.8 | 21.1 |

These include fixture construction and process work outside both clocks.
They agree in direction with the bench container (short durable books slower
on the release build, everything else faster) and replace nothing. They are
current-baseline observations and need the paired record on the retained
product.

## Not yet exercised

- The harness itself: the host was on the Balanced plan and the runner
  refuses to start.
- Both arms on the pinned DuckDB 2.0.0 library, as the protocol requires for
  the record. The exercise used the host's 2.0.1; the v0.2.2 arm completed.
- The three larger shapes (`1166x252`, `500x1260`, `20x23400`).
- The sidecar: `WS3_SIDECAR` was not set.

## Before it is registered

1. The maintainer accepts the draft, or changes it.
2. The four files move unchanged to `dev/bench/timing/protocols/ws3-integrated-1/`.
3. An A/A record on the retained build, then the comparison, in a timing window.
