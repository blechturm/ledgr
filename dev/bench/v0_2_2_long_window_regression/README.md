# v0.2.2 Long-Window Regression Evidence

This is the local regression suite owned by LDG-2950. It is vendor-neutral and
uses ledgr's public snapshot, experiment, run, facts-reader, sweep and
walk-forward surfaces. It is not a peer benchmark or a public performance
claim.

`manifest.csv` is the frozen shape and decision declaration. The ordinary
profile has three shapes and at least five alternating fresh-process pairs.
Cold and warm results are gated separately on the median candidate/accepted
per-pair elapsed ratio. A ratio above 1.10 gets one complete retry and stands
only when the retry also exceeds 1.10. Phase clocks diagnose movement but do
not gate it. No measured row is discarded.

The ordinary `DONE` shapes contain only never-held terminals and gaps no
longer than the two-session stale-valuation budget. Held terminals and gaps
beyond that budget belong to the terminal-outcome decision and are not frozen
here.

The `feature_gaps` run and both `availability_sweep` candidates read
`return_63` and `sma_20` through the public vector context on every pulse.
They rebalance from those values, while `I0001` and `I0002` retain their
opening quantities through the declared gaps. Sweep variant one selects five
one-unit positions and variant two selects ten two-unit positions, so the
candidate parameter changes decisions rather than identity alone.

The ordinary suite has a 1,200-second reference-host budget including fixture
construction. Release-only EXP-0003 scale and walk-forward cases require the
separate `run_release.R --release` entry point. Neither `tests/` nor hosted CI
may invoke it.

## Terminal release check (LDG-2961, repaired by LDG-3362 and LDG-3363)

Use a fresh disposable clone of the committed candidate with R, build tools,
pkgload and package dependencies available. Run these two commands from
PowerShell with absolute paths. Repeat in a second fresh clone and fresh
output directory. Retain the logs and both output directories. Repeat this
gate on the final release candidate under the release CI playbook.

```powershell
$env:LEDGR_INTERNAL_DEBUG = "1"
$repo = "C:/tmp/ledgr-candidate"
$out = "C:/tmp/terminal-check"
$d = "$repo/dev/bench/v0_2_2_long_window_regression"
Rscript --vanilla "$d/run_release.R" --release terminal "$repo" "$out"
Rscript --vanilla "$d/check_terminal_record.R" "$out/terminal_release.json" "--repo=$repo" --self-test
```

For each clone, retain the complete output in its own directory under
`dev/release_evidence/terminal/` (`clone-1/` and `clone-2/`). Capture each
command's stdout and stderr separately as `fixture.stdout`, `fixture.stderr`,
`checker.stdout` and `checker.stderr`, including empty streams. In that same
directory write `commands.json` with objects `fixture` and `checker` in command
order. Each has an `argv` array of expanded arguments starting with `Rscript`
and `--vanilla` (omit shell quotes) and a numeric `exit` taken from
`$LASTEXITCODE` immediately after that command. Replace the home prefix in
all paths with `<home>/` and use forward slashes consistently before hashing
every file for the shared `manifest.csv` (`path,sha256`, relative to its directory).

Require both exit codes zero, LEDGR_TERMINAL_RELEASE_OK and
LWREG_TERMINAL_CHECK_OK, identical snapshot, native identities and outputs
in the two records, and clean tracked inputs. The parent of the new output
directory must exist outside the checkout. Before execution the wrapper
rejects stale build files and runs R CMD INSTALL --preclean into an empty
library. It records the command, compiler and native output digests in
build.json beside build.log. Keep these files with terminal_release.json.
The checker needs that exact checkout with its build outputs still in place.
It compares the loaded library and current files with the build-time digests.
A temporary pkgload path can differ. The commit and versions are checked
separately from the fixed economic record.

The 504-session fixture runs 30 instruments straight, reopened and after a
real interruption at session 140 during T05's freeze. The failed attempt
must have no partial results. The historical resumed label means a whole-run
retry from pulse one under the same ID. T05 becomes current again at 161.
The independent checks cover sizing, next-open execution, three dispositions,
a stale gap and the holding still frozen at the end. Completed runs must
agree before rounding, then match the terminal comparison target.
Other profiles still use the shared historical helpers. This check gives
no evidence for ordinary, scale, walk-forward or memory benchmarks.

Both checkers build the target in memory from the verified original
`evidence/terminal_release/expected.json` Git pin and the 25 identity
replacements in `evidence/terminal_release/identity_transition.json`
(LDG-3463). The transition binds the comparison evidence under
`dev/audit/ws134/transition/`. A normal comparison requires explicit
maintainer acceptance in the transition record.

For review, add `--review-pending` to either command. The standalone
checker can reuse the saved record and original candidate checkout
(`--repo`) from the definitive run with the checker from this checkout.
A matching pending comparison prints `LDG-3463 PENDING` and exits with
status 2. A release gate requires the success markers and status 0 above.

The child also writes terminal_diagnostic.json in the output directory
(LDG-3462), rewritten at each stage. A stopped run leaves its stage marked
`entered` and later stages `unreached`. Before any final refusal, the oracle
comparison adds a field-level diff against the target (also
terminal_diff.csv), the strategy and config hashes of the four arms, the
snapshot roots, assertion and parity results, raw column schemas and a
recursive schema of the whole compared payload.
The diagnostic report is evidence only and does not change the pass condition.

