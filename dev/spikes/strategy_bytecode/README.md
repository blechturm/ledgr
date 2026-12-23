# Strategy bytecode at admission

Role: experimental record, Cut 52 WS90. [Accepted charter with B1](charter_v2.md).
**Inconclusive under charter lines 125–126.** Admission restores bytecode,
but we cannot rule out a construction regression for composed strategies.
[Independent execution review](review.md) reproduced the result.
No production recommendation, timing retry, M1 exception or cut close.

## Reproduce

Windows x64, R 4.6.1, default JIT, optimize 2, debug off, Git, Rtools and
benchmark dependencies. From the repository root use `Rscript.exe --vanilla`
with `dev/spikes/strategy_bytecode/check.R`, then repeat with `--gut`.
[run.R](run.R) alone takes a new output directory. [Build](build.R) and
[only change](admit.patch). First ran the sourced script against WS90 and fork,
then five shapes on 4 instruments × 70 sessions from the
[registered inputs](../../bench/timing/protocols/cut52-helpers-1/workloads.R).
[Checker](check.R) guards package edits and diffs six tables except clocks and
profile counts. After the pilot we collected clocks, separate profiles, then
instrumented cases with one build per arm. Replay runs those cases first.

## Inventory and observations

- [Cases](evidence/cases.csv). One explicit compile per admission, including
  re-admission. None at preflight or recovery. Trusted copies began interpreted.
  The fork ran compiled at calls 1, 25 and 70 in every case, including the inner
  signal. Only the larger WS90 rule changed state by 25. Neither reviewer nor
  executor saw a new diagnostic. Printed notes were observed on console only.
  A closed copy opened in a fresh process without the script, inert by default.
  [Exact comparison](run.R) covered snapshot hash, strategy record, providers,
  readable source, schedule, fills, equity, returns, trades, availability,
  diagnostics, ledger and I001 explanation after checking and removing invocation
  IDs and the event ID prefix. Default schedule and quantities only.
- [Workers](evidence/workers.csv). Both daemons saw compiled code before first
  use, 12/12 samples versus 0/12. Four candidates.
  Serialized closure 637 → 2,147 bytes. Staged invariant in memory 105,888 →
  124,408 bytes (22613550 R/sweep.R:1406). Wire bytes and daemon compilation
  counts were not measured.
- **Gut** removed the ordinary compile in a disposable install. First-call
  bytecode flipped true → false on script, plain, large and transition.
  Signal stayed true. All identities and work matched. Economics alone missed
  the fault. Demoted default function equality and serialization to context.
  Dropped recovery compilation per B1. Discard scratch builds and stores.
- [Direct CPU](evidence/direct.csv), three pairs of 60,000 calls per process,
  February 4 live input, 10 ms ticks (0.167 µs/call). Against WS90, primary
  medians fell 4.92 → 4.08 µs, repeat controls 5.08 → 3.75. Median absolute
  within-state gaps were 0.33 and 0.25. Separately against fixed base both
  primary medians were 3.83, controls 3.92 → 4.08. No resolved advantage there.
- [Clocks](evidence/clocks.csv), ms/action. Two fresh pairs per comparison,
  WS90 then fork twice, base then fork twice. Fork always second. 10 ms / n
  resolution. [Work](evidence/work.csv) matched. Warm includes construction,
  fresh run and fills and equity reads on one unchanged sealed book per process.
  Changed inputs require fresh preparation. Against base, script repeated
  warm 573–577 → 547–553, trust 41–42 → 39–41. No cold claim.

Median repeated construction in ms, 15 actions/process, separate comparisons.

| Rule | WS90 → fork | Fixed base → fork |
| --- | ---: | ---: |
| Script | 48 → 50 | 55 → 50 |
| Plain | 48 → 48.33 | 53 → 49 |
| Large | 49 → 53.33 | 58 → 52.33 |
| Signal | 48.33 → 49.67 | 53.33 → 49 |
| Transition | 53 → 56.67 | 54.67 → 55.33 |

[Parent profiles](evidence/profiles.csv), 10 ms, showed 2 → 27 construction
samples containing cmpfun against WS90, including possible JIT. The transition
increment repeated in review. Its small gap to the inline reference is one
batch tick here. Report separately pending M1 comparability (tickets.yml:11351–60).
Two pairs cannot settle it. Avoid claiming equal speed or offsetting with run gains.

Signal first setup was 80/100 versus base 50/50, already 90/90 on WS90.
Base preflight only checks the marker (19c05266 R/strategy-preflight.R:93).
Helper preflight was 5.25/5.75 versus inline 3.63/3.63, also elevated on WS90.
Keep both visible outside the patch attribution. Sweep including transport took
1,080/1,060 versus base 1,030/1,030. Profiled repeats and independent replay
reversed that direction. Parent profiles cannot separate worker and non-R costs.
