# WS124 · candidate admission and stable regions

Role: record
Status: draft
Authority: Verification evidence pending qualification and maintainer acceptance.

[Cut 62](../../../../inst/design/ledgr_v0_2_3_spec_packet/tickets.yml)
implements [Q1](../../../../inst/design/rfc/rfc_performance_admissibility_v0_3_0_synthesis.md#2-positive-admission-at-both-boundaries-q1).
Registered base 4d2089b1. Admission ddc4aafa, population checks d658409d,
carry witness e20f75cf, [review corrections](../../../../inst/design/ledgr_v0_2_3_spec_packet/ws124_close_review.md)
ef565b02 and cadc53e8. Windows 11 x64, R 4.6.1 UCRT, ledgr 0.3.0, DBI
1.3.0, DuckDB 2.0.1, testthat 3.3.2, schema 136. Baseline installed from
e4bcaa6f with identical R, src and package metadata to the registration.
[Installed closure comparison](../common.R) passed on the corrected build.

## Reproduce

Run from the candidate checkout with each isolated library first in R_LIBS.
Set LEDGR_INTERNAL_DEBUG before loading ledgr. Use a new writable directory
outside the checkout in place of DIR. No real study or snapshot is needed.

```
# Baseline, debug 0
Rscript --vanilla dev/audit/m1/research/retry136.R create DIR
Rscript --vanilla dev/audit/m1/research/admission.R baseline DIR/public.rds
Rscript --vanilla dev/audit/m1/research/direct_controls.R record DIR/direct.rds
# Corrected installation, repeat with debug 0 and 1
Rscript --vanilla dev/audit/m1/research/retry136.R retry DIR
Rscript --vanilla dev/audit/m1/research/admission.R candidate DIR/public.rds
Rscript --vanilla dev/audit/m1/research/direct_controls.R compare DIR/direct.rds
```

- [Public comparison](admission.R) on the reopened mixed sweep. Baseline
  accepted both the thin stopped choice and direct promotion without
  complete_performance. It also accepted a relabelled stop in review,
  filtering and a singleton panel. The corrected build refused all five
  with source-specific classes. No run created. Exact key, scores, seeds,
  candidate IDs, ranking, objective identity, panel hash and eligibility
  matched with fixed synthetic snapshot ID. An earlier unpinned fixture
  generated differing snapshot IDs. The comparison keeps that field.
- [Schema 136 retry](retry136.R) traces the actual fold envelope. The run
  wrapper also runs on a cache hit and cannot count economic execution.
  Each original promotion executed once. The new build on each closed copy
  executed zero times. Seed 8L and unseeded summary bindings began
  fe66030c and 1a40db1b respectively. Compared entire original context,
  timestamp, key, runs, events, members, parameter owners and nodes before
  and after. Changed note conflicted. Late timestamp refused. No schema,
  compact encoding, execution or identity change observed. No investigation
  of existence lookup in ledgr_run_promotion_context.
- [Twelve controls](direct_controls.R) retained Cut 59–60 eligibility,
  identities, snapshots and scores for live, reopened and matrix evidence.
  In debug mode the public comparison took 2.33 s elapsed and both copied
  retries 3.13 s, including R startup. These are check times only.
- Installed debug topic checks on d658409d passed for candidate evidence
  (428), fills and sweep restoration (77), promotion commit and audit (172),
  business objectives (120), selection status (189), native selection
  (816) and return panels (50). Before repair both failed and stopped
  middle levels joined distant points. The irregular numeric test failed
  twice on that implementation. After correction the final two affected
  topics, return panels and selection status, passed 52 and 192 checks.
  The boundary fill case in walk-forward fold lifecycle passed 42 checks
  on both clocks in each mode. Run via testthat::test_dir with the
  installed package, selecting those topics. No full-suite claim.

## Cost and scope

[Seven shapes](../../../../inst/design/manual/optimization_coding_style.qmd#the-seven-shapes-and-their-replacements)

1. **One-row frame per element, bound at the end.** No new row construction
   loop. The selected test already has a single row.
2. **Full-table subset inside a loop over ids.** No new such loop. Match
   retained owners once. Reuse admitted IDs inside the objective projection.
3. **Per-element parsing or formatting where a vectorised call exists.**
   Check typed columns together. Parse a continuation only for a late fill.
4. **Per-row JSON on repetitive strings.** No representation change.
5. **Work computed and discarded, or recomputed on every call.** The
   terminal mask comes from the existing grouped proof. Recheck at each
   public boundary and reuse inside one operation. Member checks stay
   in the existing traversal. No extra query or pulse work.
6. **Quadratic validators.** Verify unique original coordinates and compare
   retained count with the product of index spans. A gap cannot be
   compressed. No new pair scan or changed tolerance rule.
7. **Scalar writes into an environment-held vector.** None.

No change to the metric policy, wide or trade export rules, independent
session retry or execution core. No broad lattice or filter optimization.
Full suite, debug comparison, package and release checks are pending the
maintainer's shared resource window.
