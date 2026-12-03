Mode: Decision synthesis for ledgr, an R backtesting package. You are a fresh
session. You write the synthesis of the RFC cycle "A plain test suite": the
document that, once the maintainer accepts it, binds the next test cut.

Read, in C:/Users/maxth/ledgr-wt/cut29-review (detached at 02c8bffe):
- inst/design/rfc/rfc_test_suite_plain_v0_2_x_seed.md (seed v1, Claude)
- inst/design/rfc/rfc_test_suite_plain_v0_2_x_response.md (Type 2, Codex)
- inst/design/rfc/README.md, the row `test-suite-plain` (the maintainer's
  decision after the response)
- inst/design/contracts.md (rule groups, anchors `contract-...`; in
  particular contract-verification-release-gates and
  contract-verification-store-and-codebase-gates, and
  contract-execution-fold-core on debug mode)
- dev/test_cut/evidence/ldg3299/README.md (Cut 29's close record)
- tests/README.md and a sample of tests/testthat/ (what exists today)
- inst/design/rfc/rfc_test_lanes_v0_2_x_synthesis.md (withdrawn; the form of
  a synthesis in this repo, and what not to repeat)

Binding inputs (settled; do not argue them back):
1. The seed's Section 2 (maintainer, 2026-12-03): no time gates; ledgr is
   the product, not the test suite; brittle patterns go; Cut 29 closed as
   is; the test-lanes synthesis is withdrawn.
2. The maintainer's decision after the response (2026-12-03): start from
   scratch. The old suite moves out of tests/ (a git tag plus
   dev/old-tests/, outside the package and CI) as a read-only reference,
   never edited or copied; tests/testthat/ starts empty under rules written
   first; each topic is written from its contract section plus a short list
   mined deliberately from the old suite (named defects, ticket-sourced
   cases, defaults and shapes); the pin fixtures move over as data; a pilot
   of config construction, fold accounting and canonical JSON is read by
   the maintainer before the rest; the old suite is deleted when the new
   one detects the registered fault set. Reason: agents copy what is in the
   repo, so old tests left in place stay templates.
3. Order (maintainer, 2026-12-03): the test rebuild cut comes before the
   product cleanup cut; the product cleanup then runs on the new suite; the
   governance cut follows and is small, because the rebuild already removes
   the test machinery.
4. From the response, adopted: claims are dropped entirely (registry, IDs,
   view, index, reconciliation, and no replacement checker); no general fold
   observer (test planner, lot and carrier producers directly and check
   integration through run output; delete checks whose only promise is
   statement placement); contracted byte formats keep literal byte/root
   oracles (JSON durable bytes, snapshot identity) while incidental ones go
   (%.17g text, .rda metadata, source layout); contracts and pins are not
   the whole oracle (public defaults, shapes, missing values, cleanup are
   mined too); debug parity and Windows/Linux checks stay; the 80 % coverage
   clause and the structural checks in the verification contracts need an
   explicit decision, not a silent drop.
5. The maintainer asks for costs first and no praise; earlier agents praised
   and elaborated a "claims" concept into thousands of lines. Introduce no
   new organising concept: no registry, ID scheme, lane, ledger or gate.

Write the synthesis so the next test cut can be cut from it directly:
- **The rules** for the new suite, as short checkable prohibitions and
  requirements (what a test file looks like, its header naming contract
  rule groups, fixtures and helpers, value comparisons, allowed byte
  oracles, skips, no introspection, no gates). Ordinary code review checks
  them; no tool enforces them.
- **The move**: what goes to dev/old-tests/ and the tag, what moves to the
  new tests/ (pin fixtures, any helper genuinely needed), what is deleted
  with the old suite (control plane, claims files, profiles, gates, runner
  and gate tools, probe engine), and how CI looks afterwards (plain
  R CMD check and testthat on Linux and Windows and the R floor; a
  minimal-dependency check job per the response's point 7; debug parity as
  a fixed comparison; coverage reported).
- **Mining**: how a topic's short list is produced from the old suite, in
  ordinary cut evidence (no new record format), and what it must contain.
- **The pilot**: the three topics, what the maintainer reads, and what
  decides continue / adjust / stop. Size is measured by the pilot, not set
  in advance.
- **Acceptance of the rebuild**: one fault run on the new suite detecting the
  registered faults (keep the response's conditions: clean baseline,
  registered debug modes and bounds, controls, misses explained);
  every contract rule group read once with gaps recorded in plain cut
  evidence; R CMD check and CI green; the old suite then deleted. No
  completeness certificate, no coverage gate.
- **Contract edits** needed (the coverage clause, structural checks), each as
  a decision for the maintainer with a recommendation, or routed to the
  governance cut.
- **Open maintainer decisions**, if any remain, each with an example and a
  consequence per option and a recommendation. Keep them few.

Form: follow the header form of the test-lanes synthesis (Author: Codex,
Mode: Decision synthesis, Status: draft for the maintainer, Inputs).
Numbered sections. Plain, brief: aim for well under the length of the
test-lanes synthesis. No praise. Cite places by path and section.

Rules: work only in C:/Users/maxth/ledgr-wt/cut29-review; write only in
C:/Users/maxth/ledgr-wt/cut29-review-out/plain_rfc. Absolute paths and
`git -C`; never `cd X && ...`. If git refuses the worktree for ownership, set
GIT_CONFIG_GLOBAL to C:/Users/maxth/ledgr-wt/cut29-review-out/review_gitconfig.
Edit no tracked file; do not commit. Do not run the test suite or R. Do not
touch E:, ledgr-research or vendor data.

Write one file:
C:/Users/maxth/ledgr-wt/cut29-review-out/plain_rfc/rfc_test_suite_plain_v0_2_x_synthesis.md
