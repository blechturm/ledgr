# Proposed research evidence integrity cut

Draft for independent cut review and maintainer acceptance. No ticket numbers,
implementation authority or change to the review sequence in tickets.yml.
Pinned local release d22beb29, same product as e2caaa78. Windows 11 x64,
R 4.6.1 and DuckDB 2.0.1, installed archive, debug off. No overlap with
Cut 58 production targets observed. Review again against the eventual parent.

## Why now

The [M1 requirements](../../../../inst/design/ledgr_v0_2_3_spec_packet/macro_plan.md#research-validation)
call for consistent ordered identities and one diagnostic source. Run
`Rscript --vanilla dev/audit/m1/research/probe.R` from the root with the
installed library first. See the [original red witness](https://github.com/blechturm/ledgr/blob/00c8afd0/dev/audit/m1/research.R)
with --require-refusal. It failed as intended on d22beb29. These failures
require changed classed inputs. No native mixing, valid score change or
unassisted promotion was observed.

* Both user and retained panels admitted reversed, repeated, NA and empty IDs
  through explicit selection. Removing the field already fails. All five
  readers can disclose inconsistent order. Numeric results use matrix names.
* The nine-bar, two-quantity control admits heavy at DSR 0.5
  and minimum length at most 10. Splicing row two from a negative-return
  panel changes both decisions to false. Both status paths accept the same
  splice, changing MinTRL status eligibility only. Missing later hashes also
  pass. Empty summary raises subscriptOutOfBoundsError. Uniform numeric and
  opaque sources produce thresholds but the sweep comparison refuses them.
* Independent review found a second detectable contradiction. Set **both**
  row hashes of the negative diagnostic to the positive panel's hash.
  Its panel metadata still names the negative panel. Both candidates fail
  both numeric filters against the original sweep. Confirmed in probe.R.
  This is observable inconsistency, not authentication of arbitrary edits.

## One workstream, two ordered proposals

**First · panel entry.** Under [return panels](../../../../inst/design/contracts.md#contract-result-return-panels)
and [diagnostic inputs](../../../../inst/design/contracts.md#contract-verification-diagnostic-inputs),
extend R/sweep-retention.R:908-935 after matrix validation and before
subsetting (553-570). Require candidate_ids to agree exactly in character
values, length and order with matrix columns, ignoring incidental vector
names as in the hash. Use ledgr_invalid_return_panel and ledgr_invalid_args.
Keep current column-specific refusals. The matrix already requires unique
nonmissing nonempty column IDs (629-665). Construction at 842-875 takes
column IDs and installs ordered row labels. The hash at 900-906 covers value,
unnamed ordered columns and labels, dimensions and column-major doubles.
Keep labels, time normalization, completed/excluded populations and hash
calculation unchanged. Do not repair by sorting, relabeling or silently
rebuilding a bad input. A diagnostic-specific fix would leave other consumers
exposed and duplicate the check.

Acceptance in test-return-panels-and-retained-evidence.R near the existing
tamper case. A swapped field fails even with explicit selection. Intact
wide/long and retained panels keep hashes. A real reversed selection and
singleton keep the correct candidate statistics and rebuilt identities.
Use the development probe for all five readers and malformed variants.

**Second · diagnostic entry.** Under [business objectives](../../../../inst/design/contracts.md#contract-result-business-objectives),
check provenance before building records in R/business-objective.R:671-720.
Require at least one row and a character vector with exactly one nonmissing,
nonblank source across rows. Refuse missing columns and malformed shapes
with ledgr_invalid_diagnostic_threshold and ledgr_invalid_args. Reject
rather than coerce. Keep existing unique-candidate and scalar handling.
Only DSR probability/status and MinTRL length/status enter this constructor.
Take the same scalar for coherent evidence, keep snapshot and objective
construction unchanged. Never take the first source without checking all.
Keep the independent sweep check R/sweep-filter.R:211-231 and its
ledgr_sweep_filter_diagnostic_source_mismatch. Filtering cannot recover
discarded row sources. Never recompute scores.

**Separate RFC decision, outside this proposed cut.** Investigate exact agreement
with the existing scalar metadata$panel$panel_hash on these two native classes
(R/validation-dsr.R:242-247 and R/validation-min-track-record.R:75-80).
Both copies are emitted by the same producer. Neither copy overrides the
other. No new fields, hash syntax policy or metadata fallback. Uniformly
forging all copies is beyond this consistency check. Making metadata mandatory adds an evidence requirement. Route that
increment through Type 2 and a full RFC. This cut enforces only the two
explicit M1 checks and must not silently add an authority.

Acceptance in test-business-objectives.R alongside existing threshold and
foreign-panel tests. For both families change only row two's hash to a different valid
panel hash, keeping its ID and value unchanged. Require refusal at threshold
construction. Also exercise an economic row splice, missing later identity
and empty input. Check status and numeric thresholds. Keep uniform metadata
disagreement visible separately as an unresolved design question. Coherent evidence keeps the same eligibility,
scores, Inf and missing-value handling. A coherent foreign diagnostic still
constructs and then fails against the wrong sweep. Use public objective and
filter calls. Preserve refusals of filters as selection/promotion inputs.

## Review and verification

* One independent cut review for coverage then grouping. One Type 1 close
  review of both tickets before freeze because both protect the identity
  chain from columns to eligibility. Independently challenge control inputs
  and refusal placement. Return NEEDS_TYPE_2 for a design choice.
* No valid change to candidate, panel, objective, sweep, promotion, execution
  or run identity. No stored record, reopen behavior, schema, API or
  condition-class additions. Only inconsistent inputs fail earlier. Compare
  valid source, criterion and objective hashes printed by probe.R on both
  installations. Verify saved-sweep reopen and filters against retained
  results. Previously reduced snapshots cannot recover discarded information.
* One vector comparison per boundary. No new per-candidate R loop, repeated
  matrix hash, cache, migration, H110 benchmark or dependency on reopening.
  At close record both M1 verdicts and the disposition of each affected measurement. Repeat affected measurements where applicable. Run topic tests red then
  green, installed debug off and on, full debug suite before production push,
  and applicable package checks. Recheck overlap with WS119 qualification.
  The two source files and two topic files are the intended production scope.
