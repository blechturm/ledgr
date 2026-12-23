# Strategy bytecode at admission

Role: experimental record, Cut 52 WS90. [Accepted charter with B1](charter_v2.md).
**Inconclusive under “One disposition”.** Admission restores live bytecode.
Adverse first signal setup and worker observations remain unresolved.
No production recommendation, timing retry, M1 exception or cut close.

## Reproduce

From the repository root with Git, Rtools, the package and benchmark dependencies
on the library path, Windows x64 R 4.6.1, default JIT and optimize 2, debug off,
run each command separately. The checker builds the packages again from Git
in scratch. Allow several minutes. The runner alone takes a new output directory.

```
Rscript.exe --vanilla dev/spikes/strategy_bytecode/run.R <new-directory>
Rscript.exe --vanilla dev/spikes/strategy_bytecode/check.R
Rscript.exe --vanilla dev/spikes/strategy_bytecode/check.R --gut
```

[Build](build.R) and [only change](admit.patch). First ran the sourced script
against WS90 and fork, then extended to five shapes on 4 instruments × 70
sessions from the [registered inputs](../../bench/timing/protocols/cut52-helpers-1/workloads.R).
[Checker](check.R) compares all six [tables](evidence/) including work, bytecode,
sample positions by design and transfer sizes. Only clock values and profile
counts vary. It checks package edits before and after, including on failure.
The executor collected fresh processes in batches with the same scripts,
building each library once. The checker repeats from scratch.

## Inventory and observations

- [Cases](evidence/cases.csv). One explicit compile per admission, including
  re-admission. None at preflight or recovery. Trusted copies began interpreted.
  The fork ran compiled at calls 1, 25 and 70 in every case, including the inner
  signal. Only the larger WS90 rule changed state by 25. No new diagnostic seen.
  A closed copy opened in a fresh process without the script, inert by default.
  [Exact comparison](run.R) covered snapshot hash, strategy record, providers,
  readable source, schedule, fills, equity, returns, trades, availability,
  diagnostics, ledger and I001 explanation after checking and removing invocation
  IDs and the event ID prefix. Default schedule and quantities only.
- [Workers](evidence/workers.csv). Both daemons saw compiled code before first
  use, 12/12 samples versus 0/12. No observed change through four candidates.
  Closure serialization grew 637 → 2,147 bytes, staged object 105,888 → 124,408.
  These measure different objects. No wire-byte or daemon compile-count claim.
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
- [Clocks](evidence/clocks.csv) in ms/action, two alternating fresh pairs per
  comparison. Tick per batch divided by n. [Work](evidence/work.csv) matched.
  Reused one unchanged sealed book per process. Warm includes construction,
  fresh run, fills and equity reads, excluding ingestion. Changed inputs require
  new preparation. Against base, script repeated warm 573–577 → 547–553,
  construction 54–56 → 50, trust 41–42 → 39–41. Against WS90 construction
  47–49 → 50. [Separate 10 ms parent profiles](evidence/profiles.csv) saw
  2 → 27 construction samples containing cmpfun, including possible JIT.
- Signal first setup cost 80/100 versus base 50/50, also elevated on WS90.
  Repeated construction reversed direction. Base signal preflight returns a
  marker verdict (19c05266 R/strategy-preflight.R:93), with no equivalent
  inner validation or trusted reconstruction. Helper list preflight cost
  5.25/5.75 versus 3.63/3.63 for the inline reference, already elevated on
  WS90. No compilation there. Composed construction 56/54.67 versus 54.67
  both times. Keep these costs visible separately per tickets.yml:11351–60.
  Sweep including transport took 1,080/1,060 versus base 1,030/1,030.
  Profiled repeats reversed that direction, yet remained slower against WS90.
  Parent samples cannot assign daemon or non-R costs. Resolve before promotion.
  No general inference about other rules, hosts, cold startup or M1 compliance.
