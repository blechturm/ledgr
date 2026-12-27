# Revision 61 · M1 advisory comparison

[Revision 61](https://github.com/blechturm/ledgr/blob/5d0a114a/inst/design/ledgr_v0_2_3_spec_packet/macro_plan.md#revision-61)
arrived during Cut 60 verification. This one-off observation supports
WS11b and WS12. It adds no automation, dependency, gate or cleanup work.
Baseline v0.2.2 at 7539be452ad15f5ee39e408d14c25f83aa58389b.
Candidate e3a31fe58456f8feec6eb4991dd44c0974957028 includes M1 research
repairs and the Cut 58 register. It excludes the separate Cut 58 product
tracks and pending reopening changes. WS13 must identify the eventual
integrated source before attributing these observations to a release.

## What was counted

Temporary git archives of R/ only, parsed with Windows R 4.6.1 and source
references. Exclude generated R/cpp11.R, native code, non-R data, tests,
tools and development evidence. Count direct top-level assignments of
the form `name <- function(...)`. Ignore aliases, generated functions and
default arguments. Measure assignment line span including internal comments
and blanks. Walk each function body once. Count if, for, while, repeat and
switch calls, excluding short-circuit operators and individual switch
alternatives. Count decisions first outside nested function bodies, then
including them. Maximum nesting counts simultaneously enclosing decision
calls along the expression tree, carrying depth into nested bodies.
These are syntax counts, not execution frequencies or cyclomatic scores.
Percentiles use quantile type 1.

| Measure | v0.2.2 | Cut 60 candidate |
| --- | ---: | ---: |
| R files / named definitions | 128 / 1,905 | 163 / 2,139 |
| Line span median / p95 / max | 16 / 98 / 787 | 15 / 82 / 1,134 |
| Decisions outside nested bodies / including nested | 4,659 / 5,147 | 5,197 / 5,926 |
| Decisions p95 outside / including nested | 8 / 9 | 8 / 9 |
| Nesting p95 / max | 2 / 9 | 3 / 9 |
| Nonlocal assignment sites / definitions containing them | 92 / 30 | 236 / 28 |
| Distinct apparent cross-file caller–callee pairs / p95 callees per definition | 1,596 / 4 | 2,314 / 5 |
| Definitions sharing deparsed body / groups | 18 / 8 | 16 / 7 |

Count `<<-` or `->>` calls, including replacements, without counting
environment writes or assign(). For dependencies match bare call heads
to other-file top-level definitions once per caller. This misses dispatch,
callbacks, aliases and generated code and can misattribute shadowed names.
A file is not an owner. Count identical body deparses at width 500 with
keepInteger, ignoring formal arguments and source locations. No
near-duplicate detector. The longest repeated pair is eight lines at
both revisions. In the candidate, close.ledgr_indicator_dev and
close.ledgr_pulse_context (indicator-dev.R:199, pulse-snapshot.R:310)
both release a snapshot and clear local references. Shared behavior alone
does not warrant a new abstraction.

## Decisions for maintainers

* R/fold-loop.R:50, ledgr_fold_envelope_plain, spans 1,134 lines with
  12 decisions outside nested functions, 145 including them, 39 nested
  functions, 112 nonlocal assignments and 89 apparent cross-file callees.
  The four-line wrapper at 1228 selects how the same body runs.
  The prior ledgr_fold_envelope at fold-engine.R:1577 had 31 / 53
  decisions in 524 lines. Its memory and durable handlers separately
  contained 31 and 22 decisions inside closures. These scopes changed
  with consolidation. The concentration is intentional. Use the
  [ownership map](../ownership.md) for phase handoffs, stops, publication
  and rollback, and the [review](reviews.md) for header corrections.
  Retain the hashed frame and publisher.
* Public wrappers can hide work. Old ledgr_walk_forward had 22 / 23
  decisions in 215 lines. The current wrapper at walk-forward.R:90
  delegates to ledgr_walk_forward_impl at 117, with 20 / 21 in 233 lines.
  Trace test admission separately from publication for the pending repair.
  The largest current count outside nested functions is 83 in
  ledgr_carrier_problem at fold-carrier.R:220. Leave validator splitting
  deferred. WS11b should check whether overlapping inspection reads own
  duplicate rules when the integrated exports are available.
* For co-change, group `git log --no-merges --no-renames --name-only`
  by commit across the two revisions. Of 1,705 nonmerge commits, 210
  changed included R paths and 139 touched multiple ones. Count unordered
  pairs once per commit. backtest-runner.R paired with fold-engine.R and
  output-handler.R 22 times each and sweep.R 20 times. sweep.R and
  walk-forward.R paired 17 times. This includes deletions and deliberate
  migrations. It cannot establish recurring cost or direction of dependency.
* Actual research repair spread matched the expected owners. Cut 59
  changed only sweep-retention.R and business-objective.R in production.
  Cut 60 needed only the latter. The shared ordered-ID validator grew
  from 29 to 36 lines (3 to 4 decisions). The diagnostic snapshot function
  grew from 50 to 76 lines (4 to 8). Input agreement belongs at construction.
  Sweep comparison at sweep-filter.R:211-231 remains an independent
  check against the actual sweep. Neither rule was copied into producers.
  Public regression controls needed no private access. No store, execution,
  hash scheme or unrelated contract change was necessary.
* WS3 and WS9a should use the [existing handoff](referrals.md) to
  distinguish reusable preparation from fresh verification. WS12 should
  link the ownership map and stop witnesses from maintainer notes.
  WS13 should refresh affected figures or record remaining gaps for
  v0.3.1. No performance inference or certification decision follows.
