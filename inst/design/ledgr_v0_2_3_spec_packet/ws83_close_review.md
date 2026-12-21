# Workstream 83 close review, round 1

Role: record, independent workstream review for v0.3.0.
Status: accepted, 2026-12-21.
Authority: The maintainer accepted the Codex-drafted brief and response
together under [the brief rule](../rfc_cycle.md#briefs). See [Cut 51](tickets.yml).
Mode: Type 1
Reviewer: Claude CLI 2.1.346, Claude Opus 5.5, fresh read-only session.
Date: 2026-12-21.
Verdict: PASS_AFTER_PATCHES

## Brief supplied to the reviewer

Mode: Type 1 independent workstream 83 close review. Brief drafted by Codex for the maintainer, who requested the usual Claude CLI review rounds.

Does Cut 51 workstream 83 implement accepted revision 3 faithfully? Independently ask whether the inputs are right and how you know. Check the discovery projections against independent rows and the reader proof boundaries against adverse inputs. Look for wrong answers, false refusals, hidden source use, cache and linked-run holes. Give NEEDS_TYPE_2 for a design concern. Respect the accepted common layer in 82 and the recovery and handoff scope of 84.

Repository C:/Users/maxth/Documents/GitHub/ledgr, release/v0.3.0. Read AGENTS.md, inst/design/rfc_cycle.md, the relevant contracts, snapshot portability synthesis revision 2, macro plan and Cut 51 reviews. Inspect inst/design/ledgr_v0_2_3_spec_packet/tickets.yml (ff1ebdcb, Cut 51 at 10728, workstream 83 at 12110-12182 and LDG-3369 and LDG-3370 at 22956-23080), actual code, tests, dev/bench/v0_2_3_cut51_portability/readers.R and recorded verification. Walk the seven named shapes verbatim per inst/design/manual/optimization_coding_style.qmd and check end-to-end timing. Distinguish reported measurements from your own evidence. R CMD check is running separately.

Read-only file and search tools inside this repository and C:/Users/maxth/AppData/Local/Temp/ledgr-ws83-review-fcf2cab1 only. That directory holds candidate.diff (SHA-256 dc2f0a81, WS83 alone against accepted uncommitted WS82, excluding planning), the before tree, aggregate peaks and synthetic verification logs. No shell, private data, edits, implementation, delegation, commit or push. Return one overall verdict and concise Markdown with verification limits, independent evidence and file:line support. For findings state severity, consequence and actionable correction. Do not write a file.

## Independent review

**Verdict: PASS_AFTER_PATCHES.** I found one blocking defect, F1. It is a small implementation regression, so `NEEDS_TYPE_2` does not apply. The discovery projections, comparison refusals, proof placement and linked-run checks otherwise implement revision 3.

#### F1, P2: `summary()` on an external run reads currency from the wrong store

**What happens**
- `ledgr_backtest_read_connection()` now returns an unbound connection. It carries the source record but no source catalogue (`R/backtest-handle.R:222-247`).
- `ledgr_source_database()` silently falls back to the run catalogue when that attribute is missing (`R/snapshot-source.R:44-46`).
- `summary()` binds and proves its own `con`, then calls `ledgr_run_sizing_summary(object)` without passing it (`R/backtest-results.R:848`, `:867`).
- The sizing reader borrows the unbound operation connection and queries `{source}snapshot_instruments` (`R/sizing-evidence.R:162`, `:188-192`).

**Consequence**
- The printed `Currency:` comes from a same-ID local snapshot, or reads `not recorded` if there is none. The proof covered a different file.
- This breaks G3's ban on a same-ID local stand-in (synthesis lines 35-37) and the result-read contract (`contracts.md:3181-3186`).
- Workstream 82 read the external source here, because its operation held `bound$con` (`before/R/backtest-handle.R:214-225`). This candidate introduced the regression.
- Only private split handles are affected. Embedded runs resolve to the same catalogue, and `print()` passes the bound connection (`R/backtest-results.R:667`).

**Why the tests missed it**
- The bar and session fixtures default to USD (`R/snapshot_adapters.R:195`, `:249`).
- `readers.R` captures the summary output and discards it.
- The split tests check `summary()` only when it refuses.

**Correction**
1. In `ledgr_run_sizing_summary()`, acquire the source with `ledgr_backtest_ensure_snapshot()` before the currency query, or pass the bound `con` from `summary()`.
2. Make the fallback fail closed. `ledgr_source_database()` should refuse when the connection's record is external and no source catalogue is bound. This guards every future `{source}` read against the same mistake.
3. Extend the existing session-alignment split test. Give the source and the same-ID local snapshot different currencies and assert the source's currency in `summary()`. Confirm it fails on the current candidate.
4. Rerun `result-reads-and-explanations`, `strategy-outputs` (it calls the sizing reader directly and was not in the sixteen topics), `persistence-run-lifecycle` and `readers.R after`.

I traced every other handle reader that uses `{source}`: diagnostics, explanation, detailed completion, declared availability, valuation, corporate actions, warmup, off-session count and session alignment. Each uses the connection returned by the proof step.

### Are the inputs right?

**Discovery projections: yes**
- **Extent check.** The query at `R/diagnostic-decoder.R:792-821` uses the same slots as the full validator (`:351-368`). It counts one per physical row, two per pair, and `holds` per header. Valid evidence requires stored decisions plus holds to equal `cells` (`:473-475`), so the total must equal `logical_count`.
- **Unfinished runs.** Registration writes zero coverage and an empty summary in its own transaction (`R/diagnostic-codec.R:14-27`, `R/run-registration.R:125-157`). `CREATED` and crash-orphaned `RUNNING` rows are therefore not falsely refused.
- **Stopped IDs.** Grouping by first sequence matches the decoder's order followed by `unique()`. Pairs and holds have fixed non-stopped, `current_close` values (`:17-38`, `:665-671`).
- **Frozen rows.** The SQL excludes NULL, NaN and zero quantities, which matches the old R filter.
- **Hand calculation.** In the freeze fixture, cash is 999, CLOCK is 1 and frozen AAA is 11. That gives 11/1011, as asserted (`test-persistence-fold-evidence.R:567-571`). Without the equity row, the session still counts and the weight is zero.

**Local agreement: yes**
- The header join is limited to embedded rows (`R/run-store.R:93-97`), so a same-ID local snapshot cannot turn an external `NA` into `FALSE`.
- Row and config are compared on ID and root without rehashing (`R/snapshot-source.R:98-103`).
- Comparison names all mismatches after the missing-ID and non-DONE checks (`R/run-store.R:742-770`).

**Proof, cache and links: sound apart from F1**
- Proof compares the expected root on both hits and misses, and a failed proof releases the attachment (`R/backtest-handle.R:227-237`).
- The diagnostic cache now keys on process, both store files, ID and root (`R/diagnostic-decoder.R:92-125`). Ignoring unrelated caller attachments is correct because they cannot supply rows.
- Each linked walk-forward run must be embedded, match its header and match the session root (`R/walk-forward-inspection.R:514-518`, `:559`).
- `complete_performance` is `NOT NULL` (`R/db-schema-current.R:321`), so the direct metrics read cannot disagree with `summary()` over a missing value.

### Seven shapes

| Shape | Result |
| --- | --- |
| One-row frame per element, bound at the end | None added. The old per-group decode and `rbind` are gone. |
| Full-table subset inside a loop over ids | The completion loop's subset is removed. Older ones remain in the comparison readers (`R/run-store.R:375-376`, `:425-426`, `:449-450`) and are unchanged here. |
| Per-element parsing or formatting where a vectorised call exists | None added over rows that grow with data. |
| Per-row JSON on repetitive strings | Distinct configs are parsed once for agreement and feature identity. The schedule check still parses per run, as disclosed. |
| Work computed and discarded, or recomputed on every call | Improved. Discovery no longer attaches or decodes. |
| Quadratic validators | None. The interval check uses a partitioned window. |
| Scalar writes into an environment-held vector | None. |

### Timing and recorded evidence

These are the author's measurements. I checked that the logs match the ticket.

- **Reader probe.** List, info and compare went from 0.12/0.16/0.14 s to 0.10/0.09/0.09 s, with no attachment, proof or decode. Each of the six dependent reads uses one attachment and one proof, with one cold hash in total.
- **H1 reads.** All three are slightly slower than workstream 82: 0.628 against 0.588 s, 1.124 against 1.073 s, and 1.005 against 0.973 s. Private peaks are also higher. The samples are single and unpaired, so the ticket is right not to claim or dismiss a regression. Routing to WS9 is appropriate.
- **Tests.** The 2,328 and 771 assertions, 57 identical outputs and 328 census replacements match the logs. The sixteen-topic run predates the final interval change. Only four topics and the debug comparison are recorded on the later build.

### Notes, not blocking

- **N1.** Discovery now scans and sorts stored diagnostic slots for every listed run, where a list without frozen runs previously read only summaries and stopped rows. Add one `ledgr_run_list()` timing on the H1 copy to the WS9 record.
- **N2.** Damaged coverage on one run now refuses the whole list, even when no run froze. The accepted text retains the coverage check and the error names the run, so this is authorised. Workstream 84 should state it when it consolidates the contracts.

### Limits

- This was a read-only source review. I ran no R code, tests or probes, so F1 comes from tracing the code and has not been reproduced.
- I could not compute the diff's SHA-256. I compared its hunks with the main changed source files by eye.
- R CMD check and the full debug suite on the corrected tree are still outstanding. The recovery and moved-file handoff belong to workstream 84.

## Disposition

F1 reproduced on the first review build. The new split test failed
four assertions, including EUR instead of USD and missing refusals.
The sizing reader now obtains the proved connection before its currency
query. Summary also passes its bound connection. An external record
without a bound catalogue refuses source SQL instead of falling back to
the run file. The print and summary callers still share one binding per
operation. See test-result-reads-and-explanations.R:387ff and readers.R.

N1 measured on the same verified H1 copy. A one-run inventory took
0.30 s on each build during concurrent checks. This single observation
does not measure scaling. Route it to WS9 with the explanation work.
N2 is explicit in contract-persistence-run-discovery. Keep the distinction
between a listable identity flag and a damaged codec record when
workstream 84 consolidates the rules.
