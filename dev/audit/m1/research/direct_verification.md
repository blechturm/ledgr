# Cut 60 · direct panel agreement

Under the [accepted constructor rule](../../../../inst/design/rfc/rfc_diagnostic_panel_source_v0_3_0_synthesis.md#direct-panel-agreement),
only the native direct source and the already validated rows must agree.
Check the three fixed keys before snapshotting records. A malformed path
cannot fall back to another source. Keep the summary scalar as the recorded
identity. A coherent foreign diagnostic still constructs and is refused
when compared to the wrong sweep. This detects contradictory evidence
without authenticating coordinated edits or certifying diagnostic values.

## Reproduction

Windows 11 x64, R 4.6.1 UCRT, UTF-8, ledgr 0.3.0, DuckDB 2.0.1,
testthat 3.3.2. Run in separate R processes with LEDGR_INTERNAL_DEBUG
set before package loading. Use the same probe checkout for both libraries.
Place the chosen installation first in R_LIBS. The baseline was installed
from 6ddde56c, with package source unchanged through Cut 59 closure
d0534fba and registration d21b4a8a. Candidate e3a31fe5. Compared parsed
source functions and formals with each installed library.

Run from repository root with a fresh temporary comparison path for
`<file>`. Retain that path for the comparison, never in the repository.

```
Rscript --vanilla dev/audit/m1/research/direct.R --require-refusal
Rscript --vanilla dev/audit/m1/research/direct_controls.R record <file>
```

With the candidate first, repeat direct.R and replace record with compare
for direct_controls.R. Also run conditions.R in this directory, the
[original audit](https://github.com/blechturm/ledgr/blob/00c8afd0/dev/audit/m1/research.R)
with --require-refusal from the audit checkout and the business-objectives
and return-panels-and-retained-evidence topics against the installed package.

## Observations

* The new topic case failed three expectations on Cut 59. With the
  positive and negative matrices sharing labels and candidate IDs,
  uniform relabeling admitted the negative diagnostic against the live
  sweep. Both numeric screens changed from two eligible candidates to
  zero, as did MinTRL status. DSR status admitted the contradiction
  without changing eligibility.
* The development probe runs 18 mutations on two columns each for
  explicit-trial DSR, two-cluster DSR and MinTRL. The baseline produced
  90 unchanged and 12 changed snapshots and six unrelated errors.
  The refusal witness exited nonzero. On Cut 60 all 108 raise both
  ledgr_invalid_diagnostic_threshold and ledgr_invalid_args in each debug
  mode. Changing only subordinate cluster evidence preserves the snapshot,
  criterion and objective. Matching cluster evidence cannot rescue a missing
  or conflicting direct source.
* All 12 valid comparisons matched exactly in both modes. These cover
  the two numeric and two status criteria on retained, reopened and
  equivalent user panels. Compared the entire frozen snapshot including
  source hash, criterion and objective identities, scores, observed values
  and eligibility. Coherent foreign evidence still reaches the sweep
  comparison and raises ledgr_sweep_filter_diagnostic_source_mismatch.
  Original Cut 59 checks and selection and promotion refusals remain intact.
* Only three direct list levels are traversed. No candidate-dependent loop,
  new storage read, score recomputation, hash scheme or H110 investigation.
  Neither execution timings nor release performance claims follow.

## Qualification

At e3a31fe5 on 2026-12-27 the installed debug suite passed all 85
topic files. Both affected topics passed separately in production and
debug modes. The installed objective help includes the exact field path
and primary refusal. Only its Rd was taken from the temporary roxygen2
8.1.1 generation. No NAMESPACE or other help changes.
`Rscript --vanilla tools/debug-comparison.R --lib=<candidate library>`
matched all 63 outputs across 12 workloads.

R CMD build including vignettes succeeded. R CMD check --no-manual
--no-build-vignettes ledgr_0.3.0.tar.gz returned Status OK. The packaged
suite reported 15,356 passes, zero failures, warnings or skips.
Examples and vignette code passed. The manual and a second build of
vignette outputs were excluded by the standard flags. No Linux, Cut 58
integration or release certification claim.

## Independent Type 1 close review

Agent-drafted brief for ws121_review. Does Cut 60 enforce the accepted
direct-source agreement with appropriate inputs, coverage and scope?
Challenge evidence independently. Return NEEDS_TYPE_2 for a design issue.

**PASS, no findings**, d8cf5512..6dd28f18. A separate retained two-asset
sweep with opposing returns produced two clusters. On the baseline,
uniform relabeling reversed the eligible candidate on both numeric
filters and MinTRL status. All six trial and field combinations now
reject uniform relabeling and a conflicting direct panel with both
classes. Coherent evidence with another source still constructs and
fails only against the wrong sweep. All 108 malformed cases refused.
Live, reopened and user controls agreed. The reviewer verified the
85-topic and R CMD check logs. This covers Windows only.

On 2026-12-27 the maintainer accepted the WS121 brief, independent
review and LDG-3442 implementation at 9e32ba25, closing Cut 60 on
fix/m1-direct-source. M1 remains open pending Cut 58 integration.

Revision 61 at 5d0a114a arrived during qualification. It changes no
production input or ticket allocation. The constructor owns direct
agreement once, distinct from filtering against a sweep. See the
[M1 advisory comparison](https://github.com/blechturm/ledgr/blob/a6da27b7/dev/audit/m1/followup/revision61.md).
Cut 58 is still separate. No integration or release approval follows.
