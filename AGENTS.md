# ledgr Agent Notes

This repository is an R package for deterministic, snapshot-backed,
event-sourced backtesting. Keep changes scoped to the active ticket and preserve
the execution contracts in `inst/design/contracts.md`.

## Core Rules

- Do not add a second execution engine. `ledgr_run()` is the committed-run
  execution entry point. `ledgr_sweep()` must share the same internal fold core and
  must not introduce a second execution path. One fold core means one set of
  semantics: do not add a new execution-mode branch (`availability_active` or
  equivalent) to fold, run, sweep or walk-forward code. Dense mode is frozen
  until the execution-core consolidation removes it (macro plan, 2026-10-14).
- Do not bypass snapshot creation, sealing, hash verification, or no-lookahead
  pulse execution.
- Interactive tools must remain read-only against persistent ledgr tables.
- Functional strategies must return full named numeric target vectors, or use an
  explicit wrapper such as `ledgr_signal_strategy()` that maps to those targets.
- Do not silently treat missing strategy targets as zero.
- No backward compatibility before the first CRAN release (README;
  `inst/design/rfc_cycle.md`, "Pre-CRAN Compatibility Policy"): do not add
  migrations, old-format readers, missing-marker fallbacks or compatibility
  arguments. A stored-format change bumps its version, and older stores refuse
  with a classed condition.
- Tests follow [tests/README.md](tests/README.md). Never weaken a failing
  test's setup, fixture or expectation to pass around a product defect.
  Report the defect; only an explicit maintainer disposition permits a
  temporary skip naming the defect and receiving cut.
- Do not commit generated local artifacts: `*.tar.gz`, `*.Rcheck/`,
  `coverage.html`, `tests/testthat/Rplots.pdf`.
- Use UTF-8 or ASCII encoding only. Do not introduce other encodings in R
  source, test, or design files.
- Spikes, prototypes, and comparative experiments follow
  `inst/design/spike_protocol.md`: probe the package by execution before
  writing design prose, build the smallest runnable core before any expected
  table, keep provenance in the product rather than the harness, and deliver
  a runner, a diff-based checker, and a gut demonstration. Size budgets in
  that document are stop signals, not targets.
- Governance loop: the maintainer writes every operative brief and names its
  mode. `Type 1` verifies accepted direction and independently asks whether
  the inputs are right; `Type 2` challenges design; a Type 1 design concern
  returns `NEEDS_TYPE_2`. Review is per workstream, not batch. Review ratios
  are recorded, not gated; a third correction round goes to the maintainer.
  Findings follow `inst/design/rfc_cycle.md`'s record rule. `tickets.yml` alone
  sequences a cut; batches produce no evidence essay. Preserve consequential
  rejection reasons, cite stable contract rule-group addresses, and do not
  treat acceptance alone as a change to shipped behavior.
- Contracts and specifications define semantics; canonical R is the normative executable oracle for optimized or compiled paths; runtime default is separate and divergence fails closed pending RFC.
  In the fold core, validate external entry and retain contracted refusals in production; check internal hand-offs only in debug.
  [Pulse plumbing](inst/design/rfc/rfc_lean_core_pulse_plumbing_v0_2_3_synthesis.md) binds module-property tests, the suite run with debug on, and `tools/debug-comparison.R` (debug off against on).
- Code on ingest, seal, fold, hydration, finalisation, or result-reader paths
  follows the optimization coding style in
  `inst/design/manual/optimization_coding_style.qmd` (reviewable draft):
  no R-level iteration over collections that grow with bars, fact rows,
  instruments x pulses, events, diagnostics, or candidates; prepare and index
  once, read primitives by index, manifest data frames only at boundaries,
  write by index into typed buffers, and replace pairwise validators with
  grouped sweeps. Its seven named shapes are review criteria for any change on
  those paths; a new loop over such a collection needs a stated reason.
- This file stays operational and under 150 lines: rules, current state,
  entry points for open work, verification, and ticket workflow. Release
  history and packet narratives belong in `inst/design/ledgr_roadmap.md` and
  `inst/design/README.md`; when a packet closes, replace its bullet here with
  a pointer rather than appending its story.

## Design Documents

Read before implementing any non-trivial change:

- Design index: `inst/design/README.md`
- Execution contracts (authoritative): `inst/design/contracts.md`
- Milestone roadmap: `inst/design/ledgr_roadmap.md`
- RFC cycle process reference: `inst/design/rfc_cycle.md`
- Spike protocol (binding for spikes and prototypes): `inst/design/spike_protocol.md`
- Optimization coding style: `inst/design/manual/optimization_coding_style.qmd`
- ADRs: `inst/design/adr/`

