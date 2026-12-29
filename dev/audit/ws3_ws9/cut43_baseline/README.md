# Cut 43 baseline window on the integration tip

Role: timing record, WS3/WS9, 2026-12-29. Approved by the maintainer as the
attribution baseline before Cut 64. A same-build record: both arms are
`a4813f3826ec36591aa4c90080b26240b98c0907` (`integration/v0.3.0`; its product
equals `b5f06b03`), no overlay, so the harness records an A/A. It is noise
and attribution evidence, never gate evidence.

## How it was run

- Protocol `cut43-diagnostic-records-1`, whole, as registered: ten cells,
  eight alternating fresh-process pairs each, 160 slots, launched through the
  shared runner from a clean detached checkout at that commit.
- Host: High performance plan and P-core affinity `0xFFFF` for the window,
  set by the driver and restored to Balanced afterwards. The maintainer
  confirmed that change. Debug off. DuckDB 2.0.1.
- 11:03:23 to 12:13:40 local time. Runner exit 0. No slot dropped or retried.
- Inputs, both rebuilt today at store schema 136: the long-window Sharadar
  snapshot (content equal to the frozen v0.2.2 reference) and the dense
  store (rebuilt, not reproduced: no record of the earlier store's root
  exists). The private registry and stores stay local.
- Before launch the maintainer closed his Positron R session. Its kernel and
  console would have counted as foreign R, and Cut 43's rule returns such a
  window.

## Checks

| Check | Result |
| --- | --- |
| Shared checker, `check.R --aa` | A/A VALID; every cell within margin |
| Cut 43 gate script, host rule | CLEAR: no R process outside the runner's chain in any slot or host snapshot |
| Cut 43 gate script | `CUT43_AA_RECORDED` |

## Result

Medians of eight slots per arm. Both arms are the same build.

| Gate | Cell | Base | Candidate | Limit |
| --- | --- | ---: | ---: | ---: |
| Validation before commit | `run_sharadar_long_unscheduled` | 0.359 s | 0.347 s | 0.75 s |
| Validation on a first read | `read_full_unscheduled` | 0.402 s | 0.396 s | 0.75 s |
| Validation peak | `read_full_unscheduled` | 1,191 MiB | 1,169 MiB | 1,536 MiB |
| Validation peak | `read_full_scheduled` | 1,186 MiB | 1,190 MiB | 1,536 MiB |
| Later decision | `read_point_unscheduled` | 0.675 s | 0.680 s | 1.00 s |
| First decision | `read_point_unscheduled` | 1.413 s | 1.430 s | 2.00 s |

| Ratio gate | Cell | Base | Candidate | A/A ratio | Screen |
| --- | --- | ---: | ---: | ---: | --- |
| Later full table, 1.60 | `read_full_unscheduled` | 2.215 s | 2.206 s | 0.996 | 0.70 to 1.30 |
| Later history, 1.05 | `read_history_unscheduled` | 2.246 s | 2.245 s | 1.000 | 0.975 to 1.025 |
| First full table, 1.05 | `read_full_unscheduled` | 2.964 s | 2.946 s | 0.994 | 0.975 to 1.025 |
| First history, 1.05 | `read_history_unscheduled` | 3.265 s | 3.228 s | 0.988 | 0.975 to 1.025 |

Recorded, not gated:

| Cell | Base | Candidate | Slower beyond noise |
| --- | ---: | ---: | --- |
| `run_sharadar_long` | 10.88 s | 10.91 s | no |
| `run_sharadar_short` | 7.40 s | 7.46 s | no |
| `run_dense` | 1.46 s | 1.47 s | no |
| `sweep_sharadar_short` | 7.84 s | 7.83 s | no |
| `sweep_dense` | 2.16 s | 2.18 s | no |
| `run_sharadar_long_unscheduled` | 23.45 s | 23.46 s | no |

In the unscheduled run the validation raises the process peak by 161 MiB.

## What it says

- **The current build has ample headroom on every absolute limit.** The
  decision reads sit at about 68 and 71 percent of their limits and
  validation at under half of its limit.
- **It corrects an earlier flag of mine.** From single untimed calls under
  the Balanced plan I had reported little or no headroom on the decision
  reads (2.19 s and 1.00 s). Those calls were about 50 percent slower than
  this window. The difference was the host state, not the build.
- **The screen holds.** All four ratio cells are inside their A/A screens,
  so ratio gates can be judged against this baseline.
- **For WS132:** the digest comparison measured about 0.05 s beside the
  product under the Balanced plan. Against these medians that is about
  2 percent of a history or full-table read: inside the 1.05 gates, not far
  inside. Those two ratio gates are the ones to watch on the integrated
  Cut 64 candidate.

## Files

`raw.csv`, `host.csv`, `session.csv` and `plan.csv` are the harness record.
`observations.csv` collects the 160 slot sidecars. Paths in them are
machine-local scratch paths and name no user.
