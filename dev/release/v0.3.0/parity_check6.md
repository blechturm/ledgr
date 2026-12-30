# Parity: sixth independent check and its confirmation (2026-12-30)

Role: record. Release lead. Two fresh Codex sessions, verbatim, local home prefix redacted.
Subject: the completed parity series of WS3/WS9 (four direct comparisons and the integrated comparison),
first at audit `0358fd449` (check: DOES NOT HOLD, on wording and classification; every count reproduced),
then at `16b918a68` after four corrections (confirmation: CONFIRMED WITH NOTES).

## Sixth check (at 0358fd449)

DOES NOT HOLD

The counts reproduce as reported classifications. The four openings and 16 withheld rates have supported owners. The broader conclusion is overstated. There are 139 walk-forward differences with unproved attribution, and the port gives agreement credit to columns containing only paired absences.

1. **Counts.** I recomputed these from row-level evidence. The port totals reproduce as column classifications.

   - **Integrated captures, reproduced.** 87 sets, 530,473 agreements, 127,078 both missing, 16 differences. `prep22/build6-final/cells.csv.gz:2`; `integrated_comparison.md:23`.
   - **Four openings, reproduced.** 1,241 agreements, 386 both missing, 440 unavailable on the pin, zero differences among comparable values. `prep22/opened/reader_values.csv:2`; `integrated_comparison.md:26`.
   - **Direct events, reproduced.** 18,288 agreements, 27 both missing, 339 differences, 299 unavailable. The 339 are 113 each for ledger fill quantities, fill-reader quantities and position deltas. The rows match preparation 18. `prep22/direct/event_rows.csv:2`; `integrated_comparison.md:27,48`.
   - **Comparison 1, reproduced.** 2,358 agreements and 566 both missing. The distinct stored cells plus unions also give 1,910 differences and 15,179 unavailable. `prep20/review-1/stored/physical_values.csv:2`; `direct_comparisons.md:24–26`.
   - **Comparison 2, reproduced.** 206 agreements and 46 both missing on both compared builds. `prep20/review-1/recovery/keyed_values.csv:2`; `prep22/recovery-pin/keyed_values.csv:2`; `direct_comparisons.md:57`.
   - **Comparison 3, reproduced.** 1,554 agreements, 762 both missing, 233 differences and 530 unavailable. The differences are 54 seed fields, 40 prices and 139 downstream fields. `prep23/review-1/walk/keyed_values.csv:2`; `direct_comparisons.md:77–89`.
   - **Comparison 4, reproduced.** 1,132 agreements, 176 both missing, 205 differences and 46,146 unavailable. `prep23/4/comparison/keyed_values.csv:2`; `direct_comparisons.md:109–116`.
   - **Port records, reproduced as labeled.** 11,082 agreements, 2,248 owned differences, 2,480 unavailable and 523 with incomplete attribution. Both builds leave the same 523 keys open. `prep23/review-1/port_review.csv:2`; `integrated_comparison.md:36–45`.

2. **Missing and unavailable.** The keyed cell tallies I checked keep both states out of agreement. The port is an exception for paired absences. I found 82 credited columns across the four openings whose checked cells were all missing on both sides. One is `ledger_events.source` for `reconciliation_stop`. The retained column summaries do not establish the exact number of value-bearing agreements. I found no unavailable record credited as agreement. `compare.R:40–50`; `port_review.csv:16373`; `reader_values.csv:655–656`.

3. **Withheld rates.** Yes. I joined the 16 changed cells to their sweep status. They are eight volatilities and eight Sharpe ratios on explicitly incomplete `fe_declared` candidates. Annualized return was already missing on both builds. LDG-3448 explicitly covers all three rates in incomplete sweeps and training. `cells.csv.gz:86431–86456`; integration-branch `tickets.yml:30235–30245`, acceptance at `5bec69a3e:30218`.

4. **Four openings.** Cut 61 is supported. `1305acead` removes the exact classed refusal recorded for all four runs. It replaces the calendar lookup and retains source proof, exact prefix and stop checks. Both the help and contract changed. I rejoined the four gate records to the integrated exports and checked the shared canonical values in 10 equity, six ledger, 49 diagnostic and four completion rows. The remaining comparisons are keyed projections. They normalize timestamps, decode JSON and map fills to ledger events, returns to equity and availability marks to decisions. `7f65733f:R/run-store.R:1182–1187`; `1305acead:R/run-store.R:1208`; `man/ledgr_run_open.Rd:22`; `inst/design/contracts.md:2392`; `refusals.csv:2–9`; `reader_values.csv:11–52`.

5. **Walk-forward prices and downstream values.** I independently reproduced five prices from the pin fixture bars on both rules. These were the two buys, the two carried opening prices and one diagnostic close. The pin rounded at import and again at booking. The integrated build retained full precision. All 233 differences have the same endpoints on `40343f75` and `5bec69a3e`. The prose separates the 139 unreplayed values, but the CSV and comparator still assign them to Cut 44. `direct_comparisons.md:75,91–97`; `pin_direct_3_prices.R:50–69`; `pin_direct_3_compare.py:39–47`; `prep23/review-1/walk/downstream.csv:2`.

6. **Worker tracing.** The three unexported functions and the state read inside both workers are stated plainly. I reran the public comparator. It found 2,582 literal agreements on 730 canonical keys, 102 paired absences and zero differences. The adapter also traces the parent’s `mirai` submission. Tracing can change scheduling, force evaluation, or affect transient state without altering a retained public field. `direct_comparisons.md:104–105,129–131`; `pin_direct_4_workers.R:61–78`; `pin_direct_4_observer.R:14–66`; `pin_direct_4_public.py:81–98`.