## Current State

Current planning context (2026-12-20):

- v0.2.2 is published. Its packet at
  `inst/design/ledgr_v0_2_2_spec_packet/` is release evidence, not current
  implementation authority.
- v0.3.0 on `release/v0.3.0` retains the v0.2.3 packet. See
  [remaining order](inst/design/ledgr_v0_2_3_spec_packet/macro_plan.md#remaining-order)
  and [current cut status](inst/design/ledgr_v0_2_3_spec_packet/tickets.yml).
  Measure, cut, get Codex cut review, then implement. Each cut must be release-ready and record identity impact.
- `inst/design/contracts.md` binds shipped behavior. Accepted sections bind
  their stated pending scope; incorporated evidence binds only the promoted
  rule. Acceptance does not claim implementation.
- The roadmap owns release scope and sequence; the macro plan owns uncut
  within-release order; `tickets.yml` alone sequences a cut. Parked ideas live
  in `horizon.md`, and displaced narrative in `roadmap_history.md` and
  `planning_context_history.md`.
- Reuse public capabilities and production semantics. Design only missing
  behavior; do not add research-specific manifests or parallel provenance.

## Active Design Entry Points

Start from the task, not from release history. Completed packets and archived
planning are evidence, not authorization for new work.

| Question | Start here |
| --- | --- |
| What is current behavior? | `inst/design/contracts.md`, by topic heading |
| What is being planned now? | `inst/design/ledgr_v0_2_3_spec_packet/README.md`, then its `macro_plan.md` and the RFC pipeline |
| What shipped in v0.2.2? | `inst/design/ledgr_v0_2_2_spec_packet/README.md`, then its frozen macro plan and tickets |
| Which accepted decisions are pending implementation? | `inst/design/decisions.md`, then the linked accepted source |
| Which RFC is active or due? | `inst/design/rfc/README.md` |
| What is decided for the causal-history system? | `inst/design/rfc/rfc_point_in_time_historical_projection_v0_2_x_synthesis_v12.md` ("As implemented"), then `inst/design/ledgr_v0_2_2_spec_packet/cut16_decision_reconciliation.md` |
| Where is a non-binding idea parked? | `inst/design/horizon.md` |
| What is the cross-version sequence? | `inst/design/ledgr_roadmap.md` |
| Where is displaced planning history? | `inst/design/roadmap_history.md` and `inst/design/planning_context_history.md` |
| What governs optimization work? | `inst/design/manual/optimization_coding_style.qmd` and `inst/design/manual/benchmark_methodology.qmd`; before/after timing gates use the shared harness `dev/bench/timing/` with one protocol folder per cut, never a copy |

## Local Verification

Current Windows R path used here; it does not change the `DESCRIPTION` floor.
Follow [Running the suite](tests/README.md#running-the-suite): set debug on
before loading ledgr; run topic files while editing and the whole suite before pushing.

```powershell
& "C:\Program Files\R\R-4.6.1\bin\x64\R.exe" CMD build .
& "C:\Program Files\R\R-4.6.1\bin\x64\R.exe" CMD check --no-manual --no-build-vignettes ledgr_<version>.tar.gz
& "C:\Program Files\R\R-4.6.1\bin\x64\Rscript.exe" tools/check-coverage.R
```

Local pkgdown builds use `dev/build-site.R`. It sets Quarto/Pandoc and the user
library fallback, cleans stale compiled `src/` artifacts, then runs pkgdown.

```powershell
& "C:\Program Files\R\R-4.6.1\bin\x64\Rscript.exe" dev/build-site.R --check  # verify toolchain only
& "C:\Program Files\R\R-4.6.1\bin\x64\Rscript.exe" dev/build-site.R          # full build into docs/
```

The live site redeploys from the `pkgdown` workflow on push to `main`.

## Ticket Workflow

1. Read the ticket, its dependencies, and the relevant contract section.
2. Add or strengthen a test for a contract rule that needs a witness or a
   found defect, not per ticket. Prefer extending a suitable topic case.
3. Implement the smallest change that satisfies the ticket.
4. Verify the change as above; keep package checks for API, runner, snapshot,
   CI or release-gate changes. Ticket evidence may reuse existing results.
5. Update `tickets.yml`; it is the only ticket authority. Any readable view
   is generated, not edited.
