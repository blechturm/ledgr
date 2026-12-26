# Cut 56 · Independent review of revision 1

Role: record, independent ticket-cut review for v0.3.0
Status: under review. Provisional pending maintainer acceptance of the framing and response together.
Authority: Codex drafted the brief under [Briefs](../rfc_cycle.md#briefs). Only [tickets.yml](tickets.yml) sequences work.

**CHANGES_REQUIRED.** One Type 1 finding and one Type 2 finding. Provisional
under [Briefs](../rfc_cycle.md#briefs) until the maintainer accepts the
Codex-drafted framing and response together. Only [tickets.yml](tickets.yml)
sequences work. No implementation authority.

Fresh Codex reviewer `cut56_review`, 2026-12-22. Reviewed `release/v0.3.0`
at `ed259ed09d3a11afc1d09ec6399ad7e741a5df32` with the working design and
`dev/spikes/sweep_cost`. Ticket SHA-256
`f060ce932f09f43d60170f505b97f6a5e9fb1b032cfdb1d28a6691a4777eac95`.
Line references use that draft.

## F1 · Type 1 · Exercise the unchanged controls before acceptance

[Planning rule 11](macro_plan.md#1-planning-rules) (lines 351–355)
requires the oracles and checkers to run on the unchanged base before
acceptance, including the later-day check where clocks matter. Revision 1
only requires this work before production edits
(`tickets.yml:11990–12002,27593–27623`). The public walk-forward control
has yet to run under its proposed conditions. The spike wraps session
identity to capture the grid (`dev/spikes/inspection_cost/fixtures.R:23–31`).
Its large workflow comparison drops the test window
(`dev/spikes/sweep_cost/runner.R:35–40`), so the projected facts alone
cannot detect a changed tied winner or fallback and its test economics.

Make the base portion of LDG-3414 a condition of cut acceptance. Exercise
the hook-free workloads and their checkers against installed `ed259ed0`,
including the winning pair, previous selection, test rows and seed and
work checks. Record the dependency-floor result or resolve any gap.
For full-size verification require all 46 comparisons to pass.
`dev/spikes/sweep_cost/counterfactual.R:26–34` writes equality flags but
only asserts table names and class at the bind. I checked the three local
1,000-row verify CSVs and all 138 flags were true. Preserve the separate
paired gate at close. An extra A/A timing gate is unnecessary.

## F2 · Type 2 · Decide where the columns are allocated and decorated

The scratch route still builds one tibble per candidate
(`dev/spikes/sweep_cost/counterfactual.R:8–12,21–22`). The
[optimization manual](../manual/optimization_coding_style.qmd#hot-and-cold-paths)
specifically identifies that shape in sweeps and training (lines 181–205,
858). Revision 1 prefers the same primitives and asks for exact private row
equality (`tickets.yml:11973–11982,27637–27652`). That can disqualify an
equivalent plain record before the final table is even compared.

Compare the measured route with building the typed columns in bulk from
plain named records and decorating once at publication. Check the actual
allocation and cost against explicit preallocated vectors, preserving
typed UTC values and list cells. Avoid adding a second R pass over
candidates to perform 46 writes per result without evidence. For an
internal representation change compare all ordered fields and cell
attributes to the original row, then the complete decorated table exactly.
Keep the warning update and both error routes (`R/sweep.R:1411–1451,
1495–1542`).

On Windows R 4.6.1 and collapse 2.1.9 I replayed the six captured inputs
per workflow from `observe.R:15–18` through the unchanged
`R/sweep.R:2021–2077` constructor. Repeating each set to 1,000 rows,
converting the rows with `as.list`, then using
`collapse::rowbind(..., return = "list")` and one
`tibble::new_tibble(..., nrow = 1000L)` matched the current bound table
with `identical(num.eq = FALSE)` in both cases. This checks feasibility on
successful rows only. It establishes neither speed nor floor support.

The worker returns the candidate result directly
(`R/sweep.R:1555–1584,1606–1616`). A parent-owned buffer cannot be shared
with those processes. Keep the existing transport boundary or explicitly
settle the scope and [H1](../contracts.md#contract-verification-release-gates)
consequence before changing the returned payload. Record the choice and
why any per-candidate decoration remains.

## Grouping and review

One WS109 and a fresh Type 1 review after LDG-3416 are appropriate once
these points are settled. Both callers use the same bind before any
training score or selection (`R/sweep.R:380–395`,
`R/walk-forward.R:628–685`). LDG-3415 owns mixed outcomes, retention
and dispatch. LDG-3416 owns restored results, promotion, identity and
installed costs. Keep the two warm ratios and four process peaks separate.
The [observations](../../../dev/spikes/sweep_cost/observations/clock.csv)
support the stated exploratory means. Neither the residual fold cost nor
the staged-copy question is resolved by those means.
