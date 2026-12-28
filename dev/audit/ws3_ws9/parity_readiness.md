# Parity and runner readiness, and the historical baseline dispositions

Role: preparation record, 2026-12-29. What still runs on the current
baseline, what must be ported before any authoritative record, and the
maintainer's dispositions of 2026-12-29 on the historical baselines, written
as the corrections they call for. Proposed text only: no accepted record,
contract or plan is edited here.

## 1. Which existing workloads still run

Executed once each, untimed, in a fresh process, against the installed
release build `4bbd890d`, the way the harness's `measure.R` calls a workload
([driver](tools/run_workloads.R); results in
[runner_readiness_4bbd890d.csv](runner_readiness_4bbd890d.csv) and
[runner_readiness_4bbd890d_cut52.csv](runner_readiness_4bbd890d_cut52.csv)).
Not timing evidence: no host check, no pairing.

| Protocol | Cells tried | Result on the baseline | Smallest port |
| --- | --- | --- | --- |
| `smoke-1` | cold | Runs. | None. |
| `cut52-helpers-1` | run plain, run signal, run 10 x 7200, sweep, walk-forward, save, select, promote, inspect, run Schur (10 of 26) | **All ten run** and return their work digests. | Needs the harness's arm stamp in the library, which the runner writes. After Cut 68, its walk cell must not assume a compact `test_runs`. After Cut 62, select and promote cells must pass a full reviewed view. |
| `cut56-assembly` | sweep, walk | Walk runs and reproduces its pinned digest. **Sweep fails its own check**: the digest of candidate IDs, seeds, equity and trade counts no longer equals the pinned value. Not traced; the likeliest cause is the snapshot root change of Cut 57 reaching candidate IDs. | A new protocol folder with a re-derived digest, after the cause is confirmed by diffing the four hashed fields. Unconditional `close` over `test_runs` goes. |
| `cut28-switch-1` | run 10 x 7200, run 1166 x 252, run facts | **Refuses by design**: "lean execution sources changed". It pins the pre-switch lean-core sources. | Do not port the protocol. Carry its two v0.2.2 strategy bodies and its work string (fill count, final equity at 17 digits, digest of economic fill columns) into the new integrated protocol. |
| `cut57-snapshot` | tiny bars | Cannot start: it reads a local, private input registry by environment variable. | Re-seal the registry's stores at schema 136; then the eleven cells are reusable under a new folder. |

**Update, 2026-12-28.** Two ports now run from an installed build
([record](parity/README.md)). Dense lane: all nine cases run with one recipe
repair, and every difference from the oracle is listed with a proposed class
and owner. Pin outcomes: the five crossover workloads reproduce the pin's
record with no value differing; the other 230 recorded workloads are not
ported, and the recorded runner was tried and no longer starts. The table
below is the state before these.

Not executed here, and why:

| Runner | State | Why not executed |
| --- | --- | --- |
| Dense lane `dev/bench/peer_benchmark/dense/check.R` | Stale since 2026-11-29 (`ledgr_invalid_strategy_state`; it reads a removed table and lacks declared state). | It loads the package from source into the checkout. Other agents share this machine and a concurrent source load has corrupted the compiled library before. Port first, then run from an installed build. |
| Pin outcomes `dev/lean_core/parity/oracle_candidate.R` | Last ran at Cut 28. The bench inventory reads it as broken as committed (static reading). | Needs a port to the strategy admission of Cut 52, the indicators of Cut 53 and the typed parameters of Cut 54 before a run means anything. |
| Private verification worker (research repository) | Written against the Cut 28 public API. | Needs a port and a disposable candidate-format store. WS11b reports the unchanged private adapter fails on Cut 58. Aggregates only, when it runs. |

Scripts that assume a compact `wf$test_runs` or close every element (the
accepted WS11b change makes it fold-aligned, with folds that have no test
run): `cut56-assembly/workloads.R`, `cut52-helpers-1/workloads.R`,
`dev/bench/cut56/verify.R`, `dev/bench/cut57/ties.R` and `workflows.R`,
`dev/bench/v0_2_3_cut52_helpers/composition.R`, `counts.R` and `draws.R`.
All are recorded protocols or cut evidence and stay as they are. The new
protocol folder and its companions use the tolerant form; this branch's own
probe already does.

