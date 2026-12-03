Verdict: CHANGES_REQUIRED

Mode: Type 1 focused re-review of LDG-3296, Cut 29, workstream 51, re-review 2.
Independent fresh session; author of neither the work nor either earlier review.
Reviewed HEAD: 6bd22aa8c98d323271242e9818a9f825b57b8dc1.
Correction range: 5cd5039b..6bd22aa8 (implementation at 3e02448c).

Finding 1 remains incomplete. Findings 3 and 4 are resolved. The remaining
issue implements the existing cache requirement; it raises no design question.
A further correction round requires maintainer disposition under
inst/design/rfc_cycle.md:328-329.

Repository paths below are relative to C:/Users/maxth/ledgr-wt/cut29-review.

Finding 1: reference cache, not resolved in full.

Place: tests/testthat/helper-shared-fixtures.R:176-193, especially 185-189;
ledgr_test_scenario_key() at 200-207 and the reuse decision at 216-218.

The original scalar factory now works. Both lifecycle_demo.R and an independent
testthat run produced quantity 1, then quantity 2 on a new copy, then reused
the unchanged quantity-2 scenario. Repeated unchanged default keys were equal,
and an unchanged default request reused frames. I found no spurious rerun in
those cases. The lifecycle's direct environment capture also runs afresh twice.

Two paths still reuse frames after their configuration changes:

- The environment refusal is shallow: "is.environment(value)" checks only
  the immediate captured value. An experiment capturing config = list(box =
  box), where box is an environment, gets a non-NULL key. Changing box$qty
  from 1 to 2 leaves that key unchanged. The second reference request issues
  no path and returns first-fill quantity 1; an uncached run returns 2.
- At the function recursion limit, "inner <- if (depth < 3L) ... else NULL"
  is followed by "if (is.null(inner) && depth < 3L) return(NULL)". At depth
  3 the unknown captures are accepted as source alone. Two experiments
  configured through three wrapper closures around a quantity reader get
  the same non-NULL key for quantity 1 and quantity 2. Again the second
  request issues no path and returns 1, while an uncached run returns 2.

These were actual runs of supported experiments, not just hash comparisons.
The helper was sourced into the environment of a test file executed by
testthat::test_file(..., package = "ledgr", load_package = "installed").
The quantity is read while constructing the experiment, then captured as a
number by the strategy, so strategy preflight accepts both experiments.

Minimal probe definitions, inside that test environment:

```r
reader <- function(qty) { force(qty); function() qty }
wrap <- function(next_fn) { force(next_fn); function() next_fn() }
make_experiment <- function(read_qty) {
  force(read_qty)
  function(snapshot) {
    qty <- read_qty()
    strategy <- function(ctx, params) {
      x <- ctx$flat(); x[["A"]] <- qty; x
    }
    ledgr_experiment(snapshot, strategy,
      opening = ledgr_opening(cash = 5000), cost_model = ledgr_cost_zero())
  }
}
cfg_factory <- function(config) {
  force(config)
  function(snapshot) {
    qty <- config$box$qty
    strategy <- function(ctx, params) {
      x <- ctx$flat(); x[["A"]] <- qty; x
    }
    ledgr_experiment(snapshot, strategy,
      opening = ledgr_opening(cash = 5000), cost_model = ledgr_cost_zero())
  }
}
```

For the depth case, assign make_experiment(wrap(wrap(wrap(reader(qty)))))
to costed_run$experiment, first for qty = 1, then for qty = 2. For the list
case, create box <- new.env(parent = emptyenv()), set box$qty <- 1, assign
cfg_factory(list(box = box)), request the reference, set box$qty <- 2, and
request it again. Assign through environment(ledgr_test_reference)'s
ledgr_test_references binding. At each request compare the scenario key,
length(ledgr_test_fixture_state$issued), the reference's fills$qty[[1L]],
and ledgr_test_scenario_run()'s fills$qty[[1L]]. Both cases yielded:

| Configuration | Key changed | New reference path | Cached first quantity | Uncached first quantity |
| --- | --- | --- | ---: | ---: |
| quantity 1, initial request | initial | yes | 1 | 1 |
| quantity 2, second request | no | no | 1 | 2 |

