# Revision 62 rows for Cut 58 integration and WS11a

This file classifies the revision 62 reference rows assigned to the existing
reviews "Cut 58 integration" (24 rows) and "WS11a" (6 rows). It was prepared
for LDG-3439. It only classifies the rows. No source document was edited.
Inventory: `dev/governance_guard/v0_3_0_review.csv`. Scan commit `5d0a114a`
(5d0a114a64e2b318cda2d6d9f1f8445e0560d1f0). Commit that last touched every
citing line: `c5914141` (c5914141005a1be5e06c93de29b71a1585a06250, "Accept
native representation and inspection designs for v0.3.0"). Both syntheses
name their baseline in the header as "`90fd1b91` plus working files".
`90fd1b91` is the parent of `c5914141`. Every cited `contracts.md` range holds
the same text at `90fd1b91` and at `c5914141`, so the stated baseline gives
the author's meaning. The two `macro_plan.md` ranges differ between those
commits because the working files changed the macro plan. The text at
`c5914141` fits the prose there ("macro rule 14", "macro rules 13 and 14").
The rules are [macro plan revision 62](../../../../inst/design/ledgr_v0_2_3_spec_packet/macro_plan.md#revision-62)
and the [reference review amendment](../../../../inst/design/rfc/rfc_governance_lifecycle_v0_2_2_synthesis.md#reference-review).
The dispositions are proposals for the reviewer and the maintainer.

Row numbers count CSV data rows from 1, so a row number is its file line
minus 1. Rows 1-24 are Cut 58 integration and rows 25-30 are WS11a. Source
lines are the same at the scan and in this worktree, because neither synthesis
changed after `5d0a114a`. Every citing line still reads as it did at `c5914141`.
The literal target is relative to `inst/design/rfc/`. "Now" addresses are
`inst/design/contracts.md` in this worktree (`cut58/integration`) unless
marked.

How the dispositions were decided:

- **Retain.** Historical record: native Section 2 ("Today's behavior", read
  at HEAD at acceptance), native Section 4 (rejection rationale), WS11a
  Section 2 (workflow evidence), and native Section 8 amendment rows whose
  amendment has already landed. The stated baseline recovers the meaning,
  and the destination shown is evidence of where the rule went or that it
  is gone.
- **Repair.** A binding decision or living rule that must still hold after
  integration, where the line link now lands on unrelated text. The proposed
  repair changes only the link target to the stable address and leaves the
  sentence unchanged. A dated redirect line would also satisfy the amendment
  if the reviewer prefers that.
- **Refer.** None. Every cited rule either still exists at a stable address
  or was removed by an amendment the synthesis itself required.

## Counts

| Disposition | Cut 58 integration | WS11a | Total |
| --- | ---: | ---: | ---: |
| Retain | 16 | 1 | 17 |
| Repair | 8 | 5 | 13 |
| Refer | 0 | 0 | 0 |
| Total | 24 | 6 | 30 |

## Retain

| Row | Source:line | Literal target | Meaning at `c5914141` (= `90fd1b91`) | Stable address now | Destination or evidence | Note |
| ---: | --- | --- | --- | --- | --- | --- |
| 1 | native:41 | `../contracts.md#L1015-L1018` | "It applies the selected strategy and feature parameters, execution seed" | `contracts.md#contract-promotion-commit` | Same text: "It applies the selected strategy and feature parameters, execution seed" | Section 2 promise column, historical. Rule unchanged. |
| 2 | native:41 | `../contracts.md#L989-L993` | "`execution_seed` is the actual fold seed ... replayed exactly on the same snapshot and config" | `contracts.md#contract-promotion-candidate-evidence` | Same text: "so stochastic candidates can be replayed exactly on the same snapshot" | Section 2, historical. Rule unchanged. |
| 3 | native:44 | `../contracts.md#L859-L864` | "`feature_params_hash` identifies user-supplied feature parameter values" | `contracts.md#contract-execution-identity` | Now "`feature_params_hash` identifies effective feature parameter values" | Section 2, historical. The native cuts reworded "user-supplied" to "effective". Correction already made. |
| 4 | native:46 | `../contracts.md#L468-L474` | "the fold runs its test window with the parameters most recently selected from a training window" | `contracts.md#contract-execution-walk-forward-folds` | Now "runs its test window with the strategy and feature records last selected in training", added in `b41c7aee` (WS96-100) | Section 2 records the defect that the PARAM-1 repair fixed. Correction already made. The section also gained the Cut 58 comparison bullet (LDG-3430). |
| 5 | native:53 | `../contracts.md#L1146-L1149` | "Before rule-5 encoding, a process-local check compares DuckDB's actual binary encoding" | `contracts.md#contract-snapshot-identity-and-verification` | Now "Before encoding, a process-local check compares DuckDB's actual binary encoding" under rule 6 | Precedent cited in Section 2, historical. Rule 5 was superseded by rule 6 and the engine check was kept, as Section 8 required. |
| 11 | native:190 | `../contracts.md#L2192-L2195` | "The canonical JSON byte format is version 2 ... follows the current yyjsonr surface" | `contracts.md#contract-json-durable-bytes` | Rule removed. Now "No JSON field, codec, marker, dependency or extension is required". Retired in `e9b46a70` (Cut 57 WS112) | Section 4 rejection rationale, historical. |
| 13 | native:289 | `../contracts.md#L2771-L2773` | "Canonical JSON currently serializes both `NULL` and `NA` as JSON `null`" | None (removed) | Grep finds no such text in the worktree. Removed in `e9b46a70`. NULL and NA now stay distinct under parameter rule 1 at `contracts.md#contract-native-parameter-identity` | Section 8 said "Remove". Amendment landed. Correction already made. |
| 14 | native:290 | `../contracts.md#L971-L979` | "Columns are unclassed logical, integer, finite double or character vectors ... Duplicate rows ... refuse" | `contracts.md#contract-promotion-candidate-evidence` | The bullet is unchanged. Effective duplicates: "Refuse duplicates with `ledgr_duplicate_effective_candidate` naming both rows" (`#contract-native-sweep-inputs`). Column order: "Root keys sort by unsigned UTF-8 bytes" (`#contract-native-parameter-identity`) | Section 8 amendment, landed through the native sections. See open point 2. |
| 15 | native:291 | `../contracts.md#L989-L1043` | "`provenance_version = \"ledgr_provenance_v3\"`" ... "`ledgr_promotion_v4`" ... "Never backfill an audit after a failed write" | `contracts.md#contract-promotion-candidate-evidence`, `contracts.md#contract-promotion-commit` | Now "`ledgr_provenance_v5`", "both seed rules", "`ledgr_promotion_v6`", "Missing training and test scores stay missing doubles". The warning and no-backfill rules are unchanged | Section 8 amendment, landed. The versions are now past the targets Section 8 named, because Cuts 55 and 57 bumped them again. |
| 16 | native:293 | `../contracts.md#L2650-L2664` | "Candidate seed v2 uses only master seed ... Ordinary sweep and promotion seeds are unchanged" | `contracts.md#contract-strategy-reproducibility` | Now "Both scopes record `candidate_seed_contract = \"ledgr_candidate_seed_v1\"`". The walk-forward seed contract and the overloaded "unchanged" sentence are gone | Section 8 amendment, landed. |
| 17 | native:295 | `../contracts.md#L468-L485` | "with the parameters most recently selected from a training window" (whole no-selection bullet) | `contracts.md#contract-execution-walk-forward-folds` | Now "Both admitted fingerprints must match one current candidate". Added in `b41c7aee` | Section 8 wording amendment, landed. |
| 19 | native:299 | `../contracts.md#L1054-L1060` | "derive them, with the five valuation flags, from `completion_json`" | `contracts.md#contract-promotion-selection-status` | Now "They travel with the ordered completion block and its five valuation fields" | Section 8 amendment (cut 2), landed. |
| 20 | native:299 | `../contracts.md#L1981-L2000` | "Sweep-candidate and walk-forward score evidence carries nullable canonical `completion_json`" | `contracts.md#contract-persistence-completion-evidence` | Now "One nullable completion belongs to each sweep candidate". `completion_json` is gone from the contract | Section 8 amendment (cut 2), landed. |
| 21 | native:300 | `../contracts.md#L3360-L3367` | "The decoder preserves ... exact values and JSON bytes" | `contracts.md#contract-result-read-surfaces` | Now "typed missing values, exact values, timestamps, associations". Codec rule 3 is at `#contract-persistence-current-format` | Section 8 amendment (cut 2), landed. |
| 22 | native:301 | `../contracts.md#L4110-L4116` | "The format fingerprint enumerates every namespace binding matching `^ledgr_[a-z_]+_(schema\|rule)_version$`" | `contracts.md#contract-verification-store-and-codebase-gates` | Now "Explicitly enumerate the package's fixed schema, rule and record versions" | Section 8 amendment (cut 2), landed. |
| 23 | native:302 | `../contracts.md#L1137-L1153` | "Snapshot hash rule 5 is the sole executable content-identity rule" | `contracts.md#contract-snapshot-identity-and-verification` | Now "Snapshot hash rule 6 is the sole executable content identity rule". Engine check kept | Section 8 amendment (cut 3), landed. |
| 25 | inspection:49 | `../contracts.md#L1854-L1861` | "`run_features` records one row per resolved feature of a committed run" | `contracts.md#contract-persistence-current-format` | Same text. Cut 58 added the reader: "`ledgr_run_preparation(snapshot, run_id)` joins those rows", in `1cfc24c7` (LDG-3432) | WS11a Section 2 workflow evidence ("has a writer and no public reader"), historical. Correction already made in this worktree. |

## Repair

| Row | Source:line | Literal target | Meaning at `c5914141` | Stable address now | Destination | Note |
| ---: | --- | --- | --- | --- | --- | --- |
| 6 | native:72 | `../contracts.md#L971-L975` | "Columns are unclassed logical, integer, finite double or character vectors" | `contracts.md#contract-promotion-candidate-evidence` | `../contracts.md#contract-promotion-candidate-evidence` | Section 3.1 refusal boundary, binding. The rule must hold after integration and is unchanged. `#contract-native-sweep-inputs` repeats it: "Rectangular inputs retain the stricter candidate evidence rules". |
| 7 | native:114 (occurrence 2) | `../contracts.md#L1020-L1046` | "Never backfill an audit after a failed write" and "If the promotion-context write fails, ledgr warns" | `contracts.md#contract-promotion-commit` | `../contracts.md#contract-promotion-commit` | Section 3.3, binding: "keep governing a genuine write failure". Both rules unchanged. Occurrence 1 of this target is on line 47 and is not in the selection (open point 1). |
| 8 | native:148 | `../contracts.md#L2665-L2672` | "No equality is claimed between calendars of different length" | `contracts.md#contract-strategy-reproducibility` | `../contracts.md#contract-strategy-reproducibility` | Section 3.5 binding 4, a rule that must hold after integration. Text unchanged. |
| 9 | native:150 | `../contracts.md#L2640-L2672` | "In a seeded fold it follows pulse-seed rule v2" (formula, markers, calendar claim) | `contracts.md#contract-strategy-reproducibility` | `../contracts.md#contract-strategy-reproducibility` | Section 3.5 invariant ("Pulse rule 2 does not change"). The formula bullet is unchanged. The marker bullets inside the range changed as row 16 required. |
| 10 | native:162 | `../ledgr_v0_2_3_spec_packet/macro_plan.md#L358-L363` | "No JSON on per-pulse or per-fill paths" (rule 14 opening, after the tail of rule 13) | `macro_plan.md#1-planning-rules` (rule 14) | `../ledgr_v0_2_3_spec_packet/macro_plan.md#1-planning-rules` | Section 3.6, binding. The stated baseline `90fd1b91` gives the tail of rule 14 and the start of rule 15, so the meaning depends on the rule number in the prose. Rule 14 is unchanged. |
| 12 | native:280 | `../ledgr_v0_2_3_spec_packet/macro_plan.md#L355-L363` | "Proportional gates" and "No JSON on per-pulse or per-fill paths" (rules 13 and 14) | `macro_plan.md#1-planning-rules` (rules 13, 14) | `../ledgr_v0_2_3_spec_packet/macro_plan.md#1-planning-rules` | Section 7 cut 2 proof obligation. Cut 55 discharged it, but the rules are still live. The baseline does not recover them, as in row 10. See open point 3. |
| 18 | native:296 | `../contracts.md#L2784-L2785` | "every declared feature alias and registered engine ID is also directly readable" | `contracts.md#contract-context-pulse-data` | `../contracts.md#contract-context-pulse-data` | Section 8 marks it "Unchanged rule", an invariant after integration. Text unchanged. |
| 24 | native:313 | `../contracts.md#L4121-L4124` | "Every public `ledgr_` condition class must have both an alias and prose description" | `contracts.md#contract-verification-store-and-codebase-gates` | `../contracts.md#contract-verification-store-and-codebase-gates` | Section 9 question 6 names the gate, a living rule. Cut 58 extended the bullet (`6b5e563c`, LDG-3428, indexes `ledgr_invalid_summary_what`). |
| 26 | inspection:93 | `../contracts.md#L3328-L3340` | "Ledger, equity, returns, metrics, bar-native fills and trades use local evidence alone" | `contracts.md#contract-result-read-surfaces` | `../contracts.md#contract-result-read-surfaces` | Section 3.1 "What stays", binding for Cut 58. Text unchanged. |
| 27 | inspection:101 | `../contracts.md#L3403-L3416` | "`print(bt)`, `summary(bt)` and printed completion disclose the count once" (`ledgr_run_completion(bt)$insufficient_cash_count`) | `contracts.md#contract-result-completion-and-valuation` | `../contracts.md#contract-result-completion-and-valuation` | Section 3.2, binding. Cut 58 changed the rule in `6b5e563c` (LDG-3428): the subject is now `summary(bt, what = "completion")$insufficient_cash_count`, with the first-refusal fields and the `ledgr_run_explain()` pointer from the point hint. |
| 28 | inspection:112 | `../contracts.md#L1850-L1852` | "Durable config omits both `db_path` and `data.snapshot_db_path`" | `contracts.md#contract-persistence-current-format` | `../contracts.md#contract-persistence-current-format` | Section 3.3 ruling 2, binding. The last clause changed in `e9b46a70` (Cut 57) from "hashing the decoded JSON" to "hashing a rendered record". The cited locator rule is unchanged. |
| 29 | inspection:144 | `../contracts.md#L3403-L3411` | "repeated attempts and recorded executions on a stop session or at a carried window's execution boundary" | `contracts.md#contract-result-completion-and-valuation` | `../contracts.md#contract-result-completion-and-valuation` | Section 3.4, the witness cases for the Cut 58 explanation check. The cases are unchanged. LDG-3428 renamed the subject (row 27). |
| 30 | inspection:154 | `../contracts.md#L3427-L3436` | "The read-only `recording_pulse_ts_utc` column is derived from the typed fill time" | `contracts.md#contract-result-completion-and-valuation` | `../contracts.md#contract-result-completion-and-valuation` | Section 3.4, retained rule for Cut 58. Text unchanged. See open point 5. |

## Refer

None.

## Open points

1. Line 47 of the native synthesis has two more links of the same kind:
   `#L1020-L1046` (occurrence 1) and `#L468-L484`. They are not among the
   74 selected rows. Revision 62 leaves them outside this review.
2. Row 14: Section 8 asked the rectangular-grid text to say "Column order
   is not identity. Duplicates are defined on effective values." The
   bullet at `#contract-promotion-candidate-evidence` was not reworded. Both
   statements follow from the native sections cited in the row. The
   reviewer should confirm that this counts as landed. If not, refer the
   rewording to WS12.
3. Rows 9, 12 and 18 are judgement calls between retain (meaning
   recoverable from the stated baseline or the prose) and repair (the rule
   must hold after integration). Row 12 is a discharged cut 2 proof
   obligation. It is listed under repair only because `90fd1b91` does not
   recover the macro range.
4. The "plus working files" in both headers means the stated baseline does
   not cover the macro plan. Only `c5914141` gives the intended macro
   ranges (rows 10 and 12).
5. Row 30, observed while classifying: the `recording_pulse_ts_utc`
   bullet contains a sentence fragment ("recorded fill association and
   sealed session facts; it is not persisted ...") that also appears at
   `c5914141` and `90fd1b91`. This is a contract wording defect outside
   revision 62. The likely owner is WS12 or the maintainer.

## Disposition at Cut 58 integration (2026-12-28)

The Codex WS119 integration review verified all 30 rows and their routing
([ws119_close_review.md](../../../../inst/design/ledgr_v0_2_3_spec_packet/ws119_close_review.md#revision-62)).
The maintainer accepted Cut 58 including that review on 2026-12-28 and asked
for the disposition of the 24 Cut 58 integration rows to be confirmed at
integration.

- **Retain, 16 rows** (1-5, 11, 13-17, 19-23): accurate or historical
  references; the destination or evidence is in the Retain table. No edit.
- **Repair, 8 rows** (6, 7, 8, 9, 10, 12, 18, 24): applied in the
  [native synthesis](../../../../inst/design/rfc/rfc_native_representation_v0_2_3_synthesis.md)
  as proposed: each literal line-range target on the recorded line now
  names the stable address in the Repair table; the sentences are unchanged.
  Row 7 is the line-114 use (occurrence 2 in the file); the line-47
  occurrence stays outside this review (open point 1).
- **Refer, 0 rows.**
- The six WS11a rows (25-30) keep the classification above: one retain and
  five repair proposals in the inspection synthesis, not applied in this
  integration. Open point 5 (row 30's contract wording fragment) routes to
  WS12.