## 2. Reproducing the historical anchors

The maintainer's interpretation (2026-12-29), applied to all three anchors.
Dense execution mode is not restored.

1. Keep the historical record as it is (dense oracle at `cbf25359`; pin
   outcomes of `7f65733f`; the private reference).
2. Repair the workload recipes enough to exercise the retained product.
3. Compare the applicable economic and diagnostic projections.
4. List every observed difference.
5. Attribute each accepted difference to its owning decision, contract or cut.
6. Refuse unexplained differences.

Each difference gets exactly one class:

| Class | Meaning | Example already on record |
| --- | --- | --- |
| Changed execution rule | The product decides differently by an accepted rule | Common affordability refusal where v0.2.2 dense overspent; final-pulse diagnostic instead of a warning (Cut 6, six accepted differences) |
| Intended representation change | Same economics, different stored or returned shape | Typed ledger rows (Cut 11); `run_id` first column (Cut 58) |
| Identity change | Hashes, IDs, keys | Identity rules 5 to 9; snapshot rules 5 and 6; release version in session identity (Cut 47) |
| Accepted numerical change | Last digits, by an accepted decision | Fee split between a fill's legs (Cut 28); exact prices (Cut 44); credit order (Cut 50); native indicator windows (Cut 53); posting order (Cut 57) |
| Numerical drift without an accepted explanation | **Refuse** | - |
| Regression | **Refuse**, route to its owner | - |

The inventory of intended differences by cut is in the
[baseline record, A5](baseline_and_pmwr.md#a5-intended-differences-since-v022).
It is the starting accepted-differences list; each row still needs the
observed difference attached once the runners work. The dense oracle is not
the v0.2.2 baseline: it was recorded two cuts into v0.2.3. The v0.2.2
baseline is tag `v0.2.2`, commit `7539be45`.

## 3. Corrections the dispositions call for (proposed text)

**3.1 The mislabelled baseline.** `dev/bench/timing/records/ws5-timing-1/README.md`
says its `cut7-final-v022-fixed` attempt "compares the candidate with the
v0.2.2 release base `14252ffb`". That commit is the Cut 6 head ("Accept
v0.2.3 one-execution-path workstream", 2026-11-01). Proposed dated note,
appended to that README and changing nothing above it:

> Correction, 2026-12-29 (maintainer disposition). `14252ffb` is the head of
> Cut 6, not the v0.2.2 release. The release is tag `v0.2.2`, commit
> `7539be45`. The measurements above stand as recorded against `14252ffb`.
> They are not evidence about the release. Comparisons against the release
> are the `cut11-milestone-v022`, `v022-release-final` and `v022-switched`
> records.

**3.2 Walk-forward session identity.** The execution-identity contract lists
what `session_id` includes and omits two inputs the code hashes. Proposed
wording for that sentence, with no change to code, hashes, candidate keys or
seed derivation:

> `session_id` identifies the walk-forward session envelope and includes
> snapshot, experiment, grid, fold-list, selection-rule, metric-context,
> cost, risk, seed and opening-state policy identity, the walk-forward
> schema version and the ledgr package version, plus the no-selection policy
> when it is not `"fail"`.

And one explanatory sentence after it:

> The package version acts directly on the session ID only. It reaches a
> fold's test run ID through that ID's prefix and reaches a walk-forward
> candidate's reproduction key through the session ID it records. It does
> not enter `candidate_key` or the execution seed.

**3.3 Smaller discrepancies in the same contract area**, for the existing
documentation reconciliation and not for this branch: the reproduction-key
version is stated as 2, 5 and 4 in three places while the code says 5; the
walk-forward candidate provenance is stated as version 2 while the code says
5; the macro plan's `walk-forward-identity.R#L222-L236` links no longer point
at the version input (the payload is lines 190 to 222).

Ownership: 3.1 is a benchmark-record correction, WS3's. 3.2 and 3.3 are
contract and plan text, the maintainer's to apply through the existing
reconciliation (WS12 and WS13 design-consistency pass).
