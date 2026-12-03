Mode: Type 2 response to seed v1, independent source review.

Prune the machinery, retain useful tests, and rewrite the parts that need it.
P0 does not establish that a wholesale rebuild costs less. It adds compulsory
rewriting, helper approvals and coverage bookkeeping before demonstrating a
simpler suite. Use a small pilot to choose how much rewriting is justified.
Section 2's decisions stand, including Cut 29's closure and withdrawal of the
test-lanes synthesis. This review used checkout `0db32a57`; no R, tests or
timings were run, and no tracked files were changed.

1. **P0, Q5: choose pruning with selective rewrites.** Pruning costs reading
   54,121 existing test lines; rebuilding adds writing and reviewing the
   proposed 20,000 lines without avoiding old-regression review. The plain
   alternative is ordinary testthat files, small fixture constructors, direct
   assertions and standard package checks. Remove the claims/profile/gate dependencies
   together, then simplify tests by topic. Do not retain the old machinery
   merely to authorize its deletion, or replace it with a block disposition
   database. The close record reports maintained source falling from 98,037
   to 72,334 lines: pruning removed 25,703 lines. Its complete-suite time fell
   only 11%, to 1,391.68 seconds. That establishes disappointing runtime
   improvement, not that rewriting is cheaper.

   Pruning costs reading the existing 54,121 test lines and separating useful
   assertions from infrastructure. It can leave duplication and hidden helper
   dependencies. Rebuilding costs writing and reviewing the proposed 20,000
   lines, **plus** reading old regressions and scenarios to discover omissions;
   a contract-only rewrite cannot avoid that second cost. It risks losing
   interactions while preserving headings. Both need regression triage and
   verification. Selective replacement makes review smaller and preserves
   working examples. A final deletion commit is possible; it is not evidence
   that the replacement preserves behaviour.

2. **P0 steps 0-1: retain the pilot, change its question.** Pilot config
   construction, fold accounting and canonical JSON. Simplify the existing
   config file; rewrite the probe-dependent accounting case; retain JSON's
   contracted byte checks. This tests where pruning suffices and where writing
   afresh helps. Read the corresponding old tests and helpers: the instruction
   to read only old pin fixtures conflicts with preserving regressions whose
   inputs and assertions live in those files.

   The maintainer owns the pilot and decides after these three topics. Review
   actual files, fixture setup, before/after line
   counts including helpers, clean results, relevant fault detections and
   elapsed times. Include an overflow refusal, a restart, no-lookahead and a
   numeric pin comparison on both operating systems and debug settings.
   Decide then: continue selectively, rebuild a particular topic, or stop.
   Cost: three topics and their checks before committing to the remaining
   suite; not a new pilot framework. Per-topic hard limits and permission for
   every helper invite compressed tests, duplication and repeated maintainer
   turns. Use the pilot's size as a review prompt, with ordinary code review
   for helpers.

3. **P0 step 3: acceptance needs behaviour, not four substitute scores.**
   Retain detection of the 123 currently applicable product faults as a
   one-time comparison for this test cut. A detection requires a passing clean
   baseline, an installed and exercised mutation, and a relevant failing
   assertion or expected refusal; an injection error or unrelated crash does
   not qualify. Preserve the existing controls. The faults have registered
   debug modes and publication bounds; one campaign must preserve those
   conditions, not run everything under one arbitrary setting. A genuinely
   obsolete fault needs a stated reason, not retention of dead product code.
   Cost: a mutation campaign and investigation of misses, beyond normal tests;
   do not turn 123 into a permanent suite architecture.

   Read all 82 contract groups once during the cut and identify tests for
   their consequential behaviours. A header naming a group does not cover its
   clauses or interactions; an excuse register would recreate claims under
   another name. Record actual gaps and decisions in ordinary cut evidence.
   About ten CI minutes is a feedback target, never an acceptance threshold;
   record the complete ordinary-suite clock separately from installation,
   coverage and package check. Report coverage without a percentage gate,
   using uncovered code to guide review. A plain package accepts understandable
   tests, preserved regressions and passing package checks; it does not need a
   lasting completeness certificate.

