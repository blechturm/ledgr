# Cut 64 coordination · WS126 response to WS132

Role: record
Status: draft
Authority: Planning input for the release lead. No registration, schema
selection or implementation. [Q3 and Q5](../../../inst/design/rfc/rfc_performance_admissibility_v0_3_0_synthesis.md#4-standard-performance-and-inspection-q3)
and the accepted membership decisions govern separate obligations.

## Shared surfaces

The [WS132 proposal](https://github.com/blechturm/ledgr/blob/88899df1/dev/audit/ws3_ws9/cut64_ws132.md)
fits one transition. Reconfirm after WS123, Cuts 69 and 70 and the
integrated reader work. Two clarifications for the lead:

- WS126 needs **no fold-loop hunk**. WS132 owns the pulse header,
  member_digest DDL in R/db-schema-current.R, codec 4 and capture,
  comparison, decoder and recovery changes including its derived-state
  hunk after WS123 and Cut 70. WS126 owns the post-calculation projections
  in backtest-results.R and sweep.R and the existing evidence validation
  and inspection boundaries. Keep Cut 58's scoring-error precedence.
- WS132 supplies reviewed DDL and expected catalogue deltas. WS126 applies
  the combined store marker, typed bindings and the two current golden CSVs
  plus provenance once, after both deltas are known. Check independent
  expected catalogue rows against both constructors. No intermediate
  build with only one change may publish the final format. Preserve the
  joint qualification, all eight Cut 43 gates including integrated cost
  and memory, the independent positive and negative controls and separate
  Type 1 reviews. No extrapolation from exploratory timings.

## Marker and identity checks

Installed 65ac3a8d, Windows R 4.6.1, debug off, verified as in the
[handoff](handoff-63.md). ledgr_store_expected_markers() returned 46
typed rows. Experiment format 136 and codec 3 are existing integer
keys. Both already enter the [fixed binding set](https://github.com/blechturm/ledgr/blob/65ac3a8d/R/store-gate.R#L3-L74).
No added marker key apparent. Validate the actual generated rows and
exact differing names at implementation. Require old embedded, split,
attached and copied stores to refuse before interpreting changed values.

Review component constants against the actual delta. Saved sweep 10
and promotion v6 gate their records. Metric context 1 enters the
[context](https://github.com/blechturm/ledgr/blob/65ac3a8d/R/metric-context.R#L415-L429).
Walk-forward candidate v5 and session v4 enter
[identity payloads](https://github.com/blechturm/ledgr/blob/65ac3a8d/R/walk-forward-identity.R).
Changing them mechanically risks different keys and draws. Compare
fresh builds independently across identical seeded and unseeded inputs
including roots, configuration, selected and alternative rows, keys,
draws, session and test IDs, metric context, panel hashes, target
economics, audit and repeat behavior. Escalate unexplained movement.
No assumption of identity neutrality and no compatibility reader.

## An audit binding alone misses the changed rates

On the historical [repeat probe](../../spikes/performance_admissibility/repeat.R)
at 65ac3a8d insert the following immediately after constructing other,
before the same-ID retry. Use a disposable store only. Catch the two
expected thin-view refusals as in the handoff.

```r
paired <- ledgr_promote(ex, other, "withheld")
close(paired)
m <- DBI::dbGetQuery(ledgr:::get_connection(s),
    "SELECT * FROM run_promotion_members WHERE member=2 ORDER BY run_id")
print(names(m)[!vapply(m, function(x) identical(x[1], x[2], num.eq=FALSE), TRUE)])
stopifnot(m$summary_binding[1] == m$summary_binding[2])
```

Only run_id, volatility and sharpe_ratio differed. The stopped alternative
had 0.01294855 and 19.43737 versus two missing values. Both public
by-ID audit summaries exposed status and rates, without completion_status
or complete_performance. Same-ID retry with changed rates still refused.
This is expected under the current [compact encoding](https://github.com/blechturm/ledgr/blob/65ac3a8d/R/promotion-context.R#L226-L249).
The binding covers the summary including the supplied metric names.
The numeric values live in separate member columns.

Validate supplied rates against full evidence before compacting, including
unselected alternatives. At strict read check the actual columns against
what the retained summary can establish. Keep legitimate optional omission
distinct from a supplied missing value. Do not recover absent detail from
the target. Preserve whole-record retry conflict using a still-admissible
difference. Exercise a stale member with valid membership evidence and a
bad membership digest with valid rates independently on the combined build.
