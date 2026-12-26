# Cut 55 decisions for discussion

These are recommendations. The [macro plan](../../../inst/design/ledgr_v0_2_3_spec_packet/macro_plan.md#L3616-L3623)
and [Cut 54 handoff](../../../inst/design/ledgr_v0_2_3_spec_packet/tickets.yml#L11786-L11791)
separate the native conversion from broader WS11a delivery.
[Measurements](observations/notes.md) inform the handoff. No ticket order changes here.

## One decision before layout freeze

**Recommend a reconciliation table through the existing results API.**
This requires an explicit maintainer amendment to the
[accepted trace](../../../inst/design/rfc/rfc_inspection_reporting_api_v0_2_3_synthesis.md#L107-L108)
and the [seven choices](../../../inst/design/rfc/rfc_inspection_reporting_api_v0_2_3_native_fields.md#L243-L264).
The [memory clause](../../../inst/design/rfc/rfc_inspection_reporting_api_v0_2_3_synthesis.md#L282)
is triggered. Until decided, the accepted seven columns stand.

Proposed R use, not available today

```r
cash <- ledgr_results(bt, "reconciliation")
cash[c("ts_utc", "cash_before", "recorded_final_cash")]
```

Keep the six doubles and character basis at the existing physical residual
sequence (R/fold-engine.R:59-90, R/db-schema-current.R:365-379). The query
can select just those rows. Return one per recorded reconciliation in
sequence order, with run_id, diagnostic_seq and UTC ts_utc first, then the
seven fields in register order. Preserve diagnostic quantities exactly,
including zero. Never synthesize rows for pulses without reconciliation.

Keep the reconciliation row, outcome, keys and time in diagnostics.
Keep feature_identity and residual detail, including the distinction between
NULL and an explicit empty record. Do not copy the seven values into detail.
A user needing the old single flat view joins on run_id and diagnostic_seq,
never on time. Teach the join and mirror the choice in as_tibble under
R/backtest-results.R:1202-1227,1340-1368. Carry the rule to retained
candidate traces using their existing ownership keys and retention bounds.
Do not add an attribute that breaks on filtering, or another summary export.
Test the new route against the trace, including classed refusals for missing
or corrupted required evidence. The prototype inner join alone cannot do that.

The trade is one extra selector and join for cross-stage analysis. A reader
doing cash analysis alone avoids constructing a million-row trace. The wide
alternative is simplest for detached rows but adds 56 bytes per logical row.
A list of named records is pleasant on small sparse examples. Its storage
and per-record iteration scale poorly with pulses. Avoid a data-dependent
public shape. A selective R table does not require a separate DuckDB table.

## Choices the card can carry

- **Grid.** Use `ledgr_walk_forward_grid(snapshot, session_id)`. One tibble
  in recorded admission order. Columns in order are `session_id`,
  `candidate_label`, `params_hash`, `feature_params_hash`, `params` and
  `feature_params`. The last two are native list-columns, including empty
  records. A bounded display should show the session once, admitted count,
  label, brief settings and abbreviated fingerprints, with full fields
  accessible by ordinary selection. Keep the two records self-contained.
  Match on session and both full fingerprints. Order, abbreviations, labels
  and a test key cannot establish training membership. No payload in open,
  list, comparison or printing those objects. This is the explicit
  [grid amendment](../../../inst/design/rfc/rfc_native_representation_v0_2_3_synthesis.md#L369-L412).
- **Explanation.** Land execution_ts_utc, feature_identity, the source
  field and the `ledgr_run_explanation` tibble subclass together at the
  native boundary. Retain decision-time lookup. Place attempt time before
  execution_outcome. Use the filtered rows already present
  (R/diagnostic-decoder.R:707-723, R/availability-results.R:786-810).
  Guard the common index for all four execution fields. No attempt gives
  typed missing time. Multiple attempts refuse and a legitimate case goes
  to the maintainer. The [example](evidence/attempt.csv) is a Jan 4 decision
  filled on Jan 5. Exercise repeat attempts, stops and carry before shipping.
  Use recorded, configured or absent as applicable on the explanation only.
- **Storage.** Keep one evaluation per session, fold, role and candidate
  and the full typed completion block in public scores. Start with the
  natural key. Price the compact reference on a multi-session file before
  taking on another key, mandatory link validation and atomic replacement.
  An integer reference is purely physical. No new identity or seed input.
  Keep uniquely keyed typed store constants, explicitly enumerated in
  production with the same refusal and differing-constant diagnostics
  (R/store-gate.R:3-34,152-195). The probe observed current constants by
  discovery solely as fixture data.

## WS11a follow-through

Keep the [accepted comparison](../../../inst/design/rfc/rfc_inspection_reporting_api_v0_2_3_synthesis.md#L151-L168)
eager on both live and reopened objects when WS11a delivers it. No extra
query for it. Cut 54 already checks links (R/walk-forward-inspection.R:565-626).
Use a `ledgr_candidate_comparison` tibble subclass. The proposed column
order is the [projection](core.R) order. Put session, fold sequence and ID,
train and test bounds, opening policy, selection source and metric first,
then label, both fingerprints, selected, source fold, selection score and
state, test run ID. Follow with train and test groups, each prefixing
candidate_key, status, the five valuation flags, score and score_state.
Show criterion, bounds, opening, tie and return rules in the display.

For previous selection leave selection_score missing and label it previous,
even if the current train score exists. Show the original fold number.
Use not_selected on alternatives. Separate observed (including zero),
undefined, no_test, missing_score, failed, incomplete, withheld, unknown
and missing_criterion using recorded evidence. Keep status distinct.
The [exercised rows](evidence/candidates.csv) cover only intact DONE windows.
Do not infer candidate absence from a missing metric row. Keep the existing
failed-test and training-only distinctions and the selected-run check.

Other [open items](../../../inst/design/rfc/rfc_inspection_reporting_api_v0_2_3_synthesis.md#L303-L312)
need no new storage now.

- Use `first_insufficient_cash_instrument_id` and
  `first_insufficient_cash_decision_ts_utc`, and `ledgr_sizing_summary`.
  Use `ledgr_invalid_summary_what` inheriting `ledgr_invalid_args` and
  `ledgr_run_preparation_unavailable` for proven unavailability only.
- Keep `ledgr_walk_forward_list(snapshot)` newest first as a
  `ledgr_walk_forward_sessions` tibble. Use session_id, snapshot_hash,
  status, opening_state_policy, selection_metric, created_at_utc, n_folds,
  invalid_evidence. No scores or grid. Keep strict open separate.
- Defer exact overview layout to the 80/120-column live and reopened
  gallery, and inventory callers before removing the three dedicated
  exports. Use the four focused summary producers without entering the
  overview. Exercise the full preparation status matrix before inferring
  empty vs unavailable vs damaged. A new marker needs a decision.
- For interactivity, open a session once and reuse its components. Keep
  both by-ID readers until WS11b. WS3/WS9 should examine repeated seed and
  linked-run checks and the point terminal build (R/availability-results.R:1-31).
  Retain refusal parity. No global cache or verification bypass.

The remaining native seams still need their own field and corruption
checks, including config, saved sweeps, promotion and fault details.
This exercise does not settle those layouts, certify performance or prove
identity, economic, read-only or rollback parity for future code.
