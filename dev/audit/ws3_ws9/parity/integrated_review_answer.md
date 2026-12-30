# Preparations 22 and 23, review 1

The compared current builds showed no further unowned change. Attribution remains open for 139 pin differences in comparison 3. I applied all six corrections. Findings 3 and 5 needed two factual qualifications.

1. **Worker observation.** [Comparison 4](direct_comparisons.md#4-full-two-worker-traces) and the [maintainer table](maintainer_table.md) now name the three private functions instrumented on both workers, the builds and the variables read. The second table identifies each source.
   Against the pin, 1,132 values agree, 176 pairs are missing, 205 differences have owners, 46,146 fields are unavailable and zero are untested.

2. **Tracing control.** The original run retained only closes, selected diagnostics and status. A fresh traced run reproduced all 21 extracts byte for byte and retained all four canonical public tables.
   On 5bec69a3e the same five workloads ran with and without tracing on seven paths. [730 shared keys](E:/ledgr-tmp/pin-port-all/prep23/review-1/public/counts.csv) gave 2,582 literal agreements, 102 paired absences and zero differences under the existing ID, timing and payload-size exclusions.
   This control covers retained public fields only. The parent traced `mirai::mirai` at submission. Scheduling, evaluation order and transient private state remain untested. The [public comparator guards](E:/ledgr-tmp/pin-port-all/prep23/review-1/public/guards/results.csv) caught substitution, removal and duplication.

3. **Walk-forward prices.** The original comparator used field membership and equality to 40343f75. It had no magnitude test. Only two of four pin ledger prices equal the rounded integrated price.
   [Input-bar derivation](E:/ledgr-tmp/pin-port-all/prep23/review-1/prices/prices.csv) reproduced 40/40 on each arm under its rule, including four ledger, 32 diagnostic, two decision and two fill prices. The pin rounded before the spread and again at booking.
   [Comparison 3](direct_comparisons.md#3-recorded-two-fold-selection) has 1,554 agreements, 762 paired absences, 530 unavailable and zero untested. The 233 differences split into 54 provisionally classified seed fields, 40 demonstrated prices, zero downstream replayed and [139 downstream without replay](E:/ledgr-tmp/pin-port-all/prep23/review-2/walk/downstream.csv), including 36 metrics.
   The existing replay lacks this opening, cost chain and fold carry. Exact downstream replay remains unpriced. I added no downstream arithmetic.

4. **Seeds.** Six execution seeds repeat across 54 scores. The Cut 54 assignment is provisional, based on the field and ticket. The strategy holds positions and sets A and B from fixed quantities without random draws (`7f65733f:dev/lean_core/parity/loop_workloads_slice5.R:291-296`), so the changes cannot affect its economics. I did not regenerate the seed rule.

5. **Port columns.** [All 398](E:/ledgr-tmp/pin-port-all/prep23/review-1/original_398.csv) were reached. They comprise 187 supplementary numeric columns, 22 diagnostic payloads, 24 labels, 141 compound records, 20 shifted positional diagnostics and four K53 reason columns. The compound and positional checks span several classes.
   Exact Cut 44 replay covers the four K53 columns. Of 2,373 previously attributed columns, 129 had only partial price evidence. This leaves 2,248 owned and 523 open on the integrated build.
   [Pin comparisons](E:/ledgr-tmp/pin-port-all/prep23/review-2/integrated/port_review.csv) give matched records / identified paired absences / owned differences / unavailable / incomplete attribution of 10,794 / 0 / 2,212 / 2,464 / 523 on 40343f75 and 11,000 / 82 / 2,248 / 2,480 / 523 on 5bec69a3e. Review 2 moved 82 all-missing columns out of the former 11,082 matches. The opening joins establish 142 value-bearing matches. The overall value-bearing count is unknown.

6. **Build changes.** The [opening summary](integrated_comparison.md) identifies four Cut 61 openings, eight withheld volatilities and eight withheld Sharpe ratios under Cut 64, and schema 137 format changes. No other compared values changed.
   [Captures](E:/ledgr-tmp/pin-port-all/prep23/review-2/integrated/build_check.csv) gave 530,473 agreements and 127,078 paired absences. Overlapping exports gave 76,540 agreements, 15,242 paired absences, eight repeated rates and 134 one-sided fields. The port matched 15,965 column records and 151 run outcomes.

[Review wall times](E:/ledgr-tmp/pin-port-all/prep23/review-1/times.csv) in seconds were 16.565 traced, 16.209 plain, 0.289 public check, 0.432 price check, 0.221 walk-forward comparison and 0.176 public recheck with guards. An initial price input lookup stopped before comparison at 0.209 seconds. I corrected the directory and reran it.