This still misses decision 6, tickets.yml:5406-5408: "changed inputs,
strategy/configuration, fault or debug mode execute afresh." It also makes
README.md:190-192's "An experiment whose captures have no stable identity
always runs" too broad, as well as the unchanged-only reuse statement at
116 and LDG-3296's correction/completion evidence at tickets.yml:10672-10674.

Exact correction: return NULL when the capture traversal reaches its depth
limit instead of accepting a source-only function identity. Inspect captured
composite values recursively, including their attributes and contained
functions, or decline identity for unsupported composites. An environment,
external pointer or weak reference anywhere in the captured configuration
must propagate the uncachable result. Preserve unchanged scalar reuse and
keep mutable fixture caches outside the identity. Add both controls to the
one-off lifecycle demonstration and update its recorded output and the
README/ticket completion statements after they pass. No product change is
needed. This is the unresolved part of finding 1, not an additional finding.

Finding 3: per-event positions, resolved.

Place: tests/testthat/helper-shared-fixtures.R:283-290. The expected movement
comes from signed fill legs:
`moved[is.na(moved) & r$ev$event_type != "FILL"] <- 0`
gives legless non-fill events zero movement and leaves missing FILL legs
as failure. It no longer copies the asserted ledger delta.
The cumulative comparisons remain per instrument. Lines 296-300 retain
CLOSE-before-OPEN ordering for the lot-close check.

dev/test_cut/checker_validation.R:33-78 now includes both legless controls,
the cancelling-delta control, a clean reversal and removal of each required
rule. Its rerun reported "20 of 20 checks as expected": both legless +1
cases and the cancelling deltas reported exactly lots_position; the clean
costed run and close-before-open reversal reported no violation. Removing
lots_position made all four controls requiring it fail validation.

The first file's legitimate invariant case still passes. The whole first
file passed all seven blocks, 13 expectations, in separate installed-package
processes with debug observed off and on. The file explicitly excludes
DISPOSITION and corporate-action postings; this correction introduces no
defect within its stated scope. README.md:193-195 and the checker evidence
accurately describe the correction.

Finding 4: execution evidence, resolved.

Place: dev/test_cut/evidence/ldg3296/verify/commit.txt identifies
3e02448cfd88c5806ca2b089c0aca31af4189ea1. The six ordinary summary/census
pairs now include heavy_d0 and heavy_d1. Independently computed static
preflight contains 1,377 blocks. Every census has unique keys and exactly
matches its profile selection; in each debug mode the three profiles form
the complete, non-overlapping preflight set. Each summary agrees with its
census, including skips and zero failures:

| Profile | Blocks | Debug off: passed / skipped | Debug on: passed / skipped |
| --- | ---: | ---: | ---: |
| fast | 655 | 655 / 0 | 655 / 0 |
| review | 540 | 537 / 3 | 539 / 1 |
| heavy_protocol | 182 | 182 / 0 | 182 / 0 |

LTB-0021, the formerly absent chunked-reader witness, passes in both heavy
censuses. The review skips match README.md:215-216. The isolated CRAN census
also exactly matches fast selection: 652 passed, two skipped, one error;
the first-file blocks and claims-view block pass. The previously dispositioned
missing-TTR error remains correctly identified and routed.

README.md:200-242 records the common revision, runner entry points and modes,
environment, counts, skips and older CRAN error. The summaries record R 4.6.1,
testthat 3.3.2, Balanced power and affinity 0xFFFFFF. LDG-3296's verification
evidence at tickets.yml:10675 agrees. The later evidence commit changes no
tests, tools or product relative to 3e02448c. These records close the missing
heavy-profile requirement; I did not rerun the suite or fault harness.

Verification for this review used only
C:/Program Files/R/R-4.6.1/bin/x64/Rscript.exe from the requested output
directory, with C:/Users/maxth/ledgr-wt/cut29-lib first on .libPaths().
Both named demonstrations ran with --repo pointing to the review worktree;
checker_validation.R also used the specified --pin. Static census and claims
index checks passed. R/ and src/ have no committed diff from installed-build
source 126e4196 through reviewed HEAD. No tracked file or pin record was
changed. No other blocking finding is raised.