7. **Defect checks.** I ran planted checks for all four direct comparators, the worker public comparator and the direct-event comparator. Each flagged a changed value. My scratch copy changed `fe_bar_native/implicit_w2` candidate `c84b88c5` from `DONE` to `FAILED`. The public comparator stopped at that key and field. I read the integrated build guard results and independently flagged the archived equity substitution with the port comparator. I did not find runnable source for the original build-to-build comparator in the named material. `direct_comparisons.md:35,63,96,131,135`; `pin_port_attention.py:400–417`; `prep22/guards/synthetic.csv:2–4`; `parity-check-6/public_own_defect/stop.csv:2`.

8. **Union hashes.** I reran public precompute on all three builds. For `witness_prefix_reads_sweep` and `witness_sweep`, the pin reproduced the stored members and `6bd97ac2…` hash. Both current builds produced different members and `7f2833af…`. This supports the stated identity change under LDG-3404, with LDG-3397 also cited for indicator parameters. The harness used the original bars, SMA declarations and grid with `hold` substituted. Neither original sweep ran. The 45 other pin unions were empty, and their current counterparts remain unavailable. The empty-set control is separate. `direct_comparisons.md:31–34`; `pin_direct_1_unions.R:33–95`; `union_values.csv:2–48`.

9. **Unsupported owners and overstatements.** The 139 are genuine pin differences with unproved causes. For example, fold 1 cash at `2021-01-09T00:00:00Z` is `4676.8761217517313` on the pin and `4676.8761217433093` on both current builds. The Cut 54 seed label is also assigned from the field and ticket after checking the frozen endpoints. The seed rule was never regenerated. The fixed-quantity strategy supports the narrower conclusion that the seed change did not affect this fixture’s economics. “No possible behavioural difference” is too broad. I found no further unowned change between the two current builds in the checked evidence. `downstream.csv:2`; `pin_direct_3_compare.py:39–47`; `integrated_comparison.md:2`; `integrated_review_answer.md:3,14–17`; `maintainer_table.md:616,640`.

10. **Open work.** The closing list is incomplete. Untested work includes downstream replay, seed-rule verification, 523 whole-column attributions, the K3/K4 two-reader check, label regeneration, 26 K83 prices and four targets, remaining internal assertions and unported recipes. The two original union sweeps, private trace invariance and later release-candidate applicability remain untested. Unavailable evidence includes the 45 current unions, 595 original deltas, 46,146 pin worker fields, missing stored and walk-forward endpoints, and the writer identity of two retained stores. `maintainer_table.md:610–612,626–652`; `direct_comparisons.md:6,28–33,68,95,101,128–130`.

**Required corrections**

1. Report the 139 observed differences as attribution open. Mark the seed owner as provisional until verified. Limit the no-additional-change conclusion to the compared current-build evidence.
2. Remove all-missing columns from value-agreement credit. Publish matched column records, paired absences and value-bearing comparisons separately.
3. Retain the executable build-to-build comparator and opening joins with keyed inputs and guards. State exactly what the tracing control establishes.
4. Consolidate the open work and unavailable evidence in the closing table. Keep the two precompute witnesses and 45 unavailable current unions explicit.

I redirected check outputs to scratch. I made no checkout edits.
## Confirmation of the four corrections (at 16b918a68)

CONFIRMED WITH NOTES

1. **Four corrections**
   - **Applied.** The 139 pin differences have no owner, the seed attribution is provisional, and the conclusion is limited to the evidence compared between the two current builds. `direct_comparisons.md:71,85–88`, `integrated_comparison.md:2–5`, `maintainer_table.md:616,638–640`.
   - **Applied for the pin port comparison.** The revised table separates matched records, paired absences and columns confirmed to contain compared values. The separate current-build export has a labeling issue described in item 4. `integrated_comparison.md:18–24,36–43`, `maintainer_table.md:628`.
   - **Applied.** I reran the retained comparator. All 657,567 capture fields and 2,067 opening fields reproduced, and both sets of guards detected substitution, removal and duplication. The tracing control establishes equality only for retained public fields. `integrated_comparison.md:59`, `direct_comparisons.md:137`.
   - **Applied.** The closing table consolidates the open work and unavailable evidence, naming both precompute witnesses and the 45 unavailable current unions. `maintainer_table.md:652–661`.

2. **Counts reproduced.** Comparison 3 has 233 differences: 40 attributed prices, 139 with blank owners and 54 provisional seed fields. The integrated-to-pin port has 11,082 − 82 = **11,000 matched column records**. The 82 comprise 76 ledger and six diagnostic columns. The opening joins confirm 142 value-bearing columns. The port-wide value-bearing total remains unknown.

3. **Top ten reproduced.** The Markdown table and CSV match the ranking of all 139 fields by absolute change divided by absolute pin value. Fold 1 training annualized return for `large` is largest at **5.7566653e-8** relative and **4.89375873e-10** absolute. No other field is larger. `direct_comparisons.md:91–104`, `comparison3_downstream_largest.csv:2–11`.

4. **No sentence rules out a behavioural difference for the 139.** The prose gives no value-agreement credit to the 82 paired absences. The separate current-build export linked from `integrated_comparison.md:5` still labels summary matches “independently established agreement,” including `avail_acquisition/run`’s `ledger_events.amount_policy_id`, whose five checked cells are missing on both builds. The document calls these record matches. `prep22/port-joined/build.csv:23`.

5. **Every point 10 item is present.** The closing table covers downstream replay, seed verification, 523 whole-column attributions, K3/K4, label regeneration, 26 K83 prices and four targets, internal assertions, unported recipes, both original union sweeps, private trace invariance and later release-candidate applicability. It also lists the 45 current unions, 595 original deltas, 46,146 pin worker fields, missing stored and walk-forward endpoints, and both unknown store writers. `maintainer_table.md:656–661`.