4. **Q5's size target: possible aspiration, unsupported estimate.** I counted
   82 anchor definitions. Their sections span 8-208 physical lines, including
   intervening headings; fold core has 185, carrier 113, and strategy
   reproducibility 208. A uniform 150-300 test lines per group has no semantic
   basis. The three complete files sampled were:

   | File | Physical lines | Test blocks | Claim-declaration lines |
   | --- | ---: | ---: | ---: |
   | `test-config-construction.R` | 251 | 6 | 6 |
   | `test-fold-accounting.R` | 472 | 18 | 29 |
   | `test-json-durable-bytes.R` | 282 | 4 | 8 |

   Config already uses direct literals and refusals: removing declarations
   alone leaves 245 lines, before accounting for its fixture helpers.
   Accounting's next-open probe case occupies lines 253-322; replace it with
   distinct instrument opens and assertions on resulting fills and fees.
   Retain the cost-order arithmetic, FIFO legs, fractional closes, refusal
   precedence and restart examples. Its replay driver also needs numeric
   comparisons instead of formatted text. JSON needs exact serialization
   examples and locale tests; incidental closure fingerprint pins can become
   identity sensitivity checks. These are different jobs, not one template.

   Reaching 20,000 from 72,334 means removing 72% of maintained source.
   The seed's 23,741 machinery lines include 5,684 generated lines already
   excluded from 72,334. Even subtracting every listed maintained component
   leaves 54,277 lines; reaching 20,000 still removes 63% of that remainder.
   Helper removal also creates replacement work. The sample supports
   simplification, not a validated 20,000-line forecast or ten-minute runtime.
   Cost: measure the pilot rather than commission enough rewriting to satisfy
   an arbitrary ratio to `R/`.

5. **Q1: drop claims, including the proposed replacement checker initially.**
   Cost: one review of 82 groups and 116 ticket-sourced entries, then ordinary
   test maintenance. Use brief links and regression explanations; delete the
   registry, IDs, generated index and detecting-block reconciliation.
   Brief contract links in file headers are navigation. Keep defect explanations
   next to regression tests. I reproduced 74 groups in literal declarations;
   the eight absent include prepared views, trade statistics and diagnostic
   inputs. Their absence demonstrates a metadata gap, not necessarily a test
   gap. Resolve them by reading tests during the cut. Add a trivial anchor-list
   comparison later only if it saves demonstrated work; it must not become a
   coverage authority. No synchronized records remain to maintain.

6. **Q2, P4: prefer module and end-to-end checks; do not install a general
   fold observer.** Cost: review the 39 probe sites and rewrite necessary
   assertions; an observer adds a production interface to maintain. Test
   existing planner, lot and carrier producers directly,
   then check their integration through run/sweep output. Public output alone
   cannot establish every internal producer invariant. The contracts explicitly
   require module tests, so deleting those obligations because probes are
   brittle would lose evidence. The accounting example above can use fills;
   failure atomicity can use an existing dependency boundary and inspect
   persisted effects. Delete checks whose only promise is statement placement.

   A new observer would add a production interface, callback ownership and
   lifetime rules, hot-loop work and its own tests. The 820-line probe helper
   shows the cost of general observation machinery. If a necessary invariant
   truly lacks an existing boundary, propose a narrow product refactor with
   its own justification. Do not extend pulse plumbing merely to reproduce
   all 39 probes. Cost: case-specific rewrites and some direct module setup;
   no perpetual observation API.

7. **Q3, P2: use a clean minimal-dependency check job.** Cost: one additional
   dependency configuration and package check, using standard job logs.
   Merely setting
   `_R_CHECK_FORCE_SUGGESTS_=false` permits missing Suggests; it does not remove
   installed ones. The current workflow installs check dependencies, and
   `testthat` itself is a Suggest. Literally installing no Suggests cannot run
   this suite. Install hard dependencies and the few direct test dependencies,
   keep unrelated optional packages out of the visible libraries, and run
   package check. Keep another ordinary job with optional packages present.
   This replaces the custom copied-library manifest and profile runner, not
   the missing-dependency scenario that found the TTR defect.

   Use package-availability skips for adapters and worker packages. Reserve
   `skip_on_cran()` for genuinely unsuitable workloads; otherwise P2 can hide
   core tests merely because they use workers today. Exercise non-CRAN tests
   in CI with `NOT_CRAN=true`; no custom library protocol is needed.

8. **Q4, P7: measure faults at a substantial test cut and before release.**
   Cost: a complete campaign covers at least 123 fault cases plus clean runs
   and controls, with anchor repairs and miss review; runtime was not measured
   here. Use targeted faults on demand during development; use the complete applicable
   set after broad suite deletion and before release, investigating changes
   since the last comparable campaign. Do not run all faults on every push or
   every unrelated cut. Cost: occasional campaign compute plus source-anchor
   repairs and miss review; those repairs are themselves maintenance machinery
   and should remain outside test execution. Keep small ordinary regressions
   for failures exposed by heavy protocols. The close record names five faults
   detected only in review: moving heavy work to scripts must not remove their
   everyday detectors. Worker-channel evidence is separate: the current fault
   runner explicitly says workers load the unmutated build.

