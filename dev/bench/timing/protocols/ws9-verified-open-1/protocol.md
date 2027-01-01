# DRAFT: ws9-verified-open-1

Preparation only, 2026-12-29; not registered and no measurement made.
On maintainer acceptance the four files move unchanged to
`dev/bench/timing/protocols/ws9-verified-open-1/`. They must be committed
at the harness commit before a window. No Cut 57 label is retried.

This measures one cold `ledgr_snapshot_open(..., verify = TRUE)` after
loading the installed package in each fresh process. No prior verification,
repeat in process, cache flush or seal inside the clock. Twelve alternating
fresh-process pairs per cell, six cells, 144 slots per window. Both tiny
fixtures, Sharadar at default/one/four threads and 800,000 ordinary facts
retain Cut 57's inputs, workload, clock, args and pair count.

`workloads.R` retains Cut 57's timed region and unused warm-cycle and growth
branches. The common-content registry validation and digest in the work label
are untimed additions after the first independent check; qualification is still required.

## Arms and labels, in order

1. **calibration**: both arms
   `be7c1d873846ff886f0a34719b5d038ce62e952c`. This is the build Cut 57
   used on both arms of both calibrations; keep it.
2. **comparison**: base `be7c1d87` (full commit above), candidate the
   retained integrated v0.3.0 commit, named when it exists. No overlay.

The comparison counts only after a checker-valid calibration on this
protocol with both tiny median absolute paired differences at most 5 ms.
An invalid calibration or a tiny noise miss cannot authorize comparison.
Keep every result; nothing is dropped, retried or re-paired. Use the shared
runner and shared checker, then the adjacent adapted pair checker after
each window. Shared bounds of 1000 are validity sentinels only.

Registered Windows host, High performance, affinity 0xFFFF, release debug
off, R 4.6.1 and the same fixed DuckDB 2.0.1 dependency library on both arms,
as Cut 57. Explicit one/four-thread slots set only their selected connection;
default slots do not set threads. The opener return trace records actual
threads; the close trace records Windows `ps::ps_memory_info()` peak_wset
before disconnect. Both traces and their overhead remain in both arms.
The cold clock includes the open, the thread query and the peak sample under
the two traced functions on both arms. This preserves like-for-like comparison
with the Cut 57 record and its 5 ms and 10 ms limits, and is an explicit exception
to the campaign rule against timing instrumented runs.

## Retained rules

Verbatim from `cut57-snapshot/protocol.md:65-71`, annotated by status:

> For each tiny fixture: same-build median absolute paired difference at most
> 5 ms and comparative paired median slowdown at most 10 ms. For default
> Sharadar: paired median saving strictly exceeds its A/A median absolute
> difference and candidate median peak memory is no higher. Report any
> positive paired median slowdown at one thread for maintainer disposition;
> four threads, dense and large facts are report-only here. Growth gates are
> separate. No invalid, dropped, late or retried pair is treated as green.

- **Gate:** each tiny noise <= 5 ms and comparative paired slowdown <= 10 ms.
- **Gate:** default Sharadar saving strictly exceeds A/A noise and candidate
  median peak is no higher.
- **Referral:** positive one-thread paired median slowdown goes to the maintainer.
- **Report-only:** four threads and large facts; dense is outside this matrix.
- **Separate gate:** the growth companion retains its 1.10 limit, unchanged.
- **Validity rule:** no invalid, dropped, late or retried pair counts as green.

The maintainer accepted this six-cell shape on 2026-12-29 in
`maintainer_decisions_2026-12-29.md` on `plan/release-v0.3.0`, as recorded
in `dev/audit/ws3_ws9/campaign_minimum.md`, section 4 H. Against Cut 57,
drop `dense_default` and all four warm cells (`warm_dense_run`,
`warm_dense_sweep`, `warm_sharadar_run`, `warm_sharadar_sweep`). The Cut 43
gate window instead takes the dense and real warm committed-run and
three-candidate-sweep clocks on the same inputs. Its invocation clocks
start after verified opening and experiment preparation; this is not a
replacement dense cold-open measurement.

## Inputs and companion

Use the same private local `CUT33_INPUTS` registry as Cut 57, with columns
`schema,fixture,path,id,root,source,universe,content_digest`. Each arm has separately sealed,
rebuilt stores from the same declared inputs, an expected root and a shared
source digest/name. No store path or vendor record enters args or work.
The maintainer's [Twentieth message, verified opening](https://github.com/blechturm/ledgr/blob/plan/release-v0.3.0/dev/release/v0.3.0/maintainer_decisions_2026-12-30.md) (2026-12-30) states:

> Require a fresh preflight before every authorized calibration or comparison attempt, including any subsequently authorized repeat.

Run verified-open-preflight.R fresh for each such attempt by absolute path with the runner's absolute
--protocol and --out arguments, the same --label, and the absolute registry
path. The output folder basename must equal the label recorded by the runner.
Preflight verifies sealed headers and recomputes the content digests for both
formats using common-content v2 for Sharadar and v1 for the three public
fixtures. Each fixture must have equal digests across formats.
It prints the absolute path of a version-4 receipt. Pass that exact
path to the runner through CUT33_RECEIPT and the registry through CUT33_INPUTS.
Preflight leaves the receipt in the output folder. After the runner returns,
copy that exact receipt into the reserved attempt folder as `preflight-receipt.rds`,
including for failed or interrupted attempts once their reservation is known.
Keep the existing attempt-specific sidecar checks.
The receipt binds the registry path and SHA-256, the protocol directory and
four file hashes, the output folder and label, and each store's verified
content digest, absolute path, byte size and modification time.

Before any clock the slot derives the output folder from the parent of the
attempt directory in --protocol=<attempt>/protocol. It checks the label in
adjacent session.csv and resolves the recorded protocol source against the
checkout recorded by preflight. It checks the registry SHA-256 and stats
every store without reading store content. The tool would accept an existing valid
receipt in the same output folder with unchanged files. The procedure requires
a fresh preflight for an authorized repeat. "No automatic retry is
authorized." (maintainer, twentieth message). A store edit that
preserves size and modification time is invisible to this slot check.
Preflight's digest verification establishes content identity. The verified
open still checks its own root and returns the digest-bearing label outside
the clock.
The common-content rules and exclusions are in
`dev/audit/ws3_ws9/night/measure/verified-open-content-rule.md`. The digests
establish parity of the fields listed there.
Sidecars are written to `<attempt>/observations/`, with attempt path, label,
ordinal, slot, effective threads and OS peak bytes; the pair checker derives
that directory and refuses cross-attempt rows. No free sidecar path is accepted.
Verify input mapping
and economics separately before comparison. Benchmark stores are not sinks.

`dev/bench/v0_2_3_cut33_snapshot/run-growth.R` remains separate and unchanged:
0.5M/1M/2M/5M bars in both physical orders; 100k/400k/800k facts; one thread,
fresh verified opens, three observations per size/layout; endpoint exponent
of median cold wall including planning <= 1.10 per candidate series.
Report both arms' wall, peak and end-of-operation temporary-file bytes;
the last is a gauge, not a spill peak. No growth gate is discharged here.

On 2026-12-30 the maintainer retained Cut 57's traced clock for methodological continuity and the 800,000-fact cell as report-only, as originally specified.
The tiny-cell limits, calibration requirements, private-cell obligations and referral of a one-thread loss are preserved.
Report results and verdicts without reinterpretation, distinguishing the previously accepted cost of Cut 57's rule-6 hash projection from evidence of any additional regression where the evidence permits.