Only the accepted Cut 49 transition uses the additional --accept flag on
the first command. It requires the repaired scripts with the original
expected.json Git blob d2f5c5752a17d014ca90491812d13ab701467ca3 and the
historical control in ../v0_2_2_release_closeout/evidence/release_gate_terminal_5fb8aad8/.
Only update mode reads evidence/terminal_release/rebaseline.csv. It allows
13 hash replacements and three new sizing counts, with every other field
unchanged. A verified temporary file replaces the pin atomically. This
prints LEDGR_TERMINAL_PIN_UPDATED and cannot certify a build. Once the new
pin is committed, --accept refuses. Ordinary runs never rewrite the pin.

## Ordinary and scale profiles

Run from the ledgr repository root:

```powershell
& "C:\Program Files\R\R-4.6.1\bin\x64\Rscript.exe" `
  dev/bench/v0_2_2_long_window_regression/run_suite.R `
  C:/tmp/ledgr-v022-ws11-base . C:/tmp/ledgr-ws11-record 5 ordinary

& "C:\Program Files\R\R-4.6.1\bin\x64\Rscript.exe" `
  dev/bench/v0_2_2_long_window_regression/summarize_record.R `
  C:/tmp/ledgr-ws11-record

& "C:\Program Files\R\R-4.6.1\bin\x64\Rscript.exe" `
  dev/bench/v0_2_2_long_window_regression/check_record.R `
  C:/tmp/ledgr-ws11-record --self-test
```

The accepted record is copied under `evidence/accepted/`. Future semantic
re-baselines must preserve the prior record and add `rebaseline.csv` naming
the accepted ticket that authorizes each changed surface. Timing noise or a
convenient implementation is not authority to replace a semantic record.

The separate `baseline_757` orientation row runs once on the accepted arm. It
reproduces the four result counts frozen by the post-Cut-3 757-pulse record;
it is not included in timing ratios or the ordinary three-shape budget.

ledgr exports no strategy-state result kind. The harness therefore decodes
`strategy_state` read-only through the public backtest object's `db_path` and
the run ID, rather than claiming an exported state reader. This is the
smallest valid interpretation of LDG-2950's state comparison and changes no
package state.

`record_hashes.csv` hashes LF-normalized record bytes, so a CRLF checkout does
not alter the evidence identity. It excludes only itself.

Every case records the Git status of `R/`, `src/`, `DESCRIPTION` and
`NAMESPACE` and refuses a dirty product tree. Generated `src/*.gcda` coverage
artifacts are excluded; tracked or untracked product source is not.

## Corrected Agent-Provisional Record

The corrected ordinary record compares accepted commit `d08c8f4` with
candidate commit `ff04a32` in five alternating fresh-process pairs per shape.
It completed in 627.47 seconds against the preregistered 1,200-second budget.
Median paired candidate/accepted ratios were 1.011 to 1.024 cold and 0.985 to
0.998 warm; none crossed 1.10, so no retry was triggered. Ordinary peak child
RSS was 815,497,216 bytes.

All cold and warm semantic hashes and the fact-heavy public resolver match.
The feature-gap shape records 1,347 fills and 671 closed trades in every arm,
and both sweep phases record two distinct candidate outcomes. The accepted
orientation run still reproduces 300 fills, 757 equity rows, 379,873
diagnostics and 757 state rows from the `d08c8f4` record.

The checker self-test detects semantic drift, a timing regression without its
retry, a missing ordinary shape, a missing pair, a partial retry, disagreement
between raw elapsed time and `measurements.csv`, a successful process without
a measurement and dirty product provenance. A real mutation multiplying every
strict built-in value by `1 + 1e-6` produces `Semantic drift` for both cold and
warm feature-gap runs. LTB-0153 still fails when one extra strict-feature pass
is injected.

The correction fast profile passed 511 of 511 blocks in 85.07 seconds against
the 112-second bound. This is local regression evidence, not a public or peer
performance claim. The corrected record remains agent-provisional until the
Workstream 11 focused Type 1 re-review and maintainer acceptance.

## v0.2.2 Workstream 54 release record

The retained `evidence/ws54_ordinary/` record compares accepted Workstream 52
product commit `0ffaaa0f` with the current release-evidence commit. Five
alternating pairs completed in 506.74 seconds from frozen checker commit
`c378b7df`. All native stable identities and economic-output hashes agree.
Cold candidate/accepted median ratios are 0.995 (`feature_gaps`), 1.002
(`fact_churn_terminal`) and 1.003 (`availability_sweep`); warm ratios are
0.975, 0.978 and 0.992. No retry was triggered. Peak child RSS is 733 MiB.

The explicitly enabled `evidence/ws54_release/` record covers both release
shapes. EXP-0003 scale is 7,470 sessions by 1,150 instruments and completes at
66.53 seconds cold and 63.47 warm on the candidate, ratios 1.015 and 0.991,
with a 5.03 GiB peak. The 757-session, 600-instrument walk-forward completes at
47.69 seconds cold and 33.77 warm, ratios 1.026 and 0.990, with a 0.82 GiB
peak. The single-pair release clocks are descriptive, as declared by the
manifest; exact native identities, statuses, counts and economic hashes are
binding.

The historical evidence/ws54_terminal/terminal_release.json predates the
fixed snapshot ID in 5fb8aad8. The control for the Cut 49 comparison is
the later release closeout record named above. The WS54 ordinary and
scale results remain historical.
