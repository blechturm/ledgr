**Revise before synthesis**

Type 2, Codex, 2026-12-13. Reviewed `fa407b6a`; executed installed `131f0c71`.
Provisional pending maintainer review of brief and response. Product citations
resolve at that pin. Worktree/private stores stayed read-only; D3 stays closed.
[Runnable evidence, commands and limits](seed_v3_response_probe/README.md).

1. **D1 loses held nonmembers from the axis.** The provider appends **held**
   nonmembers, not merely retained decision IDs
   (`R/availability-provider-prepared.R:560`). Omitting their clean holds
   removes those IDs: 80 monthly and 1,704 every-pulse cells disappear;
   the opening/exit/reentry fixture loses two. Derive held nonmembers from
   anchors before ordering the axis, or retain their hold rows. Otherwise
   valid evidence refuses or decisions disappear, violating
   `contract-persistence-fold-evidence` and `contract-result-read-surfaces`.

2. **Pulse and phase do not uniquely identify the latest anchor.** Multiple
   P1 settlements can record the same instrument at one pulse
   (`R/fold-loop.R:298`, `R/fold-facts.R:284`, `:314`). The existing owner
   preserves the last change (`R/fold-facts.R:221`, `:234`). Calling that
   owner with nets 2 then 3 returns 3; a pulse/phase as-of join returns
   2 or 3 depending on physical ordering (`edges.csv`).
   Store the final net per boundary or an explicit within-boundary order.
   Until then, holds depending on tied anchors must remain rows.

3. **D8's exact anchor check remains the time blocker.** The runnable fast
   validator takes 2.19 s / 1,275 MiB every-pulse, 0.39 s / 418 MiB monthly,
   and 0.11 s / 195 MiB broad, including preparation. Peaks include scratch
   encoding. Canonical anchor replay costs 1.80 s; other work costs 0.32 s.
   Checking the planned fill net instead is wrong: a fractional anchor differs
   (`R/fold-loop.R:665`, `:1065`; `R/accounting-replay.R:558`). Thus this
   implementation misses the time requirement. Bind a cheaper independent
   anchor-integrity check; a producer certificate is unproved here. No
   integrated run establishes the required peak.

4. **D4/D5 still leave result readers unguarded after commit.** After changing
   one committed hold price, diagnostics refuses
   `ledgr_diagnostic_corrupt`; equity, returns, fills, trades, ledger,
   availability and comparison return. Reopening does not fix this
   (`R/backtest-results.R:1222`, `R/run-store.R:709`,
   `R/diagnostic-decoder.R:285`). Keep pre-commit validation **and** require
   whole-trace validation, or its valid persisted-state proof, at every result
   entry point; producer summaries cannot supply that protection.

The scratch writer/reader reconstructs 168,116 / 3,544,789 / 49,900 omitted
holds exactly on monthly/every-pulse/broad inputs. Producer-net capture also
matches fractional/opening/reentry fixtures bitwise. Public results match
exactly. Eight planted defects refuse; five also represented in today's form
refuse there. Rerun/diff agrees; gutting the close check lets corruption escape.
This establishes sampled parity, not every path.

Public read seconds, first / later, on an already verified snapshot:

| Run | Full table | History explain | Point explain |
| --- | ---: | ---: | ---: |
| Every pulse | 5.17 / 3.16 | 9.35 / 6.79 | 5.02 / 3.89 |
| Month starts | 0.50 / 0.25 | 1.51 / 0.95 | 1.42 / 0.84 |
| Broad | 0.16 / 0.09 | 0.21 / 0.06 | 0.20 / 0.06 |

Section 6 answers and remaining decisions:

- **Q1:** Findings 1-2. Full corporate-action/disposition and signed-zero
  coverage remain unproved; unsupported paths need retained holds.
- **Q2:** Keep trusted run-wide logical coverage, unique pulse headers, base,
  cell/hold counts. Validate decision **intervals plus retained singleton
  sequences** as `[1, logical_count]`. Bases alone are not contiguous across
  sizing/execution/reconciliation rows
  (`R/fold-loop.R:904`). Missing/duplicate headers then refuse.
- **Q3:** Count finite closes for exactly the resolved axis minus stored
  decisions, not arbitrary bars per pulse. Replacing an axis bar with an
  outside-axis bar preserves the latter count. The demonstrated conditioned
  count avoids hold generation but still scans sealed bars/facts.
- **Q4:** Finding 3. The monthly floor is not solely membership.
  Partial sets and interval membership remain outside this fast prototype.
- **Q5:** Table above. Exactness holds; speed parity does not. Full output
  still occupies 593 MiB in R.
- **Q6:** No fill threshold is established: the seed states no byte bound,
  and fills omit anchor/fact/axis/backend costs. Specify the bound and test
  high turnover before dropping slicing.
- **Q7:** On separate synthetic 75,000-event stores, data occupy 0.512 MiB;
  the primary key adds 0.75 MiB, execution uniqueness 0.75 MiB, instrument
  index 1.50 MiB. Keep integrity keys; selective-read benefit of the optional
  index remains unmeasured (`R/db-schema-current.R:332`, `:402`). Private
  layout attribution remains unknown.

Confirmed: fill/hold/anchor counts, reconstruction and measurements above.
The seed's 0.55 s remains a proxy; publication savings, store bytes and run
peaks remain guesses. Today's quoted clocks/peaks were not remeasured.
Next: maintainer disposition before another correction round, then integrated
proof of time, peak and all-reader protection. Preserve the format bump and
older-store refusal (`contract-persistence-current-format`).

Installation note (Claude, 2026-12-13): the text above is the response as
written. Its probe inventory and scripts stay in the scratch reviews folder
and are not committed, because they hold local paths and database files; the
link near the top does not resolve in the repository.