9. **P0's inputs, P6: contracts and pins are not the whole oracle.** Existing
   tests also preserve public defaults, shapes, missing-value handling and
   resource cleanup. For example, config tests check the default next-open
   model, omitted-universe expansion and construction writing no run row;
   `contract-config-construction` does not enumerate those assertions. Use
   exported API documentation, runnable examples and existing regression
   cases alongside contracts. Preserve useful behaviour until the maintainer
   deliberately changes it; do not automatically promote every incidental
   assertion into a contract. Cost: focused triage, including the seven named
   regressions and the ticket-derived cases, which a rewrite cannot avoid.

   P6's demand that a reference implementation become product code or vanish
   is also too broad. Moving an oracle into `R/` destroys its independence and
   adds product maintenance. The 610-line history helper copies old compilers
   and still calls current dictionaries; replace it with small literal segment
   counts and boundary/refusal examples, retaining large comparisons as dev
   evidence if needed. Small independent arithmetic in a test is legitimate.
   Fresh temporary snapshots and explicit cleanup are ordinary helpers;
   namespace-wide code hashing to invalidate cached reference runs is not.

10. **P0/P1 omit operational debug parity and platform evidence.**
    `contract-execution-fold-core` says debug changes assertions only and
    rejects mismatched worker modes. Preserve the suite debug-on requirement
    and parity on/off from pulse plumbing. Start separate installed-package
    processes with the setting fixed before load, confirm the observed mode,
    run module properties with debug on, and compare the same deterministic
    economic outputs and production refusals across modes. Two green runs alone
    are not a direct parity comparison. Keep one debug-only malformed-handoff
    check and the worker mismatch refusal. Cost: another suite execution plus
    a small fixed comparison; no parity registry or fold mode branch.

    Keep Linux and Windows checks and the supported R floor. Compare ordinary
    numbers as numbers, retaining exact pin comparisons where required and
    using tolerances only for justified numeric properties. Compare UTC values
    as UTC, and test locale-sensitive ordering, paths, locks, connection closure
    and workers where relevant. Do not require a particular non-C locale on
    every machine; select supported locales per job and retain evidence of a
    nontrivial ordering difference. Cost: platform job time and a few focused
    cases, not platform-specific golden outputs.

11. **P4/P5, Section 6: distinguish incidental representation from product
    format, and preserve pin trust explicitly.** `contract-json-durable-bytes`
    defines exact JSON bytes; `contract-snapshot-identity-and-verification`
    defines binary encoding and roots. Numeric equality after decoding cannot
    detect an identity-format change. Keep those literal byte/root oracles.
    Remove incidental `%.17g`, `.rda` metadata and source-layout expectations.
    Coverage instrumentation must not dictate product identity semantics.

    Frozen outputs are independent of today's implementation, but an older
    engine can contain bugs. Keep each pin's commit, exact inputs/seed,
    projection, source digests and accepted differences in its existing
    provenance note. Parse selected CSV columns explicitly, preserve missing
    values and literal `NA` identifiers, and assert schema and row ordering;
    do not introduce a fixture-format framework. Retain a few hand-calculated
    accounting examples and no-lookahead checks alongside pins. Run extraction
    only when changing fixtures, into a temporary directory, review the value
    diff and its authority, and never regenerate expected values from the
    implementation under test. Cost: a small reader and human review per
    fixture change, without extractor execution during tests.

    Section 6 cannot promise unchanged contracts: `contract-verification-release-gates`
    currently requires 80% coverage, and `contract-verification-store-and-codebase-gates`
    requires several structural checks. If adopted, revise the coverage clause
    and workflow explicitly; retain, move to dev checks, or retire the
    structural obligations. A blanket source-reading ban cannot silently
    remove them. Cost: targeted contract/workflow edits, not another control
    plane. A proposal with no ordinary-package precedent is a warning sign:
    require a concrete need before building its machinery.

Source locations: [seed](C:/Users/maxth/ledgr-wt/cut29-review/inst/design/rfc/rfc_test_suite_plain_v0_2_x_seed.md),
[contracts](C:/Users/maxth/ledgr-wt/cut29-review/inst/design/contracts.md),
[test instructions](C:/Users/maxth/ledgr-wt/cut29-review/tests/README.md),
[close record](C:/Users/maxth/ledgr-wt/cut29-review/dev/test_cut/evidence/ldg3299/README.md),
[withdrawn synthesis](C:/Users/maxth/ledgr-wt/cut29-review/inst/design/rfc/rfc_test_lanes_v0_2_x_synthesis.md).
Samples and helpers are under
[tests/testthat](C:/Users/maxth/ledgr-wt/cut29-review/tests/testthat);
fault execution is described in
[fault_run.R](C:/Users/maxth/ledgr-wt/cut29-review/dev/test_cut/fault_run.R:1).
