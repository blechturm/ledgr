# WS136 amended test expectations

## Correction after the first qualification of the merge

The combined qualification of `1f6825de9` failed on Windows and Linux with the
same nine failures from five test lines. The displays had moved or reworded
these lines as approved. No value was wrong and no contracted disclosure was
missing. An independent reviewer passed the first three rows' changes and
proposed the last. The maintainer approved the changes on 2026-12-31.

| File | Test | What changed and what is no longer checked |
| --- | --- | --- |
| test-persistence-run-discovery.R | an incomplete drawdown retains prefix metrics and prints completion before identity | Expects the Valued line with its correct end in place of the word "achieved". |
| test-strategy-outputs.R | sizing coverage pools unequal decisions and promotion discloses native final exposure, in the summary | Expects "Final Invested Exposure" at 40.00%. |
| test-strategy-outputs.R | the same test, moved evidence | Expects pooled coverage at 92.86%, final exposure at 40.00% and the decision-exposure diagnostics in the focused sizing print. They are no longer expected in the overview or the summary. |
| test-plan-and-result-disclosure.R | outer schedules disclose decision and skip counts while inner due queries leave callbacks on every pulse | Checks the absence of schedule lines in the run information, where scheduled runs print them. In the overview the check could no longer fail. |

## Changes since the approval

| File | Test | What changed and what is no longer checked |
| --- | --- | --- |
| test-completion-and-valuation-disclosure.R | both first screens lead with the run status and show each contracted disclosure once | The exact financial blocks separate limitations and align missing labels. The test no longer expects asset-specific missing-event or undeclared-basis text. |
| test-completion-and-valuation-disclosure.R | the overview keeps the valued period, stop and cash evidence in their own entries | The financial blocks separate limitations and align withheld labels. The focused blocks move the valuation endpoint to Valued Through and split the reason and code. Value assertions check that achieved_end_utc and last_fully_valued_ts_utc both equal the expected last valuation. |
| test-completion-and-valuation-disclosure.R | a summary lead keeps the stop, compact window, return basis and withheld metrics together | The financial blocks separate limitations and align missing labels. The focused print checks value-column wrapping, the unbroken reason code and execution. The old last-valued row is checked for equality and correctness on the value. |
| test-completion-and-valuation-disclosure.R | without completion evidence both prints show the recorded status and an unavailable cash count | The exact financial blocks separate the data limitations and align missing labels. The old economic-event line is dropped. |
| test-completion-and-valuation-disclosure.R | cash refusals count primary execution reasons on live and reopened runs | The blocks check singular and plural plus the new focused completion rows, and the mixed run checks execution against the actual fill. The old plural-for-one, redundant last-valued and code-only rows are dropped. |
| test-completion-and-valuation-disclosure.R | financial missing labels share the percentage endpoint at supported widths (new) | Checks all three labels and the qualification against the percentage endpoint at 48, 80 and 120 columns, with a large amount and integer count. No prior check is removed. |
| test-corporate-actions-and-valuation.R | absent unheld and represented facts have distinct economic event headlines | Checks the neutral absence line in both financial displays, its corporate-action form in focused actions and the reminder, the narrower corporate-action wording for unheld facts, and the declared-basis case without a reminder. The former missing-event and generic none headlines are dropped. |
| test-corporate-actions-and-valuation.R | undeclared adjustments warn about double counting only for credited corporate cash (new) | Checks unknown adjustments and one interpretation reminder in each view, with the double-counting notice only for positive credited cash. No prior check is removed. |
| test-persistence-completion-evidence.R | a stop on the first pulse persists typed empty equity without an invented valuation | The financial and completion blocks reflect the new layouts. Both missing endpoint fields are checked on the value in place of the old redundant print row. |
| test-plan-and-result-disclosure.R | results disclose assumed session knowledge and mark defaults by value | Checks that Data limitations precedes the assumed-family notice. The notice is no longer expected at the left margin. |
| test-plan-and-result-disclosure.R | results name a membership universe and show no assumption label when every applied fact is evidenced | Checks the exact overview with a declared basis and neutral limitation at all widths. The old missing-distributions language and label spacing are dropped. |
| test-result-reads-and-explanations.R | the print headline states an intraday period in full UTC instants and the closed-trade count | The unchanged metrics and timestamps are compared alongside the new limitations block. The distribution-specific warnings are dropped. |
| test-units-price-basis-and-universe.R | fixed baskets ignore membership and an undeclared basis stays distinct from a declared basis | Checks that the assumed default is not reported as unknown in the summary. No prior check is removed. |
| test-units-price-basis-and-universe.R | a bar-native experiment runs with an undeclared basis and shows it as undeclared | Checks the unknown-adjustments wording in the overview. The former undeclared-basis warning text is dropped. |
| test-valuation-and-terminal-outcomes.R | unlabeled inactivity and an unavailable terminal mark stop before any terminal transaction | Checks both financial displays at a held terminal stop with and without an unheld dividend, including the recorded stop, fidelity and focused-actions reminder. Without corporate-action facts the financial displays say that no other economic events were supplied and focused actions says that no corporate-action facts were supplied. With the unheld dividend all three say that no held instrument was affected. No prior check is removed. |

## Approved table at c038ad440

Compared with 76a44fc49. The maintainer disposes of the changed expectations before merge.

| File | Test | What changed | Non-text assertions changed |
| --- | --- | --- | --- |
| test-completion-and-valuation-disclosure.R | run info, reopened summaries and comparisons disclose timing conventions, and differing conventions are not comparable | Checks fill timing in run info, where the version now prints N/A instead of being absent on bar-native runs. It no longer expects timing rows in the financial summary. | none |
| test-completion-and-valuation-disclosure.R | both first screens lead with the run status and show each contracted disclosure once | Pins the new sections and first recorded equity in exact blocks. It replaces the original first-screen layout and its detailed evidence blocks. | Adds the exact returned capital list for the opening-position witness. |
| test-completion-and-valuation-disclosure.R | the overview keeps the valued period, stop and cash evidence in their own entries | Pins separate status, windows and the executable refusal call, including exact indentation for the sole over-width argument. It no longer expects a combined status and period. | none |
| test-completion-and-valuation-disclosure.R | status formatting uses the equity bounds even when completion gives other bounds | Checks the valued equity bounds apart from status and pins the generic stop wording. It no longer expects the combined status header. | none |
| test-completion-and-valuation-disclosure.R | a clean overview shows DONE and zero cash refusals without routes | Checks that zero is silent and completed stops have no empty rows. The general diagnostics routes may appear in the summary and completion, and the overview still omits the route. | none |
| test-completion-and-valuation-disclosure.R | a summary lead keeps the stop, compact window, return basis and withheld metrics together | Pins the prefix and compares both labeled windows independently in both financial displays. It no longer checks an eight-line, nonempty, 80-column lead or excludes the general diagnostics link from focused completion. | Adds equality of the focused completion run ID and the original run ID. |
| test-completion-and-valuation-disclosure.R | focused completion wraps affected IDs without losing them | Decodes the affected IDs from the aligned label and preserves their ordering. | none |
| test-completion-and-valuation-disclosure.R | the warning names both assumptions before the return and keeps declaring arguments below the lead | Checks both declaration values on joined lines before opening cash in the overview and financial summary and checks overview indentation. It no longer enforces the former eight-line, nonempty, 80-column lead. | none |
| test-completion-and-valuation-disclosure.R | without completion evidence both prints show the recorded status and an unavailable cash count | Pins the missing-evidence wording and count in all three views. It no longer expects a Performance label in completion. | none |
| test-completion-and-valuation-disclosure.R | cash refusals count primary execution reasons on live and reopened runs | Checks the regrouped exact blocks and replays the printed first-refusal call. | none |
| test-corporate-actions-and-valuation.R | held refused facts count as unsupported while unheld facts only count as sealed refusals | Pins both refusal-heading/count pairs and the focused actions print, including the strict quantity-refusal sentence and qualified economic wording. It no longer expects the former unsupported headline. | none |
| test-corporate-actions-and-valuation.R | unsupported subtypes and missing effective clocks disclose unrepresented held effects | Checks the economic sentence on both financial displays. | none |
| test-corporate-actions-and-valuation.R | absent unheld and represented facts have distinct economic event headlines | Checks the distinct economic sentences and places routine evidence below annualization. | none |
| test-corporate-actions-and-valuation.R | frozen valuation discloses carried exposure and the worthless endpoint bound | Requires both stale and frozen notices when both occurred. | none |
| test-corporate-actions-and-valuation.R | valuation refusal discloses stopped time and holdings without an assumption warning | Checks the stop time and retains the stale-mark notice for the earlier valuations. | none |
| test-corporate-actions-and-valuation.R | cash refusal stops at the effective pulse without posting the dividend | Checks the cash-settlement stop sentence. | none |
| test-corporate-actions-and-valuation.R | terminal mark refusal prints only STOPPED and assumed terminals warn before metrics | Checks the terminal-mark sentence and the assumption warning before metrics. It no longer expects the STOPPED headline in the financial displays. | none |
| test-corporate-actions-and-valuation.R | clean and settlement-only results do not warn and bar-native output omits valuation | Pins the focused settlement evidence and rejects invented assumption notices in both financial displays. The routine Warnings heading is allowed. | Adds identity and invisibility checks for the focused actions print return. |
| test-persistence-completion-evidence.R | incomplete terminal evidence reopens and repeats unchanged without replay | Pins the missing-completion print while retaining the persistent corruption refusals. | none |
| test-persistence-completion-evidence.R | a stopped intraday rotation reopens on the sealed bar axis without repairing a damaged prefix | Checks that reconciliation states the difference and leaves stop time unrecorded. | none |
| test-persistence-completion-evidence.R | a stop on the first pulse persists typed empty equity without an invented valuation | Pins both requested endpoints under Requested and the absence of a Valued row. It no longer excludes the requested endpoints from the overview now that it prints the requested window. | none |
| test-plan-and-result-disclosure.R | results disclose assumed session knowledge and mark defaults by value | Checks both horizons in focused valuation at all three widths and the assumed family in the overview. It no longer checks horizon and history claims in the financial displays. | none |
| test-plan-and-result-disclosure.R | results name a membership universe and show no assumption label when every applied fact is evidenced | Pins the focused valuation record and rejects an assumption-backed notice in the overview, financial summary and focused valuation. Universe and horizon are no longer checked in the overview. | none |
| test-plan-and-result-disclosure.R | bar-native results, experiments and plans disclose their clock and no history policy | Checks the clock in experiment, plan and financial summary and its absence in the overview, alongside focused raw-target sizing. It no longer expects an overview clock line. | none |
| test-plan-and-result-disclosure.R | outer schedules disclose decision and skip counts while inner due queries leave callbacks on every pulse | Checks the paired counts in run info and the overview corruption refusals. It no longer checks schedule ordering in the financial displays because those lines moved. | Adds classed refusal assertions for a negative skip count and a damaged schedule hash. |
| test-result-reads-and-explanations.R | the print headline states an intraday period in full UTC instants and the closed-trade count | Pins the intraday overview and checks the annualized figures against the metric producer. It no longer expects overview clock, sizing or calendar rows. | Adds the classed cadence warning assertions for the overview and metric producer. |
| test-result-reads-and-explanations.R | selected display columns preserve order and summary leaves stored evidence untouched | Checks that the Further details heading follows the metrics. It no longer expects the displaced evidence section there and does not check the position of individual routes. | none |
| test-result-reads-and-explanations.R | summary returns a visible value whose focused reads are its components, live and reopened | Checks the new capital field and exact live and reopened display parity. | Adds capital to the expected returned field list. |
| test-result-reads-and-explanations.R | a saved summary prints offline and unchanged after its store is renamed | Checks saved-value print parity and the forbidden-connection control at every width. | Extends the print return identity and visibility assertion to each console width. |
| test-standard-metrics.R | the default calendar marker shows on plan, experiment, run and summary output through reopen | Checks the marker through reopen in the summary with its flat default phrasing, and in the plan and experiment. It no longer checks an overview calendar line. | none |
| test-units-price-basis-and-universe.R | a bar-native experiment runs with an undeclared basis and shows it as undeclared | Checks the new undeclared price-basis sentence in the overview. | none |
| test-valuation-and-terminal-outcomes.R | one refused member of a terminal group stops the whole group before any disposal | Checks the unsupported settlement sentence for the affected holding. | none |
| test-valuation-and-terminal-outcomes.R | an increased long target without a permissible risk mark stops a counted pulse before execution | Checks the risk stop sentence and the withholding statement on a final-pulse stop. | Adds proof that the final-pulse stop has the risk code and reaches the requested valuation endpoint. |
| test-completion-and-valuation-disclosure.R | a missing bar-native completion still validates the diagnostic summary (new) | Checks the corruption refusal when both the completion and diagnostic summary rows are absent. | Checks the diagnostic corruption class. |
| test-completion-and-valuation-disclosure.R | financial displays preserve missing equity and share ordered drawdown (new) | Checks both financial displays for the canonical missing-drawdown warning and preserves missing endpoint values. It checks the overview's zero drawdown against the metric producer after an interior gap. | Checks returned missing capital, canonical drawdown and two warning expectations. |
| test-completion-and-valuation-disclosure.R | finite values that exceed fixed display width use scientific notation (new) | Checks precision boundaries, the width-48 block and scientific output for a finite annualized return. | Checks that the metric is finite. |
| test-completion-and-valuation-disclosure.R | the financial stop sentence quotes a comma inside one affected ID (new) | Checks that a comma-containing ID stays one quoted instrument. | none |
| test-corporate-actions-and-valuation.R | corporate-action knowledge assumptions follow the sealed header through the displays (new) | Counts each bar-native notice in the overview and financial summary, checks the focused actions notice and checks declared-session family disclosure. It compares live and reopened overview and summary output and checks the saved financial summary offline. | Checks the logical field and forbids a connection when printing the saved financial summary. |
| test-persistence-completion-evidence.R | missing completion retains the valuation stop from existing mark evidence (new) | Checks the recovered stop alongside the missing-evidence warning. | Checks that metrics are still admissible. |

## Exact base-to-worktree changes

The whole-block comparisons use fixtures/result-displays/displays.txt, read by helper-data.R.
The diff records the fixture, reader, and all test changes against 76a44fc49.
~~~diff
diff --git a/tests/testthat/fixtures/result-displays/PROVENANCE.md b/tests/testthat/fixtures/result-displays/PROVENANCE.md
new file mode 100644
index 000000000..958ea0067
--- /dev/null
+++ b/tests/testthat/fixtures/result-displays/PROVENANCE.md
@@ -0,0 +1,19 @@
+# Result displays
+
+Expected text of `print(bt)`, `summary(bt)` and
+`summary(bt, what = "completion")`, compared line by line.
+
+- **Content:** `displays.txt`. Each case starts with `@@ <name>`; the test
+  that builds the run names the case. Runs, prices and seeds are in the
+  tests.
+- **Authority:** the maintainer's layouts and wording of 2026-12-31
+  (Cut 72 amendment, LDG-3467 and LDG-3468), with WS12's stop sentences.
+- **Review:** old and new text are listed in
+  `dev/audit/ws136/expectation_changes.md`.
+- **Update:** a change is a reviewed text difference with its authority.
+  Never overwrite the file with current output to make a test pass.
+
+The correction-round fixture also pins focused valuation, sizing and actions,
+the held-prefix completion display, and first-pulse summary and completion at
+48, 80 and 120 columns. The inputs come from the topic cases that compare each
+whole output.
diff --git a/tests/testthat/fixtures/result-displays/displays.txt b/tests/testthat/fixtures/result-displays/displays.txt
new file mode 100644
index 000000000..2fc869afa
--- /dev/null
+++ b/tests/testthat/fixtures/result-displays/displays.txt
@@ -0,0 +1,2086 @@
+@@ first-summary
+first-screen | INCOMPLETE
+
+Requested    2020-01-01 16:00:00 to 2020-01-04 16:00:00 UTC
+Valued       2020-01-01 16:00:00 to 2020-01-02 16:00:00 UTC
+
+Valuation stopped on 2020-01-03 16:00:00.
+No permissible price for AAA (valuation_horizon_exhausted).
+
+Performance through last valuation
+  Opening Cash                  $50.00
+  Initial Equity                $70.00
+  Final Equity                  $70.00
+
+  Total Return                    0.00%
+  Annualized Return            withheld
+  Max Drawdown                    0.00%
+
+Risk
+  Annualized Volatility        withheld
+  Sharpe Ratio                 withheld
+  Risk-Free Rate                  0.00%
+
+Trading
+  Closed Trades                   0
+  Win Rate                  unavailable (no closed trades)
+  Average Trade             unavailable (no closed trades)
+
+Exposure
+  Time in Market                100.00%
+  Final Invested Exposure        28.57%
+
+Execution
+  Execution Clock: declared_sessions
+  Quantity steps: whole units (default).
+
+Annualization: 252 periods/year (US equity daily, default)
+Price basis split_adjusted (declared).
+
+Warnings
+  Annualized metrics withheld because the run is incomplete.
+  2 cash refusals (insufficient_cash)
+
+First cash refusal:
+  ledgr_run_explain(bt, "BBB", "2020-01-01 16:00:00")
+
+Data limitations
+  No economic events were supplied.
+
+  Check whether your price data captures all relevant economic events before
+  interpreting returns.
+
+Further details:
+  summary(bt, what = "completion")
+  summary(bt, what = "valuation") - prices and history policy
+  summary(bt, what = "actions")
+  summary(bt, what = "sizing")
+  ledgr_results(bt, "diagnostics")
+  ledgr_run_info(snapshot, bt$run_id) - fill timing and schedule
+@@ first-overview
+first-screen | INCOMPLETE
+
+Requested    2020-01-01 16:00:00 to 2020-01-04 16:00:00 UTC
+Valued       2020-01-01 16:00:00 to 2020-01-02 16:00:00 UTC
+
+Valuation stopped on 2020-01-03 16:00:00.
+No permissible price for AAA (valuation_horizon_exhausted).
+
+Performance through last valuation
+
+Opening Cash            $50.00
+Initial Equity          $70.00
+Final Equity            $70.00
+
+Total Return              0.00%
+Annualized Return      withheld
+Max Drawdown              0.00%
+Sharpe Ratio           withheld
+
+Closed Trades             0
+
+Annualized metrics withheld because the run is incomplete.
+2 cash refusals (insufficient_cash)
+Price basis split_adjusted (declared).
+
+First cash refusal:
+  ledgr_run_explain(bt, "BBB", "2020-01-01 16:00:00")
+See ledgr_results(bt, "diagnostics").
+
+Data limitations
+  No economic events were supplied.
+
+  Check whether your price data captures all relevant economic events before
+  interpreting returns.
+
+Use summary(bt, what = "completion") for details.
+@@ quoted-overview-48
+rrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrr... | INCOMPLETE
+Run ID: rrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrr
+rrrrrrrrrrrrrrrrrrrrrrrr
+
+Requested    2020-01-01 16:00:00 to 2020-01-04
+  16:00:00 UTC
+Valued       2020-01-01 16:00:00 to 2020-01-02
+  16:00:00 UTC
+
+Valuation stopped on 2020-01-03 16:00:00.
+No permissible price for AAA
+  (valuation_horizon_exhausted).
+
+Performance through last valuation
+
+Opening Cash        $10,000.00
+Initial Equity      $10,020.00
+Final Equity        $10,020.00
+
+Total Return              0.00%
+Annualized Return      withheld
+Max Drawdown              0.00%
+Sharpe Ratio           withheld
+
+Closed Trades             0
+
+Annualized metrics withheld because the run is
+  incomplete.
+2 cash refusals (insufficient_cash)
+Price basis split_adjusted (declared).
+
+First cash refusal:
+  ledgr_run_explain(bt,
+    "Buy \"this instrument\" with a deliberately long identifier",
+    "2020-01-01 16:00:00")
+See ledgr_results(bt, "diagnostics").
+
+Data limitations
+  No economic events were supplied.
+
+  Check whether your price data captures all
+  relevant economic events before interpreting
+  returns.
+
+Use summary(bt, what = "completion") for
+  details.
+@@ quoted-summary-48
+rrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrr... | INCOMPLETE
+Run ID: rrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrr
+rrrrrrrrrrrrrrrrrrrrrrrr
+
+Requested    2020-01-01 16:00:00 to 2020-01-04
+  16:00:00 UTC
+Valued       2020-01-01 16:00:00 to 2020-01-02
+  16:00:00 UTC
+
+Valuation stopped on 2020-01-03 16:00:00.
+No permissible price for AAA
+  (valuation_horizon_exhausted).
+
+Performance through last valuation
+  Opening Cash              $10,000.00
+  Initial Equity            $10,020.00
+  Final Equity              $10,020.00
+
+  Total Return                    0.00%
+  Annualized Return            withheld
+  Max Drawdown                    0.00%
+
+Risk
+  Annualized Volatility        withheld
+  Sharpe Ratio                 withheld
+  Risk-Free Rate                  0.00%
+
+Trading
+  Closed Trades                   0
+  Win Rate                  unavailable (no
+    closed trades)
+  Average Trade             unavailable (no
+    closed trades)
+
+Exposure
+  Time in Market                100.00%
+  Final Invested Exposure         0.20%
+
+Execution
+  Execution Clock: declared_sessions
+  Quantity steps: whole units (default).
+
+Annualization: 252 periods/year (US equity
+  daily, default)
+Price basis split_adjusted (declared).
+
+Warnings
+  Annualized metrics withheld because the run is
+  incomplete.
+  2 cash refusals (insufficient_cash)
+
+First cash refusal:
+  ledgr_run_explain(bt,
+    "Buy \"this instrument\" with a deliberately long identifier",
+    "2020-01-01 16:00:00")
+
+Data limitations
+  No economic events were supplied.
+
+  Check whether your price data captures all
+  relevant economic events before interpreting
+  returns.
+
+Further details:
+  summary(bt, what = "completion")
+  summary(bt, what = "valuation") - prices and
+    history policy
+  summary(bt, what = "actions")
+  summary(bt, what = "sizing")
+  ledgr_results(bt, "diagnostics")
+  ledgr_run_info(snapshot, bt$run_id) - fill
+    timing and schedule
+@@ quoted-completion-48
+rrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrr... | INCOMPLETE
+Run ID: rrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrr
+rrrrrrrrrrrrrrrrrrrrrrrr
+
+UTC     Requested           Valued
+From    2020-01-01 16:00:00 2020-01-01 16:00:00
+Through 2020-01-04 16:00:00 2020-01-02 16:00:00
+
+Last Execution     none recorded
+
+Valuation stopped
+  Time               2020-01-03 16:00:00 UTC
+  Reason             No permissible price
+                     available
+  Reason Code        valuation_horizon_exhausted
+  Affected IDs       AAA
+  Affected Exposure  $20.00
+  Exposure Basis     Last accepted close (gross)
+
+Annualized return, volatility and Sharpe ratio
+  withheld.
+
+2 cash refusals (insufficient_cash)
+
+First cash refusal:
+  ledgr_run_explain(bt,
+    "Buy \"this instrument\" with a deliberately long identifier",
+    "2020-01-01 16:00:00")
+
+See ledgr_results(bt, "diagnostics") for
+  details.
+@@ held-summary-48
+xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx... | INCOMPLETE
+Run ID: xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx
+xxxxxxxxxxxxxxxxxxxxxxxx
+
+Requested    2020-01-01 16:00:00 to 2020-01-04
+  16:00:00 UTC
+Valued       2020-01-01 16:00:00 to 2020-01-02
+  16:00:00 UTC
+
+Valuation stopped on 2020-01-03 16:00:00.
+No permissible price for AAA
+  (valuation_horizon_exhausted).
+
+Performance through last valuation
+  Opening Cash                 $100.00
+  Initial Equity               $120.00
+  Final Equity                 $120.00
+
+  Total Return                    0.00%
+  Annualized Return            withheld
+  Max Drawdown                    0.00%
+
+Risk
+  Annualized Volatility        withheld
+  Sharpe Ratio                 withheld
+  Risk-Free Rate                  0.00%
+
+Trading
+  Closed Trades                   0
+  Win Rate                  unavailable (no
+    closed trades)
+  Average Trade             unavailable (no
+    closed trades)
+
+Exposure
+  Time in Market                100.00%
+  Final Invested Exposure        16.67%
+
+Execution
+  Execution Clock: declared_sessions
+  Quantity steps: whole units (default).
+
+Annualization: 252 periods/year (US equity
+  daily, default)
+Price basis split_adjusted (declared).
+
+Warnings
+  Annualized metrics withheld because the run is
+  incomplete.
+
+Data limitations
+  No economic events were supplied.
+
+  Check whether your price data captures all
+  relevant economic events before interpreting
+  returns.
+
+Further details:
+  summary(bt, what = "completion")
+  summary(bt, what = "valuation") - prices and
+    history policy
+  summary(bt, what = "actions")
+  summary(bt, what = "sizing")
+  ledgr_results(bt, "diagnostics")
+  ledgr_run_info(snapshot, bt$run_id) - fill
+    timing and schedule
+@@ missing-overview-48
+unevidenced | DONE
+
+Completion evidence unavailable.
+Coverage of the requested period cannot be
+  verified.
+Recorded valuations: 2020-01-01 16:00:00 to
+  2020-01-04 16:00:00 UTC
+
+Initial Equity         $100.00
+Final Equity           $102.00
+
+Total Return              2.00%
+Annualized Return       427.73%
+Max Drawdown              0.00%
+Sharpe Ratio             18.33
+
+Closed Trades             0
+
+Cash refusal count unavailable.
+Price basis split_adjusted (declared).
+
+Data limitations
+  No economic events were supplied.
+
+  Check whether your price data captures all
+  relevant economic events before interpreting
+  returns.
+
+Use summary(bt) for metrics and evidence.
+@@ missing-summary-48
+unevidenced | DONE
+
+Completion evidence unavailable.
+Coverage of the requested period cannot be
+  verified.
+
+Performance
+  Initial Equity               $100.00
+  Final Equity                 $102.00
+
+  Total Return                    2.00%
+  Annualized Return             427.73%
+  Max Drawdown                    0.00%
+
+Risk
+  Annualized Volatility           9.12%
+  Sharpe Ratio                   18.330
+  Risk-Free Rate                  0.00%
+
+Trading
+  Closed Trades                   0
+  Win Rate                  unavailable (no
+    closed trades)
+  Average Trade             unavailable (no
+    closed trades)
+
+Exposure
+  Time in Market                 75.00%
+  Final Invested Exposure        12.75%
+
+Execution
+  Execution Clock: declared_sessions
+  Quantity steps: whole units (default).
+
+Annualization: 252 periods/year (US equity
+  daily, default)
+Price basis split_adjusted (declared).
+
+Warnings
+  Cash refusal count unavailable.
+
+Data limitations
+  No economic events were supplied.
+
+  Check whether your price data captures all
+  relevant economic events before interpreting
+  returns.
+
+Further details:
+  summary(bt, what = "completion")
+  summary(bt, what = "valuation") - prices and
+    history policy
+  summary(bt, what = "actions")
+  summary(bt, what = "sizing")
+  ledgr_results(bt, "diagnostics")
+  ledgr_run_info(snapshot, bt$run_id) - fill
+    timing and schedule
+@@ quoted-overview-80
+rrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrr | INCOMPLETE
+
+Requested    2020-01-01 16:00:00 to 2020-01-04 16:00:00 UTC
+Valued       2020-01-01 16:00:00 to 2020-01-02 16:00:00 UTC
+
+Valuation stopped on 2020-01-03 16:00:00.
+No permissible price for AAA (valuation_horizon_exhausted).
+
+Performance through last valuation
+
+Opening Cash        $10,000.00
+Initial Equity      $10,020.00
+Final Equity        $10,020.00
+
+Total Return              0.00%
+Annualized Return      withheld
+Max Drawdown              0.00%
+Sharpe Ratio           withheld
+
+Closed Trades             0
+
+Annualized metrics withheld because the run is incomplete.
+2 cash refusals (insufficient_cash)
+Price basis split_adjusted (declared).
+
+First cash refusal:
+  ledgr_run_explain(bt,
+    "Buy \"this instrument\" with a deliberately long identifier",
+    "2020-01-01 16:00:00")
+See ledgr_results(bt, "diagnostics").
+
+Data limitations
+  No economic events were supplied.
+
+  Check whether your price data captures all relevant economic events before
+  interpreting returns.
+
+Use summary(bt, what = "completion") for details.
+@@ quoted-summary-80
+rrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrr | INCOMPLETE
+
+Requested    2020-01-01 16:00:00 to 2020-01-04 16:00:00 UTC
+Valued       2020-01-01 16:00:00 to 2020-01-02 16:00:00 UTC
+
+Valuation stopped on 2020-01-03 16:00:00.
+No permissible price for AAA (valuation_horizon_exhausted).
+
+Performance through last valuation
+  Opening Cash              $10,000.00
+  Initial Equity            $10,020.00
+  Final Equity              $10,020.00
+
+  Total Return                    0.00%
+  Annualized Return            withheld
+  Max Drawdown                    0.00%
+
+Risk
+  Annualized Volatility        withheld
+  Sharpe Ratio                 withheld
+  Risk-Free Rate                  0.00%
+
+Trading
+  Closed Trades                   0
+  Win Rate                  unavailable (no closed trades)
+  Average Trade             unavailable (no closed trades)
+
+Exposure
+  Time in Market                100.00%
+  Final Invested Exposure         0.20%
+
+Execution
+  Execution Clock: declared_sessions
+  Quantity steps: whole units (default).
+
+Annualization: 252 periods/year (US equity daily, default)
+Price basis split_adjusted (declared).
+
+Warnings
+  Annualized metrics withheld because the run is incomplete.
+  2 cash refusals (insufficient_cash)
+
+First cash refusal:
+  ledgr_run_explain(bt,
+    "Buy \"this instrument\" with a deliberately long identifier",
+    "2020-01-01 16:00:00")
+
+Data limitations
+  No economic events were supplied.
+
+  Check whether your price data captures all relevant economic events before
+  interpreting returns.
+
+Further details:
+  summary(bt, what = "completion")
+  summary(bt, what = "valuation") - prices and history policy
+  summary(bt, what = "actions")
+  summary(bt, what = "sizing")
+  ledgr_results(bt, "diagnostics")
+  ledgr_run_info(snapshot, bt$run_id) - fill timing and schedule
+@@ quoted-completion-80
+rrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrr | INCOMPLETE
+
+UTC         From                  Through
+Requested   2020-01-01 16:00:00   2020-01-04 16:00:00
+Valued      2020-01-01 16:00:00   2020-01-02 16:00:00
+
+Last Execution     none recorded
+
+Valuation stopped
+  Time               2020-01-03 16:00:00 UTC
+  Reason             No permissible price available
+  Reason Code        valuation_horizon_exhausted
+  Affected IDs       AAA
+  Affected Exposure  $20.00
+  Exposure Basis     Last accepted close (gross)
+
+Annualized return, volatility and Sharpe ratio withheld.
+
+2 cash refusals (insufficient_cash)
+
+First cash refusal:
+  ledgr_run_explain(bt,
+    "Buy \"this instrument\" with a deliberately long identifier",
+    "2020-01-01 16:00:00")
+
+See ledgr_results(bt, "diagnostics") for details.
+@@ held-summary-80
+xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx | INCOMPLETE
+
+Requested    2020-01-01 16:00:00 to 2020-01-04 16:00:00 UTC
+Valued       2020-01-01 16:00:00 to 2020-01-02 16:00:00 UTC
+
+Valuation stopped on 2020-01-03 16:00:00.
+No permissible price for AAA (valuation_horizon_exhausted).
+
+Performance through last valuation
+  Opening Cash                 $100.00
+  Initial Equity               $120.00
+  Final Equity                 $120.00
+
+  Total Return                    0.00%
+  Annualized Return            withheld
+  Max Drawdown                    0.00%
+
+Risk
+  Annualized Volatility        withheld
+  Sharpe Ratio                 withheld
+  Risk-Free Rate                  0.00%
+
+Trading
+  Closed Trades                   0
+  Win Rate                  unavailable (no closed trades)
+  Average Trade             unavailable (no closed trades)
+
+Exposure
+  Time in Market                100.00%
+  Final Invested Exposure        16.67%
+
+Execution
+  Execution Clock: declared_sessions
+  Quantity steps: whole units (default).
+
+Annualization: 252 periods/year (US equity daily, default)
+Price basis split_adjusted (declared).
+
+Warnings
+  Annualized metrics withheld because the run is incomplete.
+
+Data limitations
+  No economic events were supplied.
+
+  Check whether your price data captures all relevant economic events before
+  interpreting returns.
+
+Further details:
+  summary(bt, what = "completion")
+  summary(bt, what = "valuation") - prices and history policy
+  summary(bt, what = "actions")
+  summary(bt, what = "sizing")
+  ledgr_results(bt, "diagnostics")
+  ledgr_run_info(snapshot, bt$run_id) - fill timing and schedule
+@@ missing-overview-80
+unevidenced | DONE
+
+Completion evidence unavailable.
+Coverage of the requested period cannot be verified.
+Recorded valuations: 2020-01-01 16:00:00 to 2020-01-04 16:00:00 UTC
+
+Initial Equity         $100.00
+Final Equity           $102.00
+
+Total Return              2.00%
+Annualized Return       427.73%
+Max Drawdown              0.00%
+Sharpe Ratio             18.33
+
+Closed Trades             0
+
+Cash refusal count unavailable.
+Price basis split_adjusted (declared).
+
+Data limitations
+  No economic events were supplied.
+
+  Check whether your price data captures all relevant economic events before
+  interpreting returns.
+
+Use summary(bt) for metrics and evidence.
+@@ missing-summary-80
+unevidenced | DONE
+
+Completion evidence unavailable.
+Coverage of the requested period cannot be verified.
+
+Performance
+  Initial Equity               $100.00
+  Final Equity                 $102.00
+
+  Total Return                    2.00%
+  Annualized Return             427.73%
+  Max Drawdown                    0.00%
+
+Risk
+  Annualized Volatility           9.12%
+  Sharpe Ratio                   18.330
+  Risk-Free Rate                  0.00%
+
+Trading
+  Closed Trades                   0
+  Win Rate                  unavailable (no closed trades)
+  Average Trade             unavailable (no closed trades)
+
+Exposure
+  Time in Market                 75.00%
+  Final Invested Exposure        12.75%
+
+Execution
+  Execution Clock: declared_sessions
+  Quantity steps: whole units (default).
+
+Annualization: 252 periods/year (US equity daily, default)
+Price basis split_adjusted (declared).
+
+Warnings
+  Cash refusal count unavailable.
+
+Data limitations
+  No economic events were supplied.
+
+  Check whether your price data captures all relevant economic events before
+  interpreting returns.
+
+Further details:
+  summary(bt, what = "completion")
+  summary(bt, what = "valuation") - prices and history policy
+  summary(bt, what = "actions")
+  summary(bt, what = "sizing")
+  ledgr_results(bt, "diagnostics")
+  ledgr_run_info(snapshot, bt$run_id) - fill timing and schedule
+@@ quoted-overview-120
+rrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrr | INCOMPLETE
+
+Requested    2020-01-01 16:00:00 to 2020-01-04 16:00:00 UTC
+Valued       2020-01-01 16:00:00 to 2020-01-02 16:00:00 UTC
+
+Valuation stopped on 2020-01-03 16:00:00.
+No permissible price for AAA (valuation_horizon_exhausted).
+
+Performance through last valuation
+
+Opening Cash        $10,000.00
+Initial Equity      $10,020.00
+Final Equity        $10,020.00
+
+Total Return              0.00%
+Annualized Return      withheld
+Max Drawdown              0.00%
+Sharpe Ratio           withheld
+
+Closed Trades             0
+
+Annualized metrics withheld because the run is incomplete.
+2 cash refusals (insufficient_cash)
+Price basis split_adjusted (declared).
+
+First cash refusal:
+  ledgr_run_explain(bt, "Buy \"this instrument\" with a deliberately long identifier", "2020-01-01 16:00:00")
+See ledgr_results(bt, "diagnostics").
+
+Data limitations
+  No economic events were supplied.
+
+  Check whether your price data captures all relevant economic events before interpreting returns.
+
+Use summary(bt, what = "completion") for details.
+@@ quoted-summary-120
+rrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrr | INCOMPLETE
+
+Requested    2020-01-01 16:00:00 to 2020-01-04 16:00:00 UTC
+Valued       2020-01-01 16:00:00 to 2020-01-02 16:00:00 UTC
+
+Valuation stopped on 2020-01-03 16:00:00.
+No permissible price for AAA (valuation_horizon_exhausted).
+
+Performance through last valuation
+  Opening Cash              $10,000.00
+  Initial Equity            $10,020.00
+  Final Equity              $10,020.00
+
+  Total Return                    0.00%
+  Annualized Return            withheld
+  Max Drawdown                    0.00%
+
+Risk
+  Annualized Volatility        withheld
+  Sharpe Ratio                 withheld
+  Risk-Free Rate                  0.00%
+
+Trading
+  Closed Trades                   0
+  Win Rate                  unavailable (no closed trades)
+  Average Trade             unavailable (no closed trades)
+
+Exposure
+  Time in Market                100.00%
+  Final Invested Exposure         0.20%
+
+Execution
+  Execution Clock: declared_sessions
+  Quantity steps: whole units (default).
+
+Annualization: 252 periods/year (US equity daily, default)
+Price basis split_adjusted (declared).
+
+Warnings
+  Annualized metrics withheld because the run is incomplete.
+  2 cash refusals (insufficient_cash)
+
+First cash refusal:
+  ledgr_run_explain(bt, "Buy \"this instrument\" with a deliberately long identifier", "2020-01-01 16:00:00")
+
+Data limitations
+  No economic events were supplied.
+
+  Check whether your price data captures all relevant economic events before interpreting returns.
+
+Further details:
+  summary(bt, what = "completion")
+  summary(bt, what = "valuation") - prices and history policy
+  summary(bt, what = "actions")
+  summary(bt, what = "sizing")
+  ledgr_results(bt, "diagnostics")
+  ledgr_run_info(snapshot, bt$run_id) - fill timing and schedule
+@@ quoted-completion-120
+rrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrr | INCOMPLETE
+
+UTC         From                  Through
+Requested   2020-01-01 16:00:00   2020-01-04 16:00:00
+Valued      2020-01-01 16:00:00   2020-01-02 16:00:00
+
+Last Execution     none recorded
+
+Valuation stopped
+  Time               2020-01-03 16:00:00 UTC
+  Reason             No permissible price available
+  Reason Code        valuation_horizon_exhausted
+  Affected IDs       AAA
+  Affected Exposure  $20.00
+  Exposure Basis     Last accepted close (gross)
+
+Annualized return, volatility and Sharpe ratio withheld.
+
+2 cash refusals (insufficient_cash)
+
+First cash refusal:
+  ledgr_run_explain(bt, "Buy \"this instrument\" with a deliberately long identifier", "2020-01-01 16:00:00")
+
+See ledgr_results(bt, "diagnostics") for details.
+@@ held-summary-120
+xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx | INCOMPLETE
+
+Requested    2020-01-01 16:00:00 to 2020-01-04 16:00:00 UTC
+Valued       2020-01-01 16:00:00 to 2020-01-02 16:00:00 UTC
+
+Valuation stopped on 2020-01-03 16:00:00.
+No permissible price for AAA (valuation_horizon_exhausted).
+
+Performance through last valuation
+  Opening Cash                 $100.00
+  Initial Equity               $120.00
+  Final Equity                 $120.00
+
+  Total Return                    0.00%
+  Annualized Return            withheld
+  Max Drawdown                    0.00%
+
+Risk
+  Annualized Volatility        withheld
+  Sharpe Ratio                 withheld
+  Risk-Free Rate                  0.00%
+
+Trading
+  Closed Trades                   0
+  Win Rate                  unavailable (no closed trades)
+  Average Trade             unavailable (no closed trades)
+
+Exposure
+  Time in Market                100.00%
+  Final Invested Exposure        16.67%
+
+Execution
+  Execution Clock: declared_sessions
+  Quantity steps: whole units (default).
+
+Annualization: 252 periods/year (US equity daily, default)
+Price basis split_adjusted (declared).
+
+Warnings
+  Annualized metrics withheld because the run is incomplete.
+
+Data limitations
+  No economic events were supplied.
+
+  Check whether your price data captures all relevant economic events before interpreting returns.
+
+Further details:
+  summary(bt, what = "completion")
+  summary(bt, what = "valuation") - prices and history policy
+  summary(bt, what = "actions")
+  summary(bt, what = "sizing")
+  ledgr_results(bt, "diagnostics")
+  ledgr_run_info(snapshot, bt$run_id) - fill timing and schedule
+@@ missing-overview-120
+unevidenced | DONE
+
+Completion evidence unavailable.
+Coverage of the requested period cannot be verified.
+Recorded valuations: 2020-01-01 16:00:00 to 2020-01-04 16:00:00 UTC
+
+Initial Equity         $100.00
+Final Equity           $102.00
+
+Total Return              2.00%
+Annualized Return       427.73%
+Max Drawdown              0.00%
+Sharpe Ratio             18.33
+
+Closed Trades             0
+
+Cash refusal count unavailable.
+Price basis split_adjusted (declared).
+
+Data limitations
+  No economic events were supplied.
+
+  Check whether your price data captures all relevant economic events before interpreting returns.
+
+Use summary(bt) for metrics and evidence.
+@@ missing-summary-120
+unevidenced | DONE
+
+Completion evidence unavailable.
+Coverage of the requested period cannot be verified.
+
+Performance
+  Initial Equity               $100.00
+  Final Equity                 $102.00
+
+  Total Return                    2.00%
+  Annualized Return             427.73%
+  Max Drawdown                    0.00%
+
+Risk
+  Annualized Volatility           9.12%
+  Sharpe Ratio                   18.330
+  Risk-Free Rate                  0.00%
+
+Trading
+  Closed Trades                   0
+  Win Rate                  unavailable (no closed trades)
+  Average Trade             unavailable (no closed trades)
+
+Exposure
+  Time in Market                 75.00%
+  Final Invested Exposure        12.75%
+
+Execution
+  Execution Clock: declared_sessions
+  Quantity steps: whole units (default).
+
+Annualization: 252 periods/year (US equity daily, default)
+Price basis split_adjusted (declared).
+
+Warnings
+  Cash refusal count unavailable.
+
+Data limitations
+  No economic events were supplied.
+
+  Check whether your price data captures all relevant economic events before interpreting returns.
+
+Further details:
+  summary(bt, what = "completion")
+  summary(bt, what = "valuation") - prices and history policy
+  summary(bt, what = "actions")
+  summary(bt, what = "sizing")
+  ledgr_results(bt, "diagnostics")
+  ledgr_run_info(snapshot, bt$run_id) - fill timing and schedule
+@@ fee-overview
+fee | DONE
+2020-01-01 16:00:00 to 2020-01-02 16:00:00 UTC
+
+Initial Equity          $50.00
+Final Equity            $50.00
+
+Total Return              0.00%
+Annualized Return         0.00%
+Max Drawdown              0.00%
+Sharpe Ratio                N/A
+
+Closed Trades             0
+
+1 cash refusal (insufficient_cash)
+Price basis split_adjusted (declared).
+
+First cash refusal:
+  ledgr_run_explain(bt, "AAA", "2020-01-01 16:00:00")
+See ledgr_results(bt, "diagnostics").
+
+Data limitations
+  No economic events were supplied.
+
+  Check whether your price data captures all relevant economic events before
+  interpreting returns.
+
+Use summary(bt) for metrics and evidence.
+@@ fee-summary
+fee | DONE
+2020-01-01 16:00:00 to 2020-01-02 16:00:00 UTC
+
+Performance
+  Initial Equity                $50.00
+  Final Equity                  $50.00
+
+  Total Return                    0.00%
+  Annualized Return               0.00%
+  Max Drawdown                    0.00%
+
+Risk
+  Annualized Volatility     unavailable
+  Sharpe Ratio                      N/A
+  Risk-Free Rate                  0.00%
+
+Trading
+  Closed Trades                   0
+  Win Rate                  unavailable (no closed trades)
+  Average Trade             unavailable (no closed trades)
+
+Exposure
+  Time in Market                  0.00%
+  Final Invested Exposure         0.00%
+
+Execution
+  Execution Clock: declared_sessions
+  Quantity steps: whole units (default).
+
+Annualization: 252 periods/year (US equity daily, default)
+Price basis split_adjusted (declared).
+
+Warnings
+  1 cash refusal (insufficient_cash)
+
+First cash refusal:
+  ledgr_run_explain(bt, "AAA", "2020-01-01 16:00:00")
+
+Data limitations
+  No economic events were supplied.
+
+  Check whether your price data captures all relevant economic events before
+  interpreting returns.
+
+Further details:
+  summary(bt, what = "completion")
+  summary(bt, what = "valuation") - prices and history policy
+  summary(bt, what = "actions")
+  summary(bt, what = "sizing")
+  ledgr_results(bt, "diagnostics")
+  ledgr_run_info(snapshot, bt$run_id) - fill timing and schedule
+@@ fee-completion
+fee | DONE
+
+UTC         From                  Through
+Requested   2020-01-01 16:00:00   2020-01-02 16:00:00
+Valued      2020-01-01 16:00:00   2020-01-02 16:00:00
+
+Last Execution     none recorded
+
+1 cash refusal (insufficient_cash)
+
+First cash refusal:
+  ledgr_run_explain(bt, "AAA", "2020-01-01 16:00:00")
+
+See ledgr_results(bt, "diagnostics") for details.
+@@ halt-overview
+halt | DONE
+2020-01-01 16:00:00 to 2020-01-02 16:00:00 UTC
+
+Initial Equity          $50.00
+Final Equity            $50.00
+
+Total Return              0.00%
+Annualized Return         0.00%
+Max Drawdown              0.00%
+Sharpe Ratio                N/A
+
+Closed Trades             0
+
+Price basis split_adjusted (declared).
+
+Data limitations
+  No economic events were supplied.
+
+  Check whether your price data captures all relevant economic events before
+  interpreting returns.
+
+Use summary(bt) for metrics and evidence.
+@@ halt-summary
+halt | DONE
+2020-01-01 16:00:00 to 2020-01-02 16:00:00 UTC
+
+Performance
+  Initial Equity                $50.00
+  Final Equity                  $50.00
+
+  Total Return                    0.00%
+  Annualized Return               0.00%
+  Max Drawdown                    0.00%
+
+Risk
+  Annualized Volatility     unavailable
+  Sharpe Ratio                      N/A
+  Risk-Free Rate                  0.00%
+
+Trading
+  Closed Trades                   0
+  Win Rate                  unavailable (no closed trades)
+  Average Trade             unavailable (no closed trades)
+
+Exposure
+  Time in Market                  0.00%
+  Final Invested Exposure         0.00%
+
+Execution
+  Execution Clock: declared_sessions
+  Quantity steps: whole units (default).
+
+Annualization: 252 periods/year (US equity daily, default)
+Price basis split_adjusted (declared).
+
+Data limitations
+  No economic events were supplied.
+
+  Check whether your price data captures all relevant economic events before
+  interpreting returns.
+
+Further details:
+  summary(bt, what = "completion")
+  summary(bt, what = "valuation") - prices and history policy
+  summary(bt, what = "actions")
+  summary(bt, what = "sizing")
+  ledgr_results(bt, "diagnostics")
+  ledgr_run_info(snapshot, bt$run_id) - fill timing and schedule
+@@ halt-completion
+halt | DONE
+
+UTC         From                  Through
+Requested   2020-01-01 16:00:00   2020-01-02 16:00:00
+Valued      2020-01-01 16:00:00   2020-01-02 16:00:00
+
+Last Execution     none recorded
+
+See ledgr_results(bt, "diagnostics") for details.
+@@ hold-overview
+hold | DONE
+2020-01-01 16:00:00 to 2020-01-03 16:00:00 UTC
+
+Initial Equity          $50.00
+Final Equity            $50.00
+
+Total Return              0.00%
+Annualized Return         0.00%
+Max Drawdown              0.00%
+Sharpe Ratio                N/A
+
+Closed Trades             0
+
+Price basis split_adjusted (declared).
+
+Data limitations
+  No economic events were supplied.
+
+  Check whether your price data captures all relevant economic events before
+  interpreting returns.
+
+Use summary(bt) for metrics and evidence.
+@@ hold-summary
+hold | DONE
+2020-01-01 16:00:00 to 2020-01-03 16:00:00 UTC
+
+Performance
+  Initial Equity                $50.00
+  Final Equity                  $50.00
+
+  Total Return                    0.00%
+  Annualized Return               0.00%
+  Max Drawdown                    0.00%
+
+Risk
+  Annualized Volatility           0.00%
+  Sharpe Ratio                      N/A
+  Risk-Free Rate                  0.00%
+
+Trading
+  Closed Trades                   0
+  Win Rate                  unavailable (no closed trades)
+  Average Trade             unavailable (no closed trades)
+
+Exposure
+  Time in Market                  0.00%
+  Final Invested Exposure         0.00%
+
+Execution
+  Execution Clock: declared_sessions
+  Quantity steps: whole units (default).
+
+Annualization: 252 periods/year (US equity daily, default)
+Price basis split_adjusted (declared).
+
+Data limitations
+  No economic events were supplied.
+
+  Check whether your price data captures all relevant economic events before
+  interpreting returns.
+
+Further details:
+  summary(bt, what = "completion")
+  summary(bt, what = "valuation") - prices and history policy
+  summary(bt, what = "actions")
+  summary(bt, what = "sizing")
+  ledgr_results(bt, "diagnostics")
+  ledgr_run_info(snapshot, bt$run_id) - fill timing and schedule
+@@ hold-completion
+hold | DONE
+
+UTC         From                  Through
+Requested   2020-01-01 16:00:00   2020-01-03 16:00:00
+Valued      2020-01-01 16:00:00   2020-01-03 16:00:00
+
+Last Execution     none recorded
+
+See ledgr_results(bt, "diagnostics") for details.
+@@ mixed-overview
+mixed | DONE
+2020-01-01 16:00:00 to 2020-01-03 16:00:00 UTC
+
+Initial Equity          $50.00
+Final Equity            $50.00
+
+Total Return              0.00%
+Annualized Return         0.00%
+Max Drawdown              0.00%
+Sharpe Ratio                N/A
+
+Closed Trades             0
+
+2 cash refusals (insufficient_cash)
+Price basis split_adjusted (declared).
+
+First cash refusal:
+  ledgr_run_explain(bt, "BBB", "2020-01-01 16:00:00")
+See ledgr_results(bt, "diagnostics").
+
+Data limitations
+  No economic events were supplied.
+
+  Check whether your price data captures all relevant economic events before
+  interpreting returns.
+
+Use summary(bt) for metrics and evidence.
+@@ mixed-summary
+mixed | DONE
+2020-01-01 16:00:00 to 2020-01-03 16:00:00 UTC
+
+Performance
+  Initial Equity                $50.00
+  Final Equity                  $50.00
+
+  Total Return                    0.00%
+  Annualized Return               0.00%
+  Max Drawdown                    0.00%
+
+Risk
+  Annualized Volatility           0.00%
+  Sharpe Ratio                      N/A
+  Risk-Free Rate                  0.00%
+
+Trading
+  Closed Trades                   0
+  Win Rate                  unavailable (no closed trades)
+  Average Trade             unavailable (no closed trades)
+
+Exposure
+  Time in Market                 66.67%
+  Final Invested Exposure        80.00%
+
+Execution
+  Execution Clock: declared_sessions
+  Quantity steps: whole units (default).
+
+Annualization: 252 periods/year (US equity daily, default)
+Price basis split_adjusted (declared).
+
+Warnings
+  2 cash refusals (insufficient_cash)
+
+First cash refusal:
+  ledgr_run_explain(bt, "BBB", "2020-01-01 16:00:00")
+
+Data limitations
+  No economic events were supplied.
+
+  Check whether your price data captures all relevant economic events before
+  interpreting returns.
+
+Further details:
+  summary(bt, what = "completion")
+  summary(bt, what = "valuation") - prices and history policy
+  summary(bt, what = "actions")
+  summary(bt, what = "sizing")
+  ledgr_results(bt, "diagnostics")
+  ledgr_run_info(snapshot, bt$run_id) - fill timing and schedule
+@@ mixed-completion
+mixed | DONE
+
+UTC         From                  Through
+Requested   2020-01-01 16:00:00   2020-01-03 16:00:00
+Valued      2020-01-01 16:00:00   2020-01-03 16:00:00
+
+Last Execution     2020-01-02 09:30:00
+
+2 cash refusals (insufficient_cash)
+
+First cash refusal:
+  ledgr_run_explain(bt, "BBB", "2020-01-01 16:00:00")
+
+See ledgr_results(bt, "diagnostics") for details.
+@@ repeated-overview
+repeated | DONE
+2020-01-01 16:00:00 to 2020-01-03 16:00:00 UTC
+
+Initial Equity          $50.00
+Final Equity            $50.00
+
+Total Return              0.00%
+Annualized Return         0.00%
+Max Drawdown              0.00%
+Sharpe Ratio                N/A
+
+Closed Trades             0
+
+4 cash refusals (insufficient_cash)
+Price basis split_adjusted (declared).
+
+First cash refusal:
+  ledgr_run_explain(bt, "AAA", "2020-01-01 16:00:00")
+See ledgr_results(bt, "diagnostics").
+
+Data limitations
+  No economic events were supplied.
+
+  Check whether your price data captures all relevant economic events before
+  interpreting returns.
+
+Use summary(bt) for metrics and evidence.
+@@ repeated-summary
+repeated | DONE
+2020-01-01 16:00:00 to 2020-01-03 16:00:00 UTC
+
+Performance
+  Initial Equity                $50.00
+  Final Equity                  $50.00
+
+  Total Return                    0.00%
+  Annualized Return               0.00%
+  Max Drawdown                    0.00%
+
+Risk
+  Annualized Volatility           0.00%
+  Sharpe Ratio                      N/A
+  Risk-Free Rate                  0.00%
+
+Trading
+  Closed Trades                   0
+  Win Rate                  unavailable (no closed trades)
+  Average Trade             unavailable (no closed trades)
+
+Exposure
+  Time in Market                  0.00%
+  Final Invested Exposure         0.00%
+
+Execution
+  Execution Clock: declared_sessions
+  Quantity steps: whole units (default).
+
+Annualization: 252 periods/year (US equity daily, default)
+Price basis split_adjusted (declared).
+
+Warnings
+  4 cash refusals (insufficient_cash)
+
+First cash refusal:
+  ledgr_run_explain(bt, "AAA", "2020-01-01 16:00:00")
+
+Data limitations
+  No economic events were supplied.
+
+  Check whether your price data captures all relevant economic events before
+  interpreting returns.
+
+Further details:
+  summary(bt, what = "completion")
+  summary(bt, what = "valuation") - prices and history policy
+  summary(bt, what = "actions")
+  summary(bt, what = "sizing")
+  ledgr_results(bt, "diagnostics")
+  ledgr_run_info(snapshot, bt$run_id) - fill timing and schedule
+@@ repeated-completion
+repeated | DONE
+
+UTC         From                  Through
+Requested   2020-01-01 16:00:00   2020-01-03 16:00:00
+Valued      2020-01-01 16:00:00   2020-01-03 16:00:00
+
+Last Execution     none recorded
+
+4 cash refusals (insufficient_cash)
+
+First cash refusal:
+  ledgr_run_explain(bt, "AAA", "2020-01-01 16:00:00")
+
+See ledgr_results(bt, "diagnostics") for details.
+@@ stop-overview
+stop | INCOMPLETE
+
+Requested    2020-01-01 16:00:00 to 2020-01-04 16:00:00 UTC
+Valued       2020-01-01 16:00:00 to 2020-01-02 16:00:00 UTC
+
+Valuation stopped on 2020-01-03 16:00:00.
+No permissible price for AAA (valuation_horizon_exhausted).
+
+Performance through last valuation
+
+Opening Cash            $50.00
+Initial Equity          $70.00
+Final Equity            $70.00
+
+Total Return              0.00%
+Annualized Return      withheld
+Max Drawdown              0.00%
+Sharpe Ratio           withheld
+
+Closed Trades             0
+
+Annualized metrics withheld because the run is incomplete.
+2 cash refusals (insufficient_cash)
+Price basis split_adjusted (declared).
+
+First cash refusal:
+  ledgr_run_explain(bt, "BBB", "2020-01-01 16:00:00")
+See ledgr_results(bt, "diagnostics").
+
+Data limitations
+  No economic events were supplied.
+
+  Check whether your price data captures all relevant economic events before
+  interpreting returns.
+
+Use summary(bt, what = "completion") for details.
+@@ stop-summary
+stop | INCOMPLETE
+
+Requested    2020-01-01 16:00:00 to 2020-01-04 16:00:00 UTC
+Valued       2020-01-01 16:00:00 to 2020-01-02 16:00:00 UTC
+
+Valuation stopped on 2020-01-03 16:00:00.
+No permissible price for AAA (valuation_horizon_exhausted).
+
+Performance through last valuation
+  Opening Cash                  $50.00
+  Initial Equity                $70.00
+  Final Equity                  $70.00
+
+  Total Return                    0.00%
+  Annualized Return            withheld
+  Max Drawdown                    0.00%
+
+Risk
+  Annualized Volatility        withheld
+  Sharpe Ratio                 withheld
+  Risk-Free Rate                  0.00%
+
+Trading
+  Closed Trades                   0
+  Win Rate                  unavailable (no closed trades)
+  Average Trade             unavailable (no closed trades)
+
+Exposure
+  Time in Market                100.00%
+  Final Invested Exposure        28.57%
+
+Execution
+  Execution Clock: declared_sessions
+  Quantity steps: whole units (default).
+
+Annualization: 252 periods/year (US equity daily, default)
+Price basis split_adjusted (declared).
+
+Warnings
+  Annualized metrics withheld because the run is incomplete.
+  2 cash refusals (insufficient_cash)
+
+First cash refusal:
+  ledgr_run_explain(bt, "BBB", "2020-01-01 16:00:00")
+
+Data limitations
+  No economic events were supplied.
+
+  Check whether your price data captures all relevant economic events before
+  interpreting returns.
+
+Further details:
+  summary(bt, what = "completion")
+  summary(bt, what = "valuation") - prices and history policy
+  summary(bt, what = "actions")
+  summary(bt, what = "sizing")
+  ledgr_results(bt, "diagnostics")
+  ledgr_run_info(snapshot, bt$run_id) - fill timing and schedule
+@@ stop-completion
+stop | INCOMPLETE
+
+UTC         From                  Through
+Requested   2020-01-01 16:00:00   2020-01-04 16:00:00
+Valued      2020-01-01 16:00:00   2020-01-02 16:00:00
+
+Last Execution     none recorded
+
+Valuation stopped
+  Time               2020-01-03 16:00:00 UTC
+  Reason             No permissible price available
+  Reason Code        valuation_horizon_exhausted
+  Affected IDs       AAA
+  Affected Exposure  $20.00
+  Exposure Basis     Last accepted close (gross)
+
+Annualized return, volatility and Sharpe ratio withheld.
+
+2 cash refusals (insufficient_cash)
+
+First cash refusal:
+  ledgr_run_explain(bt, "BBB", "2020-01-01 16:00:00")
+
+See ledgr_results(bt, "diagnostics") for details.
+@@ first-frozen
+aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa | DONE
+2020-01-01 16:00:00 to 2020-01-05 16:00:00 UTC
+WARNING: assumption-backed: frozen marks, assumed terminal outcomes; see below.
+Assumption details:
+  Frozen valuation: 1 holding carried at the last close beyond max_sessions = 0
+    for 2 instrument-sessions (exhausted = "freeze", the default).
+  Assumed terminal outcomes: 1.
+    AAA 2020-01-04: default: assumed worthless (frozen_terminal_position =
+    "write_off", the research default).
+
+Performance
+  Opening Cash                 $100.00
+  Initial Equity               $120.00
+  Final Equity                 $100.00
+
+  Total Return                  -16.67%
+  Annualized Return            -100.00%
+  Max Drawdown                  -16.67%
+
+Risk
+  Annualized Volatility         132.29%
+  Sharpe Ratio                   -7.937
+  Risk-Free Rate                  0.00%
+
+Trading
+  Closed Trades                   0
+  Win Rate                  unavailable (no closed trades)
+  Average Trade             unavailable (no closed trades)
+
+Exposure
+  Time in Market                 60.00%
+  Final Invested Exposure         0.00%
+
+Execution
+  Execution Clock: declared_sessions
+  Quantity steps: whole units (default).
+
+Annualization: 252 periods/year (US equity daily, default)
+Economic events modeled. Configured settlement conventions were exercised.
+Price basis split_adjusted (declared).
+
+Warnings
+  Valuation: FROZEN - 1 holding frozen (longest 2 sessions, max 20 or 16.67% of
+  equity)
+
+Further details:
+  summary(bt, what = "completion")
+  summary(bt, what = "valuation") - prices and history policy
+  summary(bt, what = "actions")
+  summary(bt, what = "sizing")
+  ledgr_results(bt, "diagnostics")
+  ledgr_run_info(snapshot, bt$run_id) - fill timing and schedule
+@@ first-done
+result | DONE
+2020-01-01 to 2020-01-03 UTC
+
+Initial Equity       $1,000.00
+Final Equity         $1,001.00
+
+Total Return              0.10%
+Annualized Return        13.42%
+Max Drawdown              0.00%
+Sharpe Ratio             11.22
+
+Closed Trades             0
+
+Data limitations
+  No economic events were supplied.
+  Price adjustments are unknown.
+
+  Check whether your price data captures all relevant economic events before
+  interpreting returns.
+
+Use summary(bt) for metrics and evidence.
+@@ actions-refused-FALSE
+
+Corporate-Action Evidence:
+Economic events unsupported. At least one supplied effect was not represented.
+Price basis: split_adjusted (declared)
+  Setting cash_amount:               gross
+  Identity cash_amount:              ledgr.corporate_action.cash_amount.gross.v001
+  Setting cash_posting:              effective_close
+  Identity cash_posting:             ledgr.corporate_action.cash_posting.effective_close.v001
+  Setting held_terminal_position:    last_permissible
+  Identity held_terminal_position:   ledgr.corporate_action.held_terminal_position.last_permissible.v002
+  Setting unsupported_quantity:      report_only
+  Identity unsupported_quantity:     ledgr.corporate_action.unsupported_quantity.report_only.v002
+  Setting frozen_terminal_position:  write_off
+  Identity frozen_terminal_position: ledgr.corporate_action.frozen_terminal_position.write_off.v001
+  Exercised choices:
+    cash_amount.gross: 1
+    cash_amount.refuse: 0
+    cash_posting.effective_close: 1
+    cash_posting.next_open: 0
+    cash_posting.refuse: 0
+    held_terminal_position.last_permissible: 0
+    held_terminal_position.last_mark: 0
+    held_terminal_position.haircut: 0
+    held_terminal_position.write_off: 0
+    held_terminal_position.refuse: 0
+    unsupported_quantity.report_only: 1
+    unsupported_quantity.refuse: 0
+    frozen_terminal_position.write_off: 0
+    frozen_terminal_position.last_mark: 0
+    frozen_terminal_position.refuse: 0
+  Refusal reasons:
+    basis_unverified: 1 (entitled quantity 2)
+  Sealed refusal reasons:
+    basis_unverified: 2
+  Late arrivals:               0
+  Affected marked exposure:    20
+  Gross cash posted:           1
+  Modeled terminal proceeds:   0
+  Positions disposed:          0
+  Realized model P&L:          0
+  Unsupported facts:           1
+@@ actions-refused-TRUE
+
+Corporate-Action Evidence:
+Economic events unsupported. At least one supplied effect was not represented.
+Price basis: split_adjusted (declared)
+  Setting cash_amount:               refuse
+  Identity cash_amount:              ledgr.corporate_action.cash_amount.refuse.v001
+  Setting cash_posting:              refuse
+  Identity cash_posting:             ledgr.corporate_action.cash_posting.refuse.v001
+  Setting held_terminal_position:    refuse
+  Identity held_terminal_position:   ledgr.corporate_action.held_terminal_position.refuse.v002
+  Setting unsupported_quantity:      refuse
+  Identity unsupported_quantity:     ledgr.corporate_action.unsupported_quantity.refuse.v002
+  Setting frozen_terminal_position:  refuse
+  Identity frozen_terminal_position: ledgr.corporate_action.frozen_terminal_position.refuse.v001
+  Exercised choices:
+    cash_amount.gross: 0
+    cash_amount.refuse: 0
+    cash_posting.effective_close: 0
+    cash_posting.next_open: 0
+    cash_posting.refuse: 0
+    held_terminal_position.last_permissible: 0
+    held_terminal_position.last_mark: 0
+    held_terminal_position.haircut: 0
+    held_terminal_position.write_off: 0
+    held_terminal_position.refuse: 0
+    unsupported_quantity.report_only: 0
+    unsupported_quantity.refuse: 0
+    frozen_terminal_position.write_off: 0
+    frozen_terminal_position.last_mark: 0
+    frozen_terminal_position.refuse: 0
+  Refusal reasons:
+    basis_unverified: 1 (entitled quantity 2)
+  Sealed refusal reasons:
+    basis_unverified: 2
+  Late arrivals:               0
+  Affected marked exposure:    0
+  Gross cash posted:           0
+  Modeled terminal proceeds:   0
+  Positions disposed:          0
+  Realized model P&L:          0
+  Unsupported facts:           1
+@@ actions-settlement
+
+Corporate-Action Evidence:
+Economic events: MODELED - configured settlement conventions were exercised
+Price basis: split_adjusted (declared)
+  Setting cash_amount:               gross
+  Identity cash_amount:              ledgr.corporate_action.cash_amount.gross.v001
+  Setting cash_posting:              effective_close
+  Identity cash_posting:             ledgr.corporate_action.cash_posting.effective_close.v001
+  Setting held_terminal_position:    last_permissible
+  Identity held_terminal_position:   ledgr.corporate_action.held_terminal_position.last_permissible.v002
+  Setting unsupported_quantity:      report_only
+  Identity unsupported_quantity:     ledgr.corporate_action.unsupported_quantity.report_only.v002
+  Setting frozen_terminal_position:  write_off
+  Identity frozen_terminal_position: ledgr.corporate_action.frozen_terminal_position.write_off.v001
+  Exercised choices:
+    cash_amount.gross: 0
+    cash_amount.refuse: 0
+    cash_posting.effective_close: 0
+    cash_posting.next_open: 0
+    cash_posting.refuse: 0
+    held_terminal_position.last_permissible: 1
+    held_terminal_position.last_mark: 0
+    held_terminal_position.haircut: 0
+    held_terminal_position.write_off: 0
+    held_terminal_position.refuse: 0
+    unsupported_quantity.report_only: 0
+    unsupported_quantity.refuse: 0
+    frozen_terminal_position.write_off: 0
+    frozen_terminal_position.last_mark: 0
+    frozen_terminal_position.refuse: 0
+  Terminal outcomes:
+    A 2020-01-03: evidence: last permissible mark, proceeds 20
+  Refusal reasons:
+    none declared: 0
+  Sealed refusal reasons:
+    none declared: 0
+  Late arrivals:               0
+  Affected marked exposure:    20
+  Gross cash posted:           0
+  Modeled terminal proceeds:   20
+  Positions disposed:          1
+  Realized model P&L:          0
+  Unsupported facts:           0
+  Effective-date omitted-value estimates:
+    fact_d05943f700c2275b22869ac3a1109774: modeled=20 contractual=2 difference=-18 successor=0 at 2020-01-03T16:00:00Z
+@@ first-pulse-completion-120
+no-valued-pulse | INCOMPLETE
+
+UTC         From                  Through
+Requested   2020-01-01 16:00:00   2020-01-04 16:00:00
+No portfolio valuation was possible.
+
+Last Execution     none recorded
+
+Valuation stopped
+  Time               2020-01-01 16:00:00 UTC
+  Reason             No permissible price available
+  Reason Code        valuation_horizon_exhausted
+  Affected IDs       AAA
+  Affected Exposure  unknown
+  Exposure Basis     Last accepted close (gross)
+
+Annualized return, volatility and Sharpe ratio withheld.
+
+See ledgr_results(bt, "diagnostics") for details.
+@@ first-pulse-completion-48
+no-valued-pulse | INCOMPLETE
+
+UTC     Requested
+From    2020-01-01 16:00:00
+Through 2020-01-04 16:00:00
+No portfolio valuation was possible.
+
+Last Execution     none recorded
+
+Valuation stopped
+  Time               2020-01-01 16:00:00 UTC
+  Reason             No permissible price
+                     available
+  Reason Code        valuation_horizon_exhausted
+  Affected IDs       AAA
+  Affected Exposure  unknown
+  Exposure Basis     Last accepted close (gross)
+
+Annualized return, volatility and Sharpe ratio
+  withheld.
+
+See ledgr_results(bt, "diagnostics") for
+  details.
+@@ first-pulse-completion-80
+no-valued-pulse | INCOMPLETE
+
+UTC         From                  Through
+Requested   2020-01-01 16:00:00   2020-01-04 16:00:00
+No portfolio valuation was possible.
+
+Last Execution     none recorded
+
+Valuation stopped
+  Time               2020-01-01 16:00:00 UTC
+  Reason             No permissible price available
+  Reason Code        valuation_horizon_exhausted
+  Affected IDs       AAA
+  Affected Exposure  unknown
+  Exposure Basis     Last accepted close (gross)
+
+Annualized return, volatility and Sharpe ratio withheld.
+
+See ledgr_results(bt, "diagnostics") for details.
+@@ first-pulse-summary-120
+no-valued-pulse | INCOMPLETE
+
+Requested    2020-01-01 16:00:00 to 2020-01-04 16:00:00 UTC
+No portfolio valuation was possible.
+
+Valuation stopped on 2020-01-01 16:00:00.
+No permissible price for AAA (valuation_horizon_exhausted).
+
+Performance
+  Opening Cash                 $100.00
+  Initial Equity            unavailable
+  Final Equity              unavailable
+
+  Total Return              unavailable
+  Annualized Return            withheld
+  Max Drawdown              unavailable
+
+Risk
+  Annualized Volatility        withheld
+  Sharpe Ratio                 withheld
+  Risk-Free Rate                  0.00%
+
+Trading
+  Closed Trades                   0
+  Win Rate                  unavailable (no closed trades)
+  Average Trade             unavailable (no closed trades)
+
+Exposure
+  Time in Market            unavailable
+  Final Invested Exposure   unavailable
+
+Execution
+  Execution Clock: declared_sessions
+  Quantity steps: whole units (default).
+
+Annualization: 252 periods/year (US equity daily, default)
+Price basis split_adjusted (declared).
+
+Warnings
+  Annualized metrics withheld because the run is incomplete.
+
+Data limitations
+  No economic events were supplied.
+
+  Check whether your price data captures all relevant economic events before interpreting returns.
+
+Further details:
+  summary(bt, what = "completion")
+  summary(bt, what = "valuation") - prices and history policy
+  summary(bt, what = "actions")
+  summary(bt, what = "sizing")
+  ledgr_results(bt, "diagnostics")
+  ledgr_run_info(snapshot, bt$run_id) - fill timing and schedule
+@@ first-pulse-summary-48
+no-valued-pulse | INCOMPLETE
+
+Requested    2020-01-01 16:00:00 to 2020-01-04
+  16:00:00 UTC
+No portfolio valuation was possible.
+
+Valuation stopped on 2020-01-01 16:00:00.
+No permissible price for AAA
+  (valuation_horizon_exhausted).
+
+Performance
+  Opening Cash                 $100.00
+  Initial Equity            unavailable
+  Final Equity              unavailable
+
+  Total Return              unavailable
+  Annualized Return            withheld
+  Max Drawdown              unavailable
+
+Risk
+  Annualized Volatility        withheld
+  Sharpe Ratio                 withheld
+  Risk-Free Rate                  0.00%
+
+Trading
+  Closed Trades                   0
+  Win Rate                  unavailable (no
+    closed trades)
+  Average Trade             unavailable (no
+    closed trades)
+
+Exposure
+  Time in Market            unavailable
+  Final Invested Exposure   unavailable
+
+Execution
+  Execution Clock: declared_sessions
+  Quantity steps: whole units (default).
+
+Annualization: 252 periods/year (US equity
+  daily, default)
+Price basis split_adjusted (declared).
+
+Warnings
+  Annualized metrics withheld because the run is
+  incomplete.
+
+Data limitations
+  No economic events were supplied.
+
+  Check whether your price data captures all
+  relevant economic events before interpreting
+  returns.
+
+Further details:
+  summary(bt, what = "completion")
+  summary(bt, what = "valuation") - prices and
+    history policy
+  summary(bt, what = "actions")
+  summary(bt, what = "sizing")
+  ledgr_results(bt, "diagnostics")
+  ledgr_run_info(snapshot, bt$run_id) - fill
+    timing and schedule
+@@ first-pulse-summary-80
+no-valued-pulse | INCOMPLETE
+
+Requested    2020-01-01 16:00:00 to 2020-01-04 16:00:00 UTC
+No portfolio valuation was possible.
+
+Valuation stopped on 2020-01-01 16:00:00.
+No permissible price for AAA (valuation_horizon_exhausted).
+
+Performance
+  Opening Cash                 $100.00
+  Initial Equity            unavailable
+  Final Equity              unavailable
+
+  Total Return              unavailable
+  Annualized Return            withheld
+  Max Drawdown              unavailable
+
+Risk
+  Annualized Volatility        withheld
+  Sharpe Ratio                 withheld
+  Risk-Free Rate                  0.00%
+
+Trading
+  Closed Trades                   0
+  Win Rate                  unavailable (no closed trades)
+  Average Trade             unavailable (no closed trades)
+
+Exposure
+  Time in Market            unavailable
+  Final Invested Exposure   unavailable
+
+Execution
+  Execution Clock: declared_sessions
+  Quantity steps: whole units (default).
+
+Annualization: 252 periods/year (US equity daily, default)
+Price basis split_adjusted (declared).
+
+Warnings
+  Annualized metrics withheld because the run is incomplete.
+
+Data limitations
+  No economic events were supplied.
+
+  Check whether your price data captures all relevant economic events before
+  interpreting returns.
+
+Further details:
+  summary(bt, what = "completion")
+  summary(bt, what = "valuation") - prices and history policy
+  summary(bt, what = "actions")
+  summary(bt, what = "sizing")
+  ledgr_results(bt, "diagnostics")
+  ledgr_run_info(snapshot, bt$run_id) - fill timing and schedule
+@@ held-focused-120
+xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx | INCOMPLETE
+
+UTC         From                  Through
+Requested   2020-01-01 16:00:00   2020-01-04 16:00:00
+Valued      2020-01-01 16:00:00   2020-01-02 16:00:00
+
+Last Execution     none recorded
+
+Valuation stopped
+  Time               2020-01-03 16:00:00 UTC
+  Reason             No permissible price available
+  Reason Code        valuation_horizon_exhausted
+  Affected IDs       AAA
+  Affected Exposure  $20.00
+  Exposure Basis     Last accepted close (gross)
+
+Annualized return, volatility and Sharpe ratio withheld.
+
+See ledgr_results(bt, "diagnostics") for details.
+@@ held-focused-48
+xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx... | INCOMPLETE
+Run ID: xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx
+xxxxxxxxxxxxxxxxxxxxxxxx
+
+UTC     Requested           Valued
+From    2020-01-01 16:00:00 2020-01-01 16:00:00
+Through 2020-01-04 16:00:00 2020-01-02 16:00:00
+
+Last Execution     none recorded
+
+Valuation stopped
+  Time               2020-01-03 16:00:00 UTC
+  Reason             No permissible price
+                     available
+  Reason Code        valuation_horizon_exhausted
+  Affected IDs       AAA
+  Affected Exposure  $20.00
+  Exposure Basis     Last accepted close (gross)
+
+Annualized return, volatility and Sharpe ratio
+  withheld.
+
+See ledgr_results(bt, "diagnostics") for
+  details.
+@@ held-focused-80
+xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx | INCOMPLETE
+
+UTC         From                  Through
+Requested   2020-01-01 16:00:00   2020-01-04 16:00:00
+Valued      2020-01-01 16:00:00   2020-01-02 16:00:00
+
+Last Execution     none recorded
+
+Valuation stopped
+  Time               2020-01-03 16:00:00 UTC
+  Reason             No permissible price available
+  Reason Code        valuation_horizon_exhausted
+  Affected IDs       AAA
+  Affected Exposure  $20.00
+  Exposure Basis     Last accepted close (gross)
+
+Annualized return, volatility and Sharpe ratio withheld.
+
+See ledgr_results(bt, "diagnostics") for details.
+@@ sizing-raw
+
+Sizing Evidence:
+  Decision clock:                    accepted decision mark
+  Currency:                          USD
+  Aggregation:                       exposure-weighted across priced sizing rows
+  Evidenced decisions (may overlap): 0
+  Decisions with unavailable intent: 3
+  Sizing intent coverage:             unavailable (raw quantity targets)
+  Decisions with no sizing instruction: 0
+  Rounded-to-zero instructions:      0
+  Coverage (pooled):                 N/A
+  Coverage (minimum decision):       N/A
+  Coverage (last decision):          N/A
+  Final actual invested exposure:    11.88% (final valued pulse)
+  Decision-exposure diagnostics (cross-decision sums; not portfolio exposure or P&L):
+    Requested value:                 NA
+    Post-guard pre-floor value:       NA
+    Rounded value:                   NA
+    Rounding difference:             NA
+@@ valuation-assumed
+
+Valuation Evidence:
+Valuation: CURRENT - every held mark was a current close
+  Universe:                    fixed basket
+  Assumption-backed facts:     sessions (knowledge assumed effective)
+  Stale-mark horizon:          5 sessions (default)
+  Exhausted marks:             freeze
+  Stale instrument-sessions:   0
+  Frozen instrument-sessions:  0
+  Longest freeze:              0 sessions
+  Max frozen value:            0
+  Max frozen weight:           0.00%
+  Frozen at end:               0 holdings, 0 (0.00% of equity)
+  Return if frozen worthless:  not applicable
+
+History Policy:
+  Price carry:                 5 sessions (default)
+  Output carry:                off (default)
+  Segment limit:               4 per fact, at least 16 (default)
+@@ valuation-declared
+
+Valuation Evidence:
+Valuation: CURRENT - every held mark was a current close
+  Universe:                    fixed basket
+  Assumption-backed facts:     sessions (knowledge assumed effective)
+  Stale-mark horizon:          2 sessions (declared)
+  Exhausted marks:             freeze
+  Stale instrument-sessions:   0
+  Frozen instrument-sessions:  0
+  Longest freeze:              0 sessions
+  Max frozen value:            0
+  Max frozen weight:           0.00%
+  Frozen at end:               0 holdings, 0 (0.00% of equity)
+  Return if frozen worthless:  not applicable
+
+History Policy:
+  Price carry:                 5 sessions (default)
+  Output carry:                off (default)
+  Segment limit:               4 per fact, at least 16 (default)
+@@ valuation-fixed
+
+Valuation Evidence:
+Valuation: CURRENT - every held mark was a current close
+  Universe:                    fixed basket (the snapshot's membership facts are not applied)
+  Stale-mark horizon:          5 sessions (default)
+  Exhausted marks:             freeze
+  Stale instrument-sessions:   0
+  Frozen instrument-sessions:  0
+  Longest freeze:              0 sessions
+  Max frozen value:            0
+  Max frozen weight:           0.00%
+  Frozen at end:               0 holdings, 0 (0.00% of equity)
+  Return if frozen worthless:  not applicable
+
+History Policy:
+  Price carry:                 5 sessions (default)
+  Output carry:                off (default)
+  Segment limit:               4 per fact, at least 16 (default)
+@@ valuation-members
+
+Valuation Evidence:
+Valuation: CURRENT - every held mark was a current close
+  Universe:                    membership rule 'U'
+  Stale-mark horizon:          5 sessions (default)
+  Exhausted marks:             freeze
+  Stale instrument-sessions:   0
+  Frozen instrument-sessions:  0
+  Longest freeze:              0 sessions
+  Max frozen value:            0
+  Max frozen weight:           0.00%
+  Frozen at end:               0 holdings, 0 (0.00% of equity)
+  Return if frozen worthless:  not applicable
+
+History Policy:
+  Price carry:                 5 sessions (default)
+  Output carry:                off (default)
+  Segment limit:               4 per fact, at least 16 (default)
+@@ terminal-unheld-economic-disclosure
+Corporate actions supplied. None affected a held instrument.
+@@ terminal-no-actions-economic-disclosure
+No other economic events were supplied.
+@@ end
diff --git a/tests/testthat/helper-data.R b/tests/testthat/helper-data.R
index a4a32df45..c5db8aaac 100644
--- a/tests/testthat/helper-data.R
+++ b/tests/testthat/helper-data.R
@@ -357,3 +357,11 @@ basis_book <- function(geometry, absent_sale_bar = FALSE) {
   list(snapshot = snapshot, opening = ledgr::ledgr_opening(cash = cash, positions = positions,
     cost_basis = positions * 0 + 100))
 }
+
+ws136_display <- function(case) {
+  lines <- readLines(test_path("fixtures", "result-displays", "displays.txt"), encoding = "UTF-8")
+  start <- match(paste("@@", case), lines)
+  stopifnot(!is.na(start))
+  end <- match(TRUE, startsWith(lines[(start + 1L):length(lines)], "@@ "))
+  lines[seq.int(start + 1L, start + end - 1L)]
+}
diff --git a/tests/testthat/test-completion-and-valuation-disclosure.R b/tests/testthat/test-completion-and-valuation-disclosure.R
index 24cfe8cad..d9540bd80 100644
--- a/tests/testthat/test-completion-and-valuation-disclosure.R
+++ b/tests/testthat/test-completion-and-valuation-disclosure.R
@@ -89,15 +89,10 @@ test_that("run info, reopened summaries and comparisons disclose timing conventi
     execution_timing_convention = "dense_bar_timestamp"))
   expect_identical(declared_info[timing], list(execution_timing_version = 2L,
     execution_timing_convention = "availability_open_v2"))
-  summary_lines <- function(snapshot, run_id) {
-    reopened <- ledgr::ledgr_run_open(snapshot, run_id)
-    on.exit(close(reopened), add = TRUE)
-    trimws(utils::capture.output(summary(reopened)))
-  }
-  bar_summary <- summary_lines(bar_snapshot, "result")
+  bar_summary <- capture.output(print(ledgr::ledgr_run_info(bar_snapshot, "result")))
   expect_true(any(grepl("^Fill Timing:\\s+dense_bar_timestamp$", bar_summary)))
-  expect_false(any(startsWith(bar_summary, "Timing Version:")))
-  declared_summary <- summary_lines(declared_snapshot, "declared")
+  expect_true(any(grepl("^Timing Version:\\s+N/A$", bar_summary)))
+  declared_summary <- capture.output(print(ledgr::ledgr_run_info(declared_snapshot, "declared")))
   expect_true(any(grepl("^Fill Timing:\\s+availability_open_v2$", declared_summary)))
   expect_true(any(grepl("^Timing Version:\\s+2$", declared_summary)))
   bar_cmp <- ledgr::ledgr_run_compare(bar_snapshot)
@@ -185,126 +180,12 @@ test_that("both first screens lead with the run status and show each contracted
   on.exit(close(bt), add = TRUE)
   withr::local_options(width = 80L)
   shown <- capture.output(print(summary(bt)))
-  expect_identical(shown, c(
-    "first-screen | INCOMPLETE (valuation_horizon_exhausted)",
-    "Window: 2020-01-01 16:00:00 to 2020-01-02 16:00:00 UTC; requested window differs",
-    "Total Return: 0.00% (achieved prefix)",
-    "Withheld: annualized_return, volatility, sharpe_ratio",
-    "2 cash refusals (insufficient_cash)",
-    "Economic events: NOT SUPPLIED - returns may omit distributions",
-    "",
-    "First cash refusal: ledgr_run_explain(bt, \"BBB\", \"2020-01-01 16:00:00\")",
-    "See ledgr_results(bt, \"diagnostics\").",
-    "",
-    "Achieved-Prefix Metrics (2020-01-01T16:00:00Z to 2020-01-02T16:00:00Z):",
-    "  Total Return (prefix):    0.00%",
-    "  Annualized Return:        withheld (achieved window is shorter than requested)",
-    "  Max Drawdown (prefix):    0.00%",
-    "",
-    "Risk Metrics:",
-    "  Risk-Free Rate:      0.00% annual",
-    "  Annualization:       252 periods/year (US equity daily (default))",
-    "  Volatility (annual): withheld (achieved window is shorter than requested)",
-    "  Sharpe Ratio:        withheld (achieved window is shorter than requested)",
-    "",
-    "Trade Statistics:",
-    "  Closed Trades:       0",
-    "  Win Rate:            N/A (no trades)",
-    "  Avg Trade:           N/A (no trades)",
-    "",
-    "Exposure:",
-    "  Time in Market:      100.00%",
-    "",
-    "Sizing Evidence:",
-    "  Decision clock:                    accepted decision mark",
-    "  Currency:                          USD",
-    "  Aggregation:                       exposure-weighted across priced sizing rows",
-    "  Evidenced decisions (may overlap): 0",
-    "  Decisions with unavailable intent: 2",
-    "  Decisions with no sizing instruction: 0",
-    "  Rounded-to-zero instructions:      0",
-    "  Coverage (pooled):                 N/A",
-    "  Coverage (minimum decision):       N/A",
-    "  Coverage (last decision):          N/A",
-    "  Final actual invested exposure:    28.57% (final valued pulse)",
-    "  Decision-exposure diagnostics (cross-decision sums; not portfolio exposure or P&L):",
-    "    Requested value:                 NA",
-    "    Post-guard pre-floor value:       NA",
-    "    Rounded value:                   NA",
-    "    Rounding difference:             NA",
-    "",
-    "Execution Evidence:",
-    "  Execution Clock:      declared_sessions",
-    "  Fill Timing:         availability_open_v2",
-    "  Timing Version:      2",
-    "  Quantity steps: whole units (default).",
-    "  Steps govern the sizing verbs; raw and risk targets stay literal.",
-    "",
-    "Valuation Evidence:",
-    "Valuation: STOPPED - 1 holding without a permissible mark at 2020-01-03T16:00:00Z (AAA)",
-    "  Universe:                    fixed basket",
-    "  Stale-mark horizon:          0 sessions (declared)",
-    "  Exhausted marks:             refuse",
-    "  Stale instrument-sessions:   0",
-    "  Frozen instrument-sessions:  0",
-    "  Longest freeze:              0 sessions",
-    "  Max frozen value:            0",
-    "  Max frozen weight:           0.00%",
-    "  Frozen at end:               0 holdings, 0 (0.00% of equity)",
-    "  Return if frozen worthless:  not applicable",
-    "",
-    "History Policy:",
-    "  Price carry:                 5 sessions (default)",
-    "  Output carry:                off (default)",
-    "  Segment limit:               4 per fact, at least 16 (default)",
-    "",
-    "Completion Evidence:",
-    "  Status:           INCOMPLETE",
-    "  Requested Window: 2020-01-01T16:00:00Z to 2020-01-04T16:00:00Z",
-    "  Achieved Window:  2020-01-01T16:00:00Z to 2020-01-02T16:00:00Z",
-    "  Last Fully Valued: 2020-01-02T16:00:00Z",
-    "  Last Executed:    unknown",
-    "  Performance:       incomplete",
-    "  Affected IDs:      AAA",
-    "",
-    "Corporate-Action Evidence:",
-    "Price basis: split_adjusted (declared)",
-    "  Full policy record: summary(bt, what = \"actions\")"
-  ))
+  expect_identical(shown, ws136_display("first-summary"))
+  expect_identical(summary(bt)$capital, list(opening_cash = 50, initial_equity = 70, final_equity = 70))
   printed <- capture.output(print(bt))
-  expect_identical(printed, c(
-    "first-screen",
-    "INCOMPLETE (valuation_horizon_exhausted) 2020-01-01 16:00:00 to 2020-01-02",
-    "  16:00:00 UTC",
-    "summary(bt, what = \"completion\")",
-    "2 cash refusals (insufficient_cash)",
-    "",
-    "Opening Cash: $50.00",
-    "Final Equity: $70.00",
-    "Total Return (achieved prefix): 0.00%",
-    "Max Drawdown (achieved prefix): 0.00%",
-    "Closed Trades: 0",
-    "First cash refusal: ledgr_run_explain(bt, \"BBB\", \"2020-01-01 16:00:00\")",
-    "See ledgr_results(bt, \"diagnostics\").",
-    "",
-    "Economic events: NOT SUPPLIED - returns may omit distributions",
-    "Price basis: split_adjusted (declared)",
-    "Valuation: STOPPED - 1 holding without a permissible mark at",
-    "  2020-01-03T16:00:00Z (AAA)",
-    "Point in time: fixed basket; valuation stale-mark horizon 0 sessions (declared)",
-    "History policy: price carry 5 sessions (default); output carry off (default);",
-    "  segment limit 4 per fact, at least 16 (default)",
-    "",
-    "Execution Clock: declared_sessions",
-    "Sizing coverage (pooled): N/A",
-    "Final actual invested exposure: 28.57%",
-    "Sizing intent coverage: unavailable (raw quantity targets)",
-    "Metric Calendar: US equity daily (default) (252 days/year * 1 bars/day = 252",
-    "  bars/year)",
-    "",
-    "Use summary(bt) for metrics and evidence"
-  ))
-  route <- printed[[which(printed == 'summary(bt, what = "completion")')]]
+  expect_identical(printed, ws136_display("first-overview"))
+  route <- sub("^Use (summary.*[)]).*$", "\\1",
+    grep('^Use summary[(]bt, what = "completion"', printed, value = TRUE))
   expect_identical(eval(parse(text = route)), summary(bt, what = "completion"))
   # A frozen holding written off by assumption: the warning keeps one lead
   # line before the return, and its details follow the lead.
@@ -318,158 +199,12 @@ test_that("both first screens lead with the run status and show each contracted
     run_id = long_id)
   on.exit(close(frozen), add = TRUE)
   shown <- capture.output(print(summary(frozen)))
-  expect_identical(shown, c(
-    paste(long_id, "| DONE"),
-    "Window: 2020-01-01 16:00:00 to 2020-01-05 16:00:00 UTC, as requested",
-    "WARNING: assumption-backed: frozen marks, assumed terminal outcomes; see below.",
-    "Total Return: -16.67% (requested window)",
-    "0 cash refusals (insufficient_cash)",
-    "Economic events: MODELED - configured settlement conventions were exercised",
-    "",
-    "Assumption details:",
-    "  Frozen valuation: 1 holding carried at the last close beyond max_sessions = 0 for 2 instrument-sessions (exhausted = \"freeze\", the default).",
-    "  Assumed terminal outcomes: 1.",
-    "    AAA 2020-01-04: default: assumed worthless (frozen_terminal_position = \"write_off\", the research default).",
-    "",
-    "Performance Metrics:",
-    "  Total Return:        -16.67%",
-    "  Annualized Return:   -100.00%",
-    "  Max Drawdown:        -16.67%",
-    "",
-    "Risk Metrics:",
-    "  Risk-Free Rate:      0.00% annual",
-    "  Annualization:       252 periods/year (US equity daily (default))",
-    "  Volatility (annual): 132.29%",
-    "  Sharpe Ratio:        -7.937",
-    "",
-    "Trade Statistics:",
-    "  Closed Trades:       0",
-    "  Win Rate:            N/A (no trades)",
-    "  Avg Trade:           N/A (no trades)",
-    "",
-    "Exposure:",
-    "  Time in Market:      60.00%",
-    "",
-    "Sizing Evidence:",
-    "  Decision clock:                    accepted decision mark",
-    "  Currency:                          USD",
-    "  Aggregation:                       exposure-weighted across priced sizing rows",
-    "  Evidenced decisions (may overlap): 0",
-    "  Decisions with unavailable intent: 5",
-    "  Decisions with no sizing instruction: 0",
-    "  Rounded-to-zero instructions:      0",
-    "  Coverage (pooled):                 N/A",
-    "  Coverage (minimum decision):       N/A",
-    "  Coverage (last decision):          N/A",
-    "  Final actual invested exposure:    0.00% (final valued pulse)",
-    "  Decision-exposure diagnostics (cross-decision sums; not portfolio exposure or P&L):",
-    "    Requested value:                 NA",
-    "    Post-guard pre-floor value:       NA",
-    "    Rounded value:                   NA",
-    "    Rounding difference:             NA",
-    "",
-    "Execution Evidence:",
-    "  Execution Clock:      declared_sessions",
-    "  Fill Timing:         availability_open_v2",
-    "  Timing Version:      2",
-    "  Quantity steps: whole units (default).",
-    "  Steps govern the sizing verbs; raw and risk targets stay literal.",
-    "",
-    "Valuation Evidence:",
-    "Valuation: FROZEN - 1 holding frozen (longest 2 sessions, max 20 or 16.67% of equity)",
-    "  Universe:                    fixed basket",
-    "  Stale-mark horizon:          0 sessions (declared)",
-    "  Exhausted marks:             freeze",
-    "  Stale instrument-sessions:   0",
-    "  Frozen instrument-sessions:  2",
-    "  Longest freeze:              2 sessions",
-    "  Max frozen value:            20",
-    "  Max frozen weight:           16.67%",
-    "  Frozen at end:               0 holdings, 0 (0.00% of equity)",
-    "  Return if frozen worthless:  not applicable",
-    "",
-    "History Policy:",
-    "  Price carry:                 5 sessions (default)",
-    "  Output carry:                off (default)",
-    "  Segment limit:               4 per fact, at least 16 (default)",
-    "",
-    "Completion Evidence:",
-    "  Status:           DONE",
-    "  Requested Window: 2020-01-01T16:00:00Z to 2020-01-05T16:00:00Z",
-    "  Achieved Window:  2020-01-01T16:00:00Z to 2020-01-05T16:00:00Z",
-    "  Last Fully Valued: 2020-01-05T16:00:00Z",
-    "  Last Executed:    unknown",
-    "  Performance:       complete",
-    "  Affected IDs:      none recorded",
-    "",
-    "Corporate-Action Evidence:",
-    "Price basis: split_adjusted (declared)",
-    "  Setting cash_amount:               gross",
-    "  Identity cash_amount:              ledgr.corporate_action.cash_amount.gross.v001",
-    "  Setting cash_posting:              effective_close",
-    "  Identity cash_posting:             ledgr.corporate_action.cash_posting.effective_close.v001",
-    "  Setting held_terminal_position:    last_permissible",
-    "  Identity held_terminal_position:   ledgr.corporate_action.held_terminal_position.last_permissible.v002",
-    "  Setting unsupported_quantity:      report_only",
-    "  Identity unsupported_quantity:     ledgr.corporate_action.unsupported_quantity.report_only.v002",
-    "  Setting frozen_terminal_position:  write_off",
-    "  Identity frozen_terminal_position: ledgr.corporate_action.frozen_terminal_position.write_off.v001",
-    "  Exercised choices:",
-    "    cash_amount.gross: 0",
-    "    cash_amount.refuse: 0",
-    "    cash_posting.effective_close: 0",
-    "    cash_posting.next_open: 0",
-    "    cash_posting.refuse: 0",
-    "    held_terminal_position.last_permissible: 0",
-    "    held_terminal_position.last_mark: 0",
-    "    held_terminal_position.haircut: 0",
-    "    held_terminal_position.write_off: 0",
-    "    held_terminal_position.refuse: 0",
-    "    unsupported_quantity.report_only: 0",
-    "    unsupported_quantity.refuse: 0",
-    "    frozen_terminal_position.write_off: 1",
-    "    frozen_terminal_position.last_mark: 0",
-    "    frozen_terminal_position.refuse: 0",
-    "  Terminal outcomes:",
-    "    AAA 2020-01-04: default: assumed worthless, proceeds 0 (label bankruptcy)",
-    "  Refusal reasons:",
-    "    none declared: 0",
-    "  Sealed refusal reasons:",
-    "    none declared: 0",
-    "  Late arrivals:               0",
-    "  Affected marked exposure:    0",
-    "  Gross cash posted:           0",
-    "  Modeled terminal proceeds:   0",
-    "  Positions disposed:          1",
-    "  Realized model P&L:          -20",
-    "  Unsupported facts:           0"
-  ))
+  expect_identical(shown, ws136_display("first-frozen"))
   # print(bt) states every status, DONE included, and puts the economic-event
   # headline above the sizing, schedule and calendar lines.
   done <- result_backtest(list(AAA = c(10, 11, 12)), function(ctx, params) c(AAA = 1))
   printed <- capture.output(print(done))
-  expect_identical(printed, c(
-    "result | DONE 2020-01-01 to 2020-01-03 UTC",
-    "0 cash refusals (insufficient_cash)",
-    "",
-    "Opening Cash: $1,000.00",
-    "Final Equity: $1,001.00",
-    "Total Return: 0.10%",
-    "Max Drawdown: 0.00%",
-    "Closed Trades: 0",
-    "",
-    "Economic events: NOT SUPPLIED - returns may omit distributions",
-    "Price basis: UNDECLARED - distribution double counting cannot be ruled out",
-    "",
-    "Execution Clock: bar_native",
-    "Sizing coverage (pooled): N/A",
-    "Final actual invested exposure: 1.20%",
-    "Sizing intent coverage: unavailable (raw quantity targets)",
-    "Metric Calendar: US equity daily (default) (252 days/year * 1 bars/day = 252",
-    "  bars/year)",
-    "",
-    "Use summary(bt) for metrics and evidence"
-  ))
+  expect_identical(printed, ws136_display("first-done"))
 })

 test_that("the overview keeps the valued period, stop and cash evidence in their own entries", {
@@ -501,255 +236,34 @@ test_that("the overview keeps the valued period, stop and cash evidence in their
   time <- format(first$decision_ts_utc, "%Y-%m-%d %H:%M:%S", tz = "UTC")
   entry <- sprintf('First cash refusal: ledgr_run_explain(bt, %s "%s")', argument, time)

+  expect_identical(completion$achieved_end_utc, as.POSIXct("2020-01-02 16:00:00", tz = "UTC"))
+  expect_identical(completion$last_fully_valued_ts_utc, completion$achieved_end_utc)
+  objects <- list(bt, overview, completion)
   for (width in c(48L, 80L, 120L)) {
     withr::with_options(list(width = width), {
-      expected_overview <- c(
-        switch(as.character(width),
-          "48" = c(
-            substr(run_id, 1L, 48L),
-            substr(run_id, 49L, 64L),
-            "INCOMPLETE (valuation_horizon_exhausted)",
-            "  2020-01-01 16:00:00 to 2020-01-02 16:00:00 UTC"
-          ),
-          "80" = c(
-            run_id,
-            "INCOMPLETE (valuation_horizon_exhausted) 2020-01-01 16:00:00 to 2020-01-02",
-            "  16:00:00 UTC"
-          ),
-          "120" = c(
-            run_id,
-            "INCOMPLETE (valuation_horizon_exhausted) 2020-01-01 16:00:00 to 2020-01-02 16:00:00 UTC"
-          )
-        ),
-        "summary(bt, what = \"completion\")",
-        "2 cash refusals (insufficient_cash)",
-        "",
-        "Opening Cash: $10,000.00",
-        "Final Equity: $10,020.00",
-        "Total Return (achieved prefix): 0.00%",
-        "Max Drawdown (achieved prefix): 0.00%",
-        "Closed Trades: 0",
-        if (width == 120L) {
-          paste("First cash refusal: ledgr_run_explain(bt,", argument)
-        } else {
-          c(
-            "First cash refusal: ledgr_run_explain(bt,",
-            paste0("  ", argument)
-          )
-        },
-        sprintf('  "%s")', time),
-        "See ledgr_results(bt, \"diagnostics\").",
-        "",
-        if (width == 48L) {
-          c(
-            "Economic events: NOT SUPPLIED - returns may omit",
-            "  distributions"
-          )
-        } else {
-          "Economic events: NOT SUPPLIED - returns may omit distributions"
-        },
-        "Price basis: split_adjusted (declared)",
-        switch(as.character(width),
-          "48" = c(
-            "Valuation: STOPPED - 1 holding without a",
-            "  permissible mark at 2020-01-03T16:00:00Z (AAA)",
-            "Point in time: fixed basket; valuation",
-            "  stale-mark horizon 0 sessions (declared)",
-            "History policy: price carry 5 sessions",
-            "  (default); output carry off (default); segment",
-            "  limit 4 per fact, at least 16 (default)"
-          ),
-          "80" = c(
-            "Valuation: STOPPED - 1 holding without a permissible mark at",
-            "  2020-01-03T16:00:00Z (AAA)",
-            "Point in time: fixed basket; valuation stale-mark horizon 0 sessions (declared)",
-            "History policy: price carry 5 sessions (default); output carry off (default);",
-            "  segment limit 4 per fact, at least 16 (default)"
-          ),
-          "120" = c(
-            "Valuation: STOPPED - 1 holding without a permissible mark at 2020-01-03T16:00:00Z (AAA)",
-            "Point in time: fixed basket; valuation stale-mark horizon 0 sessions (declared)",
-            "History policy: price carry 5 sessions (default); output carry off (default); segment limit 4 per fact, at least 16",
-            "  (default)"
-          )
-        ),
-        "",
-        "Execution Clock: declared_sessions",
-        "Sizing coverage (pooled): N/A",
-        "Final actual invested exposure: 0.20%",
-        switch(as.character(width),
-          "48" = c(
-            "Sizing intent coverage: unavailable (raw",
-            "  quantity targets)",
-            "Metric Calendar: US equity daily (default) (252",
-            "  days/year * 1 bars/day = 252 bars/year)"
-          ),
-          "80" = c(
-            "Sizing intent coverage: unavailable (raw quantity targets)",
-            "Metric Calendar: US equity daily (default) (252 days/year * 1 bars/day = 252",
-            "  bars/year)"
-          ),
-          "120" = c(
-            "Sizing intent coverage: unavailable (raw quantity targets)",
-            "Metric Calendar: US equity daily (default) (252 days/year * 1 bars/day = 252 bars/year)"
-          )
-        ),
-        "",
-        "Use summary(bt) for metrics and evidence"
-      )
-      expected_summary <- c(
-        paste0(substr(run_id, 1L, 34L), "... | INCOMPLETE (valuation_horizon_exhausted)"),
-        "Window: 2020-01-01 16:00:00 to 2020-01-02 16:00:00 UTC; requested window differs",
-        "Total Return: 0.00% (achieved prefix)",
-        "Withheld: annualized_return, volatility, sharpe_ratio",
-        "2 cash refusals (insufficient_cash)",
-        "Economic events: NOT SUPPLIED - returns may omit distributions",
-        "",
-        if (width == 120L) {
-          paste("First cash refusal: ledgr_run_explain(bt,", argument)
-        } else {
-          c(
-            "First cash refusal: ledgr_run_explain(bt,",
-            paste0("  ", argument)
-          )
-        },
-        sprintf('  "%s")', time),
-        "See ledgr_results(bt, \"diagnostics\").",
-        paste("Run ID:", run_id),
-        "",
-        "Achieved-Prefix Metrics (2020-01-01T16:00:00Z to 2020-01-02T16:00:00Z):",
-        "  Total Return (prefix):    0.00%",
-        "  Annualized Return:        withheld (achieved window is shorter than requested)",
-        "  Max Drawdown (prefix):    0.00%",
-        "",
-        "Risk Metrics:",
-        "  Risk-Free Rate:      0.00% annual",
-        "  Annualization:       252 periods/year (US equity daily (default))",
-        "  Volatility (annual): withheld (achieved window is shorter than requested)",
-        "  Sharpe Ratio:        withheld (achieved window is shorter than requested)",
-        "",
-        "Trade Statistics:",
-        "  Closed Trades:       0",
-        "  Win Rate:            N/A (no trades)",
-        "  Avg Trade:           N/A (no trades)",
-        "",
-        "Exposure:",
-        "  Time in Market:      100.00%",
-        "",
-        "Sizing Evidence:",
-        "  Decision clock:                    accepted decision mark",
-        "  Currency:                          USD",
-        "  Aggregation:                       exposure-weighted across priced sizing rows",
-        "  Evidenced decisions (may overlap): 0",
-        "  Decisions with unavailable intent: 2",
-        "  Decisions with no sizing instruction: 0",
-        "  Rounded-to-zero instructions:      0",
-        "  Coverage (pooled):                 N/A",
-        "  Coverage (minimum decision):       N/A",
-        "  Coverage (last decision):          N/A",
-        "  Final actual invested exposure:    0.20% (final valued pulse)",
-        "  Decision-exposure diagnostics (cross-decision sums; not portfolio exposure or P&L):",
-        "    Requested value:                 NA",
-        "    Post-guard pre-floor value:       NA",
-        "    Rounded value:                   NA",
-        "    Rounding difference:             NA",
-        "",
-        "Execution Evidence:",
-        "  Execution Clock:      declared_sessions",
-        "  Fill Timing:         availability_open_v2",
-        "  Timing Version:      2",
-        "  Quantity steps: whole units (default).",
-        "  Steps govern the sizing verbs; raw and risk targets stay literal.",
-        "",
-        "Valuation Evidence:",
-        "Valuation: STOPPED - 1 holding without a permissible mark at 2020-01-03T16:00:00Z (AAA)",
-        "  Universe:                    fixed basket",
-        "  Stale-mark horizon:          0 sessions (declared)",
-        "  Exhausted marks:             refuse",
-        "  Stale instrument-sessions:   0",
-        "  Frozen instrument-sessions:  0",
-        "  Longest freeze:              0 sessions",
-        "  Max frozen value:            0",
-        "  Max frozen weight:           0.00%",
-        "  Frozen at end:               0 holdings, 0 (0.00% of equity)",
-        "  Return if frozen worthless:  not applicable",
-        "",
-        "History Policy:",
-        "  Price carry:                 5 sessions (default)",
-        "  Output carry:                off (default)",
-        "  Segment limit:               4 per fact, at least 16 (default)",
-        "",
-        "Completion Evidence:",
-        "  Status:           INCOMPLETE",
-        "  Requested Window: 2020-01-01T16:00:00Z to 2020-01-04T16:00:00Z",
-        "  Achieved Window:  2020-01-01T16:00:00Z to 2020-01-02T16:00:00Z",
-        "  Last Fully Valued: 2020-01-02T16:00:00Z",
-        "  Last Executed:    unknown",
-        "  Performance:       incomplete",
-        "  Affected IDs:      AAA",
-        "",
-        "Corporate-Action Evidence:",
-        "Price basis: split_adjusted (declared)",
-        "  Full policy record: summary(bt, what = \"actions\")"
-      )
-      expected_completion <- c(
-        "INCOMPLETE | Performance: incomplete",
-        "2 cash refusals (insufficient_cash)",
-        "",
-        if (width == 48L) {
-          c(
-            "UTC     Requested           Achieved",
-            "From    2020-01-01 16:00:00 2020-01-01 16:00:00",
-            "Through 2020-01-04 16:00:00 2020-01-02 16:00:00"
-          )
-        } else {
-          c(
-            "UTC       From                Through",
-            "Requested 2020-01-01 16:00:00 2020-01-04 16:00:00",
-            "Achieved  2020-01-01 16:00:00 2020-01-02 16:00:00"
-          )
-        },
-        "Last Fully Valued: 2020-01-02 16:00:00",
-        "Last Executed:     unknown",
-        "",
-        "Stop Reason:       valuation_horizon_exhausted",
-        "Affected IDs:      AAA",
-        "Affected Exposure: 20",
-        "Exposure Basis:    last_accepted_close_gross",
-        if (width == 120L) {
-          paste("First cash refusal: ledgr_run_explain(bt,", argument)
-        } else {
-          c(
-            "First cash refusal: ledgr_run_explain(bt,",
-            paste0("  ", argument)
-          )
-        },
-        sprintf('  "%s")', time),
-        "See ledgr_results(bt, \"diagnostics\")."
-      )
-      expected_output <- list(expected_overview, expected_summary, expected_completion)
-      objects <- list(bt, overview, completion)
+      expected_output <- lapply(paste0("quoted-", c("overview", "summary", "completion"), "-", width),
+        ws136_display)
       for (i in seq_along(objects)) {
         object <- objects[[i]]
         shown <- capture.output(display <- withVisible(print(object)))
         expect_identical(display, list(value = object, visible = FALSE))
         expect_identical(class(display$value), class(object))
         expect_identical(shown, expected_output[[i]])
-        at <- grep("^First cash refusal:", shown)
-        route <- which(shown == 'See ledgr_results(bt, "diagnostics").')
-        call_lines <- shown[seq.int(at, route - 1L)]
-        expect_identical(paste(trimws(call_lines), collapse = " "), entry)
+        start <- which(shown == "First cash refusal:") + 1L
+        finish <- start - 1L + match(TRUE, endsWith(shown[start:length(shown)], ")"))
+        call_lines <- shown[start:finish]
+        expect_identical(paste(c("First cash refusal:", trimws(call_lines)), collapse = " "), entry)
         # An indivisible quoted instrument argument may exceed the console width.
         over_width <- call_lines[nchar(call_lines, type = "width") > width]
-        allowed <- if (nchar(argument, type = "width") > width) paste0("  ", argument) else character()
+        allowed <- if (nchar(argument, type = "width") + 4L > width) paste0("    ", argument) else character()
         expect_true(all(over_width %in% allowed))
-        call <- sub("^First cash refusal: ", "", paste(call_lines, collapse = "\n"))
-        expect_identical(eval(parse(text = call)), expected)
+        expect_identical(eval(parse(text = call_lines)), expected)
       }

       shown <- capture.output(print(bt))
-      route <- which(shown == 'summary(bt, what = "completion")')
-      expect_identical(eval(parse(text = shown[[route]])), completion)
+      route <- sub("^Use (summary.*[)]).*$", "\\1",
+        grep('^Use summary[(]bt, what = "completion"', shown, value = TRUE))
+      expect_identical(eval(parse(text = route)), completion)
       long <- shown[nchar(shown, type = "width") > width]
       expect_true(all(trimws(long) == paste0(encodeString(id, quote = '"'), ",")))
     })
@@ -762,9 +276,10 @@ test_that("status formatting uses the equity bounds even when completion gives o
   completion <- list(completion_evidence_available = TRUE, completion_status = "INCOMPLETE",
     stop_reason = "recorded_stop", achieved_start_utc = time[3L], achieved_end_utc = time[4L],
     requested_start_utc = time[5L], requested_end_utc = time[6L])
-  line <- ledgr:::ledgr_backtest_overview_header("bounds", headline, completion, 120L)
-  expect_identical(line,
-    "bounds | INCOMPLETE (recorded_stop) 2020-01-01 09:30:07 to 2020-01-02 09:30:07 UTC")
+  expect_identical(ledgr:::ledgr_result_window(completion, headline$start_ts_utc, headline$end_ts_utc, 120L),
+    c("", "Requested    2020-01-05 09:30:07 to 2020-01-06 09:30:07 UTC",
+      "Valued       2020-01-01 09:30:07 to 2020-01-02 09:30:07 UTC"))
+  expect_identical(ledgr:::ledgr_result_stop(completion, ""), list(heading = "Run stopped", sentence = "The run stopped before completion"))
 })

 test_that("a clean overview shows DONE and zero cash refusals without routes", {
@@ -773,17 +288,18 @@ test_that("a clean overview shows DONE and zero cash refusals without routes", {
     withr::with_options(list(width = width), {
       shown <- capture.output(display <- withVisible(print(bt)))
       expect_identical(display, list(value = bt, visible = FALSE))
-      expect_identical(shown[[1L]], "result | DONE 2020-01-01 to 2020-01-03 UTC")
-      expect_identical(shown[[2L]], "0 cash refusals (insufficient_cash)")
+      expect_identical(shown[1:2], c("result | DONE", "2020-01-01 to 2020-01-03 UTC"))
+      expect_length(grep("cash refusals", shown, fixed = TRUE), 0L)
       expect_false(any(grepl('WARNING:|summary\\(bt, what =|ledgr_run_explain\\(|ledgr_results\\(bt,|History policy:', shown)))
       for (object in list(summary(bt), summary(bt, what = "completion"))) {
         output <- capture.output(display <- withVisible(print(object)))
         expect_identical(display, list(value = object, visible = FALSE))
-        expect_identical(grep("cash refusals (insufficient_cash)", output, fixed = TRUE, value = TRUE),
-                         "0 cash refusals (insufficient_cash)")
-        expect_false(any(grepl("WARNING:|ledgr_(run_explain|results)\\(", output)))
+        expect_length(grep("cash refusals (insufficient_cash)", output, fixed = TRUE), 0L)
+        expect_false(any(grepl("WARNING:|ledgr_run_explain", output)))
         if (inherits(object, "ledgr_run_completion")) {
-          expect_match(grep("^Exposure Basis:", output, value = TRUE), "not applicable$")
+          expect_false(any(grepl("^  (Reason|Affected Exposure|Exposure Basis) ", output)))
+        } else {
+          expect_false(any(startsWith(output, 'See ledgr_results(bt, "diagnostics")')))
         }
       }
     })
@@ -803,117 +319,28 @@ test_that("a summary lead keeps the stop, compact window, return basis and withh
   co <- summary(bt, what = "completion")
   expect_identical(co$achieved_start_utc, co$requested_start_utc)
   expect_lt(as.numeric(co$achieved_end_utc), as.numeric(co$requested_end_utc))
-  expect_false(is.na(co$last_fully_valued_ts_utc))
+  expect_identical(co$achieved_end_utc, as.POSIXct("2020-01-02 16:00:00", tz = "UTC"))
+  expect_identical(co$last_fully_valued_ts_utc, co$achieved_end_utc)
   expect_true(is.na(co$last_executed_ts_utc))
-
-  expected_summary <- c(
-    paste0(substr(id, 1L, 34L), "... | INCOMPLETE (valuation_horizon_exhausted)"),
-    "Window: 2020-01-01 16:00:00 to 2020-01-02 16:00:00 UTC; requested window differs",
-    "Total Return: 0.00% (achieved prefix)",
-    "Withheld: annualized_return, volatility, sharpe_ratio",
-    "0 cash refusals (insufficient_cash)",
-    "Economic events: NOT SUPPLIED - returns may omit distributions",
-    "",
-    paste("Run ID:", id),
-    "",
-    "Achieved-Prefix Metrics (2020-01-01T16:00:00Z to 2020-01-02T16:00:00Z):",
-    "  Total Return (prefix):    0.00%",
-    "  Annualized Return:        withheld (achieved window is shorter than requested)",
-    "  Max Drawdown (prefix):    0.00%",
-    "",
-    "Risk Metrics:",
-    "  Risk-Free Rate:      0.00% annual",
-    "  Annualization:       252 periods/year (US equity daily (default))",
-    "  Volatility (annual): withheld (achieved window is shorter than requested)",
-    "  Sharpe Ratio:        withheld (achieved window is shorter than requested)",
-    "",
-    "Trade Statistics:",
-    "  Closed Trades:       0",
-    "  Win Rate:            N/A (no trades)",
-    "  Avg Trade:           N/A (no trades)",
-    "",
-    "Exposure:",
-    "  Time in Market:      100.00%",
-    "",
-    "Sizing Evidence:",
-    "  Decision clock:                    accepted decision mark",
-    "  Currency:                          USD",
-    "  Aggregation:                       exposure-weighted across priced sizing rows",
-    "  Evidenced decisions (may overlap): 0",
-    "  Decisions with unavailable intent: 2",
-    "  Decisions with no sizing instruction: 0",
-    "  Rounded-to-zero instructions:      0",
-    "  Coverage (pooled):                 N/A",
-    "  Coverage (minimum decision):       N/A",
-    "  Coverage (last decision):          N/A",
-    "  Final actual invested exposure:    16.67% (final valued pulse)",
-    "  Decision-exposure diagnostics (cross-decision sums; not portfolio exposure or P&L):",
-    "    Requested value:                 NA",
-    "    Post-guard pre-floor value:       NA",
-    "    Rounded value:                   NA",
-    "    Rounding difference:             NA",
-    "",
-    "Execution Evidence:",
-    "  Execution Clock:      declared_sessions",
-    "  Fill Timing:         availability_open_v2",
-    "  Timing Version:      2",
-    "  Quantity steps: whole units (default).",
-    "  Steps govern the sizing verbs; raw and risk targets stay literal.",
-    "",
-    "Valuation Evidence:",
-    "Valuation: STOPPED - 1 holding without a permissible mark at 2020-01-03T16:00:00Z (AAA)",
-    "  Universe:                    fixed basket",
-    "  Stale-mark horizon:          0 sessions (declared)",
-    "  Exhausted marks:             refuse",
-    "  Stale instrument-sessions:   0",
-    "  Frozen instrument-sessions:  0",
-    "  Longest freeze:              0 sessions",
-    "  Max frozen value:            0",
-    "  Max frozen weight:           0.00%",
-    "  Frozen at end:               0 holdings, 0 (0.00% of equity)",
-    "  Return if frozen worthless:  not applicable",
-    "",
-    "History Policy:",
-    "  Price carry:                 5 sessions (default)",
-    "  Output carry:                off (default)",
-    "  Segment limit:               4 per fact, at least 16 (default)",
-    "",
-    "Completion Evidence:",
-    "  Status:           INCOMPLETE",
-    "  Requested Window: 2020-01-01T16:00:00Z to 2020-01-04T16:00:00Z",
-    "  Achieved Window:  2020-01-01T16:00:00Z to 2020-01-02T16:00:00Z",
-    "  Last Fully Valued: 2020-01-02T16:00:00Z",
-    "  Last Executed:    unknown",
-    "  Performance:       incomplete",
-    "  Affected IDs:      AAA",
-    "",
-    "Corporate-Action Evidence:",
-    "Price basis: split_adjusted (declared)",
-    "  Full policy record: summary(bt, what = \"actions\")"
-  )
-
   for (width in c(48L, 80L, 120L)) {
     withr::with_options(list(width = width), {
       shown <- capture.output(display <- withVisible(print(overview)))
       expect_identical(display, list(value = overview, visible = FALSE))
-      expect_identical(shown, expected_summary)
-      end <- which(startsWith(shown, "Economic events:"))
-      lead <- shown[seq_len(end)]
-      expect_lte(length(lead), 8L)
-      expect_true(all(nzchar(lead)))
-      expect_lte(max(nchar(lead)), 80L)
-      evidence <- shown[seq.int(which(shown == "Completion Evidence:"), length(shown))]
-      for (key in c("requested", "achieved")) {
-        bounds <- c(co[[paste0(key, "_start_utc")]], co[[paste0(key, "_end_utc")]])
-        expected <- paste(format(bounds, "%Y-%m-%dT%H:%M:%SZ", tz = "UTC"), collapse = " to ")
-        label <- paste0(tools::toTitleCase(key), " Window:")
-        expect_identical(trimws(sub(paste0(".*", label), "", grep(label, evidence, value = TRUE, fixed = TRUE))),
-                         expected)
+      expect_identical(shown, ws136_display(paste0("held-summary-", width)))
+      for (lines in list(shown, capture.output(print(bt)))) {
+        joined <- paste(trimws(lines), collapse = " ")
+        for (window in c("requested", "achieved")) {
+          endpoints <- c(co[[paste0(window, "_start_utc")]], co[[paste0(window, "_end_utc")]])
+          label <- if (window == "requested") "Requested" else "Valued"
+          bounds <- paste(format(endpoints, "%Y-%m-%d %H:%M:%S", tz = "UTC"), collapse = " to ")
+          expect_match(gsub(" +", " ", joined), paste(label, bounds, "UTC"), fixed = TRUE)
+        }
       }
-
       focused <- capture.output(display <- withVisible(print(co)))
+      expect_identical(focused, ws136_display(paste0("held-focused-", width)))
       expect_identical(display, list(value = co, visible = FALSE))
-      expect_identical(focused[1:2], c("INCOMPLETE | Performance: incomplete", "0 cash refusals (insufficient_cash)"))
+      expect_identical(focused[1L], shown[1L])
+      expect_identical(co$run_id, bt$run_id)
       stamp <- function(field) format(co[[field]], "%Y-%m-%d %H:%M:%S", tz = "UTC")
       if (width == 48L) {
         for (pair in c("start", "end")) {
@@ -924,29 +351,78 @@ test_that("a summary lead keeps the stop, compact window, return basis and withh
         }
       } else {
         for (window in c("requested", "achieved")) {
-          label <- tools::toTitleCase(window)
+          label <- if (window == "achieved") "Valued" else "Requested"
           fields <- paste0(window, c("_start_utc", "_end_utc"))
           expect_identical(sub(paste0("^", label, " +"), "", grep(paste0("^", label, " "), focused, value = TRUE)),
-                           paste(vapply(fields, stamp, ""), collapse = " "))
+                           paste(vapply(fields, stamp, ""), collapse = "   "))
         }
       }
-      expect_match(grep("^Last Fully Valued:", focused, value = TRUE), stamp("last_fully_valued_ts_utc"), fixed = TRUE)
-      expect_match(grep("^Last Executed:", focused, value = TRUE), "unknown$")
-      expect_match(grep("^Stop Reason:", focused, value = TRUE), "valuation_horizon_exhausted$")
-      expect_match(grep("^Affected IDs:", focused, value = TRUE), "AAA$")
-      expect_match(grep("^Exposure Basis:", focused, value = TRUE), "last_accepted_close_gross$")
+      expect_length(grep("^Last Fully Valued ", focused), 0L)
+      expect_identical(grep("^Last Execution ", focused, value = TRUE), "Last Execution     none recorded")
+      reason <- grep("^  Reason +No permissible", focused)
+      expected_reason <- if (width == 48L) {
+        c("  Reason             No permissible price", "                     available")
+      } else "  Reason             No permissible price available"
+      expect_identical(focused[reason + seq_along(expected_reason) - 1L], expected_reason)
+      expect_identical(grep("^  Reason Code ", focused, value = TRUE), "  Reason Code        valuation_horizon_exhausted")
+      expect_match(grep("^  Affected IDs", focused, value = TRUE), "AAA$")
+      basis <- grep("^  Exposure Basis", focused)
+      expect_match(paste(trimws(focused[basis:(basis + 1L)]), collapse = " "), "Last accepted close (gross)", fixed = TRUE)
       expect_lte(max(nchar(focused, type = "width")), width)
-      expect_false(any(grepl("ledgr_(run_explain|results)\\(", focused)))
+      expect_false(any(grepl("ledgr_run_explain", focused, fixed = TRUE)))
     })
   }

+  reasons <- rbind(
+    c("valuation_horizon_exhausted", "No permissible price for AAA", "No permissible price available"),
+    c("terminal_mark_unavailable", "The price needed to settle AAA was unavailable",
+      "The price needed for settlement was unavailable"),
+    c("terminal_settlement_unsupported", "No supported settlement applied to AAA",
+      "No supported settlement applied"),
+    c("corporate_action_cash_refused", "The corporate-action policy blocked a cash settlement for AAA",
+      "The corporate-action policy blocked a cash settlement"),
+    c("corporate_action_quantity_refused", "The corporate-action policy blocked an action on AAA",
+      "The corporate-action policy blocked an action"),
+    c("risk_mark_unavailable", "Risk checks found no permitted price for a new or larger position in AAA",
+      "Risk checks found no permitted price for a new or larger position"),
+    c("affordability_reconciliation_failed", rep("Recorded cash differed from the expected balance by more than allowed", 2L)),
+    c("future_code", rep("The run stopped before completion", 2L)),
+    c(NA_character_, NA_character_, "not recorded"))
+  for (i in seq_len(nrow(reasons))) {
+    probe <- co
+    probe$stop_reason <- reasons[i, 1L]
+    probe$affected_instrument_ids <- character()
+    probe$affected_exposure <- NA_real_
+    probe$affected_exposure_basis <- NA_character_
+    probe$affected_exposure_ts_utc[] <- NA
+    expect_identical(ledgr:::ledgr_result_stop(probe, "AAA")$sentence,
+      if (is.na(probe$stop_reason)) NULL else reasons[i, 2L])
+    for (width in c(48L, 80L, 120L)) {
+      lines <- withr::with_options(list(width = width), capture.output(print(probe)))
+      reason <- which(grepl("^  Reason( +|$)", lines))[1L]
+      code <- which(grepl("^  Reason Code( +|$)", lines))
+      ids <- grep("^  Affected IDs", lines)
+      joined <- function(from, to, label) {
+        trimws(sub(label, "", paste(trimws(lines[from:to]), collapse = " "), fixed = TRUE))
+      }
+      expect_identical(joined(reason, code - 1L, "Reason"), reasons[i, 3L])
+      expect_match(lines[reason], "^  Reason {13}[^ ]")
+      if (code > reason + 1L) {
+        expect_true(all(grepl("^ {21}[^ ]", lines[seq.int(reason + 1L, code - 1L)])))
+      }
+      expect_identical(joined(code, ids - 1L, "Reason Code"),
+        if (is.na(probe$stop_reason)) "not recorded" else probe$stop_reason)
+      expect_lte(max(nchar(lines[reason:(ids - 1L)], type = "width")), width)
+    }
+  }
+
   zero <- co
   zero$affected_exposure <- 0
   unknown <- co
   unknown$affected_exposure <- NA_real_
-  for (case in list(list(zero, "0"), list(unknown, "unknown"))) {
+  for (case in list(list(zero, "$0.00"), list(unknown, "unknown"))) {
     shown <- capture.output(print(case[[1L]]))
-    expect_identical(sub("^Affected Exposure: +", "", grep("^Affected Exposure:", shown, value = TRUE)), case[[2L]])
+    expect_identical(sub("^  Affected Exposure +", "", grep("^  Affected Exposure", shown, value = TRUE)), case[[2L]])
   }

 })
@@ -971,10 +447,10 @@ test_that("focused completion wraps affected IDs without losing them", {

     for (width in c(48L, 80L, 120L)) {
       shown <- withr::with_options(list(width = width), capture.output(print(completion)))
-      at <- grep("^Affected IDs:", shown)
-      end <- grep("^Affected Exposure:", shown)
+      at <- grep("^  Affected IDs", shown)
+      end <- grep("^  Affected Exposure", shown)
       entry <- shown[seq.int(at, end - 1L)]
-      entry[[1L]] <- sub("^Affected IDs:", "", entry[[1L]])
+      entry[[1L]] <- sub("^  Affected IDs", "", entry[[1L]])
       recovered <- strsplit(paste0(sub("^ +", "", entry), collapse = ""), ", *")[[1L]]
       expect_identical(recovered, completion$affected_instrument_ids)
       expect_lte(max(nchar(shown, type = "width")), width)
@@ -997,29 +473,34 @@ test_that("the warning names both assumptions before the return and keeps declar
   for (width in c(48L, 80L, 120L)) {
     withr::with_options(list(width = width), {
       printed <- capture.output(print(bt))
-      first_detail <- grep('exhausted = "freeze"', printed, fixed = TRUE)
+      first_detail <- grep("^  Frozen valuation:", printed)
       headline <- printed[seq_len(first_detail - 1L)]
       expect_identical(paste(trimws(headline), collapse = " "),
                        "WARNING: this result relies on declared valuation or terminal assumptions.")
       expect_lte(max(nchar(headline, type = "width")), width)
       expect_length(grep("^WARNING:", printed), 1L)
-      expect_lt(first_detail, grep("^Opening Cash:", printed))
-      expect_lt(grep("frozen_terminal_position", printed, fixed = TRUE), grep("^Opening Cash:", printed))
+      opening_cash <- grep("^Opening Cash ", printed)
+      expect_lt(first_detail, opening_cash)
+      detail <- paste(trimws(printed[first_detail:(opening_cash - 1L)]), collapse = " ")
+      expect_match(detail, 'exhausted = "freeze"', fixed = TRUE)
+      expect_match(detail, 'frozen_terminal_position = "write_off"', fixed = TRUE)
+      terminal <- grep("^    AAA .*default: assumed worthless", printed)
+      if (width <= 80L) expect_match(printed[terminal + 1L], "^ {6}[^ ]")
+      expect_lt(grep("frozen_terminal_position", printed, fixed = TRUE), opening_cash)
       shown <- capture.output(print(summary(bt)))
-      end <- which(startsWith(shown, "Economic events:"))
-      lead <- shown[seq_len(end)]
-      expect_lte(length(lead), 8L)
-      expect_true(all(nzchar(lead)))
-      expect_lte(max(nchar(lead)), 80L)
       warning <- grep("^WARNING:", shown)
+      details <- which(shown == "Assumption details:")
+      returns <- grep("^  Total Return ", shown)
       expect_length(warning, 1L)
-      expect_lt(warning, grep("^Total Return:", shown))
-      expect_match(shown[warning], "frozen marks, assumed terminal outcomes", fixed = TRUE)
-      expect_identical(shown[end + 2L], "Assumption details:")
-      metrics <- grep("^Performance Metrics:", shown)
-      pre_metrics <- shown[seq.int(end + 1L, metrics - 1L)]
-      expect_true(any(grepl('exhausted = "freeze"', pre_metrics, fixed = TRUE)))
-      expect_true(any(grepl("frozen_terminal_position", pre_metrics, fixed = TRUE)))
+      expect_lt(warning, details)
+      opening_cash <- grep("^  Opening Cash ", shown)
+      expect_lt(details, opening_cash)
+      expect_lt(details, returns)
+      expect_match(paste(trimws(shown[warning:(details - 1L)]), collapse = " "),
+        "frozen marks, assumed terminal outcomes", fixed = TRUE)
+      declarations <- paste(trimws(shown[seq.int(details + 1L, opening_cash - 1L)]), collapse = " ")
+      expect_match(declarations, 'exhausted = "freeze"', fixed = TRUE)
+      expect_match(declarations, 'frozen_terminal_position = "write_off"', fixed = TRUE)
     })
   }
 })
@@ -1044,159 +525,11 @@ test_that("without completion evidence both prints show the recorded status and
   expect_identical(s$completion, completion)
   focused <- capture.output(display <- withVisible(print(completion)))
   expect_identical(display, list(value = completion, visible = FALSE))
-  expect_identical(focused, c("DONE | Performance: unavailable", "unavailable cash refusals (insufficient_cash)"))
-  expected_summary <- c(
-    "unevidenced | DONE (completion evidence unavailable)",
-    "Total Return: 2.00% (persisted equity; completion evidence unavailable)",
-    "unavailable cash refusals (insufficient_cash)",
-    "Economic events: NOT SUPPLIED - returns may omit distributions",
-    "",
-    "Performance Metrics:",
-    "  Total Return:        2.00%",
-    "  Annualized Return:   427.73%",
-    "  Max Drawdown:        0.00%",
-    "",
-    "Risk Metrics:",
-    "  Risk-Free Rate:      0.00% annual",
-    "  Annualization:       252 periods/year (US equity daily (default))",
-    "  Volatility (annual): 9.12%",
-    "  Sharpe Ratio:        18.330",
-    "",
-    "Trade Statistics:",
-    "  Closed Trades:       0",
-    "  Win Rate:            N/A (no trades)",
-    "  Avg Trade:           N/A (no trades)",
-    "",
-    "Exposure:",
-    "  Time in Market:      75.00%",
-    "",
-    "Sizing Evidence:",
-    "  Decision clock:                    accepted decision mark",
-    "  Currency:                          USD",
-    "  Aggregation:                       exposure-weighted across priced sizing rows",
-    "  Evidenced decisions (may overlap): 0",
-    "  Decisions with unavailable intent: 4",
-    "  Decisions with no sizing instruction: 0",
-    "  Rounded-to-zero instructions:      0",
-    "  Coverage (pooled):                 N/A",
-    "  Coverage (minimum decision):       N/A",
-    "  Coverage (last decision):          N/A",
-    "  Final actual invested exposure:    12.75% (final valued pulse)",
-    "  Decision-exposure diagnostics (cross-decision sums; not portfolio exposure or P&L):",
-    "    Requested value:                 NA",
-    "    Post-guard pre-floor value:       NA",
-    "    Rounded value:                   NA",
-    "    Rounding difference:             NA",
-    "",
-    "Execution Evidence:",
-    "  Execution Clock:      declared_sessions",
-    "  Fill Timing:         availability_open_v2",
-    "  Timing Version:      2",
-    "  Quantity steps: whole units (default).",
-    "  Steps govern the sizing verbs; raw and risk targets stay literal.",
-    "",
-    "Valuation Evidence:",
-    "Valuation: CURRENT - every held mark was a current close",
-    "  Universe:                    fixed basket",
-    "  Stale-mark horizon:          5 sessions (default)",
-    "  Exhausted marks:             freeze",
-    "  Stale instrument-sessions:   0",
-    "  Frozen instrument-sessions:  0",
-    "  Longest freeze:              0 sessions",
-    "  Max frozen value:            0",
-    "  Max frozen weight:           0.00%",
-    "  Frozen at end:               0 holdings, 0 (0.00% of equity)",
-    "  Return if frozen worthless:  not applicable",
-    "",
-    "History Policy:",
-    "  Price carry:                 5 sessions (default)",
-    "  Output carry:                off (default)",
-    "  Segment limit:               4 per fact, at least 16 (default)",
-    "",
-    "Corporate-Action Evidence:",
-    "Price basis: split_adjusted (declared)",
-    "  Full policy record: summary(bt, what = \"actions\")"
-  )
-
+  expect_identical(focused, c("unevidenced | DONE", "", "Completion evidence unavailable.",
+    "Coverage of the requested period cannot be verified.", "Cash refusal count unavailable."))
   for (width in c(48L, 80L, 120L)) {
-    expected_overview <- c(
-      switch(as.character(width),
-        "48" = c(
-          "unevidenced",
-          "DONE (completion evidence unavailable)",
-          "  2020-01-01 16:00:00 to 2020-01-04 16:00:00 UTC"
-        ),
-        "80" = c(
-          "unevidenced",
-          "DONE (completion evidence unavailable) 2020-01-01 16:00:00 to 2020-01-04",
-          "  16:00:00 UTC"
-        ),
-        "120" = "unevidenced | DONE (completion evidence unavailable) 2020-01-01 16:00:00 to 2020-01-04 16:00:00 UTC"
-      ),
-      "unavailable cash refusals (insufficient_cash)",
-      "",
-      "Opening Cash: $100.00",
-      "Final Equity: $102.00",
-      "Total Return: 2.00%",
-      "Max Drawdown: 0.00%",
-      "Closed Trades: 0",
-      "",
-      if (width == 48L) {
-        c(
-          "Economic events: NOT SUPPLIED - returns may omit",
-          "  distributions"
-        )
-      } else {
-        "Economic events: NOT SUPPLIED - returns may omit distributions"
-      },
-      "Price basis: split_adjusted (declared)",
-      switch(as.character(width),
-        "48" = c(
-          "Valuation: CURRENT - every held mark was a",
-          "  current close",
-          "Point in time: fixed basket; valuation",
-          "  stale-mark horizon 5 sessions (default)",
-          "History policy: price carry 5 sessions",
-          "  (default); output carry off (default); segment",
-          "  limit 4 per fact, at least 16 (default)"
-        ),
-        "80" = c(
-          "Valuation: CURRENT - every held mark was a current close",
-          "Point in time: fixed basket; valuation stale-mark horizon 5 sessions (default)",
-          "History policy: price carry 5 sessions (default); output carry off (default);",
-          "  segment limit 4 per fact, at least 16 (default)"
-        ),
-        "120" = c(
-          "Valuation: CURRENT - every held mark was a current close",
-          "Point in time: fixed basket; valuation stale-mark horizon 5 sessions (default)",
-          "History policy: price carry 5 sessions (default); output carry off (default); segment limit 4 per fact, at least 16",
-          "  (default)"
-        )
-      ),
-      "",
-      "Execution Clock: declared_sessions",
-      "Sizing coverage (pooled): N/A",
-      "Final actual invested exposure: 12.75%",
-      switch(as.character(width),
-        "48" = c(
-          "Sizing intent coverage: unavailable (raw",
-          "  quantity targets)",
-          "Metric Calendar: US equity daily (default) (252",
-          "  days/year * 1 bars/day = 252 bars/year)"
-        ),
-        "80" = c(
-          "Sizing intent coverage: unavailable (raw quantity targets)",
-          "Metric Calendar: US equity daily (default) (252 days/year * 1 bars/day = 252",
-          "  bars/year)"
-        ),
-        "120" = c(
-          "Sizing intent coverage: unavailable (raw quantity targets)",
-          "Metric Calendar: US equity daily (default) (252 days/year * 1 bars/day = 252 bars/year)"
-        )
-      ),
-      "",
-      "Use summary(bt) for metrics and evidence"
-    )
+    expected_overview <- ws136_display(paste0("missing-overview-", width))
+    expected_summary <- ws136_display(paste0("missing-summary-", width))
     withr::with_options(list(width = width), {
       printed <- capture.output(display <- withVisible(print(bt)))
       expect_identical(display, list(value = bt, visible = FALSE))
@@ -1228,331 +561,6 @@ test_that("cash refusals count primary execution reasons on live and reopened ru
     expected <- length(expected_ids)
     # The first refusal is decided on the first session.
     first_time <- as.POSIXct(if (expected > 0L) "2020-01-01 16:00:00" else NA_character_, tz = "UTC")
-    count_line <- sprintf("%d cash refusals (insufficient_cash)", expected)
-    if (expected > 0L) {
-      first_refusal <- sprintf('First cash refusal: ledgr_run_explain(bt, "%s", "%s")',
-        expected_ids[[1L]], format(first_time, "%Y-%m-%d %H:%M:%S", tz = "UTC"))
-      diagnostics <- 'See ledgr_results(bt, "diagnostics").'
-    }
-    expected_overview <- c(
-      switch(id,
-        fee =,
-        halt = paste(id, "| DONE 2020-01-01 16:00:00 to 2020-01-02 16:00:00 UTC"),
-        hold =,
-        repeated =,
-        mixed = paste(id, "| DONE 2020-01-01 16:00:00 to 2020-01-03 16:00:00 UTC"),
-        stop = c(
-          id,
-          "INCOMPLETE (valuation_horizon_exhausted) 2020-01-01 16:00:00 to 2020-01-02",
-          "  16:00:00 UTC",
-          "summary(bt, what = \"completion\")"
-        )
-      ),
-      count_line,
-      "",
-      "Opening Cash: $50.00",
-      if (id == "stop") {
-        c(
-          "Final Equity: $70.00",
-          "Total Return (achieved prefix): 0.00%",
-          "Max Drawdown (achieved prefix): 0.00%"
-        )
-      } else {
-        c(
-          "Final Equity: $50.00",
-          "Total Return: 0.00%",
-          "Max Drawdown: 0.00%"
-        )
-      },
-      "Closed Trades: 0",
-      if (!(id %in% c("hold", "halt"))) c(
-        first_refusal,
-        diagnostics
-      ),
-      "",
-      "Economic events: NOT SUPPLIED - returns may omit distributions",
-      "Price basis: split_adjusted (declared)",
-      if (id == "stop") {
-        c(
-          "Valuation: STOPPED - 1 holding without a permissible mark at",
-          "  2020-01-03T16:00:00Z (AAA)"
-        )
-      } else {
-        "Valuation: CURRENT - every held mark was a current close"
-      },
-      "Point in time: fixed basket; valuation stale-mark horizon 0 sessions (declared)",
-      "History policy: price carry 5 sessions (default); output carry off (default);",
-      "  segment limit 4 per fact, at least 16 (default)",
-      "",
-      "Execution Clock: declared_sessions",
-      "Sizing coverage (pooled): N/A",
-      switch(id,
-        fee =,
-        hold =,
-        repeated =,
-        halt = "Final actual invested exposure: 0.00%",
-        mixed = "Final actual invested exposure: 80.00%",
-        stop = "Final actual invested exposure: 28.57%"
-      ),
-      "Sizing intent coverage: unavailable (raw quantity targets)",
-      "Metric Calendar: US equity daily (default) (252 days/year * 1 bars/day = 252",
-      "  bars/year)",
-      "",
-      "Use summary(bt) for metrics and evidence"
-    )
-    expected_summary <- c(
-      switch(id,
-        fee =,
-        halt = c(
-          paste(id, "| DONE"),
-          "Window: 2020-01-01 16:00:00 to 2020-01-02 16:00:00 UTC, as requested",
-          "Total Return: 0.00% (requested window)"
-        ),
-        hold =,
-        repeated =,
-        mixed = c(
-          paste(id, "| DONE"),
-          "Window: 2020-01-01 16:00:00 to 2020-01-03 16:00:00 UTC, as requested",
-          "Total Return: 0.00% (requested window)"
-        ),
-        stop = c(
-          paste(id, "| INCOMPLETE (valuation_horizon_exhausted)"),
-          "Window: 2020-01-01 16:00:00 to 2020-01-02 16:00:00 UTC; requested window differs",
-          "Total Return: 0.00% (achieved prefix)",
-          "Withheld: annualized_return, volatility, sharpe_ratio"
-        )
-      ),
-      count_line,
-      "Economic events: NOT SUPPLIED - returns may omit distributions",
-      if (!(id %in% c("hold", "halt"))) c(
-        "",
-        first_refusal,
-        diagnostics
-      ),
-      "",
-      if (id == "stop") {
-        c(
-          "Achieved-Prefix Metrics (2020-01-01T16:00:00Z to 2020-01-02T16:00:00Z):",
-          "  Total Return (prefix):    0.00%",
-          "  Annualized Return:        withheld (achieved window is shorter than requested)",
-          "  Max Drawdown (prefix):    0.00%"
-        )
-      } else {
-        c(
-          "Performance Metrics:",
-          "  Total Return:        0.00%",
-          "  Annualized Return:   0.00%",
-          "  Max Drawdown:        0.00%"
-        )
-      },
-      "",
-      "Risk Metrics:",
-      "  Risk-Free Rate:      0.00% annual",
-      "  Annualization:       252 periods/year (US equity daily (default))",
-      switch(id,
-        fee =,
-        halt = c(
-          "  Volatility (annual): NA%",
-          "  Sharpe Ratio:        N/A"
-        ),
-        hold =,
-        repeated =,
-        mixed = c(
-          "  Volatility (annual): 0.00%",
-          "  Sharpe Ratio:        N/A"
-        ),
-        stop = c(
-          "  Volatility (annual): withheld (achieved window is shorter than requested)",
-          "  Sharpe Ratio:        withheld (achieved window is shorter than requested)"
-        )
-      ),
-      "",
-      "Trade Statistics:",
-      "  Closed Trades:       0",
-      "  Win Rate:            N/A (no trades)",
-      "  Avg Trade:           N/A (no trades)",
-      "",
-      "Exposure:",
-      switch(id,
-        fee =,
-        hold =,
-        repeated =,
-        halt = "  Time in Market:      0.00%",
-        mixed = "  Time in Market:      66.67%",
-        stop = "  Time in Market:      100.00%"
-      ),
-      "",
-      "Sizing Evidence:",
-      "  Decision clock:                    accepted decision mark",
-      "  Currency:                          USD",
-      "  Aggregation:                       exposure-weighted across priced sizing rows",
-      "  Evidenced decisions (may overlap): 0",
-      if (id %in% c("fee", "stop", "halt")) {
-        "  Decisions with unavailable intent: 2"
-      } else {
-        "  Decisions with unavailable intent: 3"
-      },
-      "  Decisions with no sizing instruction: 0",
-      "  Rounded-to-zero instructions:      0",
-      "  Coverage (pooled):                 N/A",
-      "  Coverage (minimum decision):       N/A",
-      "  Coverage (last decision):          N/A",
-      switch(id,
-        fee =,
-        hold =,
-        repeated =,
-        halt = "  Final actual invested exposure:    0.00% (final valued pulse)",
-        mixed = "  Final actual invested exposure:    80.00% (final valued pulse)",
-        stop = "  Final actual invested exposure:    28.57% (final valued pulse)"
-      ),
-      "  Decision-exposure diagnostics (cross-decision sums; not portfolio exposure or P&L):",
-      "    Requested value:                 NA",
-      "    Post-guard pre-floor value:       NA",
-      "    Rounded value:                   NA",
-      "    Rounding difference:             NA",
-      "",
-      "Execution Evidence:",
-      "  Execution Clock:      declared_sessions",
-      "  Fill Timing:         availability_open_v2",
-      "  Timing Version:      2",
-      "  Quantity steps: whole units (default).",
-      "  Steps govern the sizing verbs; raw and risk targets stay literal.",
-      "",
-      "Valuation Evidence:",
-      if (id == "stop") {
-        "Valuation: STOPPED - 1 holding without a permissible mark at 2020-01-03T16:00:00Z (AAA)"
-      } else {
-        "Valuation: CURRENT - every held mark was a current close"
-      },
-      "  Universe:                    fixed basket",
-      "  Stale-mark horizon:          0 sessions (declared)",
-      "  Exhausted marks:             refuse",
-      "  Stale instrument-sessions:   0",
-      "  Frozen instrument-sessions:  0",
-      "  Longest freeze:              0 sessions",
-      "  Max frozen value:            0",
-      "  Max frozen weight:           0.00%",
-      "  Frozen at end:               0 holdings, 0 (0.00% of equity)",
-      "  Return if frozen worthless:  not applicable",
-      "",
-      "History Policy:",
-      "  Price carry:                 5 sessions (default)",
-      "  Output carry:                off (default)",
-      "  Segment limit:               4 per fact, at least 16 (default)",
-      "",
-      "Completion Evidence:",
-      switch(id,
-        fee =,
-        halt = c(
-          "  Status:           DONE",
-          "  Requested Window: 2020-01-01T16:00:00Z to 2020-01-02T16:00:00Z",
-          "  Achieved Window:  2020-01-01T16:00:00Z to 2020-01-02T16:00:00Z",
-          "  Last Fully Valued: 2020-01-02T16:00:00Z",
-          "  Last Executed:    unknown",
-          "  Performance:       complete",
-          "  Affected IDs:      none recorded"
-        ),
-        hold =,
-        repeated = c(
-          "  Status:           DONE",
-          "  Requested Window: 2020-01-01T16:00:00Z to 2020-01-03T16:00:00Z",
-          "  Achieved Window:  2020-01-01T16:00:00Z to 2020-01-03T16:00:00Z",
-          "  Last Fully Valued: 2020-01-03T16:00:00Z",
-          "  Last Executed:    unknown",
-          "  Performance:       complete",
-          "  Affected IDs:      none recorded"
-        ),
-        mixed = c(
-          "  Status:           DONE",
-          "  Requested Window: 2020-01-01T16:00:00Z to 2020-01-03T16:00:00Z",
-          "  Achieved Window:  2020-01-01T16:00:00Z to 2020-01-03T16:00:00Z",
-          "  Last Fully Valued: 2020-01-03T16:00:00Z",
-          "  Last Executed:    2020-01-02T09:30:00Z",
-          "  Performance:       complete",
-          "  Affected IDs:      none recorded"
-        ),
-        stop = c(
-          "  Status:           INCOMPLETE",
-          "  Requested Window: 2020-01-01T16:00:00Z to 2020-01-04T16:00:00Z",
-          "  Achieved Window:  2020-01-01T16:00:00Z to 2020-01-02T16:00:00Z",
-          "  Last Fully Valued: 2020-01-02T16:00:00Z",
-          "  Last Executed:    unknown",
-          "  Performance:       incomplete",
-          "  Affected IDs:      AAA"
-        )
-      ),
-      "",
-      "Corporate-Action Evidence:",
-      "Price basis: split_adjusted (declared)",
-      "  Full policy record: summary(bt, what = \"actions\")"
-    )
-    expected_completion <- c(
-      if (id == "stop") {
-        "INCOMPLETE | Performance: incomplete"
-      } else {
-        "DONE | Performance: complete"
-      },
-      count_line,
-      "",
-      "UTC       From                Through",
-      switch(id,
-        fee =,
-        halt = c(
-          "Requested 2020-01-01 16:00:00 2020-01-02 16:00:00",
-          "Achieved  2020-01-01 16:00:00 2020-01-02 16:00:00",
-          "Last Fully Valued: 2020-01-02 16:00:00",
-          "Last Executed:     unknown"
-        ),
-        hold =,
-        repeated = c(
-          "Requested 2020-01-01 16:00:00 2020-01-03 16:00:00",
-          "Achieved  2020-01-01 16:00:00 2020-01-03 16:00:00",
-          "Last Fully Valued: 2020-01-03 16:00:00",
-          "Last Executed:     unknown"
-        ),
-        mixed = c(
-          "Requested 2020-01-01 16:00:00 2020-01-03 16:00:00",
-          "Achieved  2020-01-01 16:00:00 2020-01-03 16:00:00",
-          "Last Fully Valued: 2020-01-03 16:00:00",
-          "Last Executed:     2020-01-02 09:30:00"
-        ),
-        stop = c(
-          "Requested 2020-01-01 16:00:00 2020-01-04 16:00:00",
-          "Achieved  2020-01-01 16:00:00 2020-01-02 16:00:00",
-          "Last Fully Valued: 2020-01-02 16:00:00",
-          "Last Executed:     unknown"
-        )
-      ),
-      "",
-      switch(id,
-        fee =,
-        repeated =,
-        mixed = c(
-          "Stop Reason:       none",
-          "Affected IDs:      none recorded",
-          "Affected Exposure: not applicable",
-          "Exposure Basis:    not applicable",
-          first_refusal,
-          diagnostics
-        ),
-        hold =,
-        halt = c(
-          "Stop Reason:       none",
-          "Affected IDs:      none recorded",
-          "Affected Exposure: not applicable",
-          "Exposure Basis:    not applicable"
-        ),
-        stop = c(
-          "Stop Reason:       valuation_horizon_exhausted",
-          "Affected IDs:      AAA",
-          "Affected Exposure: 20",
-          "Exposure Basis:    last_accepted_close_gross",
-          first_refusal,
-          diagnostics
-        )
-      )
-    )
-
     for (reopen in c(FALSE, TRUE)) {
       if (reopen) {
         close(bt)
@@ -1566,8 +574,15 @@ test_that("cash refusals count primary execution reasons on live and reopened ru
         expect_identical(d$reason_code[rejected], "trading_halted")
         expect_identical(d$reasons[rejected], "trading_halted|insufficient_cash")
       }
-      if (id == "mixed") expect_identical(ledgr::ledgr_results(bt, "fills")$instrument_id, "AAA")
       co <- summary(bt, what = "completion")
+      last_valued <- tail(ledgr::ledgr_results(bt, "equity")$ts_utc, 1L)
+      expect_identical(co$achieved_end_utc, last_valued)
+      expect_identical(co$last_fully_valued_ts_utc, last_valued)
+      if (id == "mixed") {
+        fills <- ledgr::ledgr_results(bt, "fills")
+        expect_identical(fills$instrument_id, "AAA")
+        expect_identical(co$last_executed_ts_utc, fills$ts_utc)
+      }
       expect_identical(co$completion_status, if (stopped) "INCOMPLETE" else "DONE")
       expect_identical(co$affected_instrument_ids, if (stopped) "AAA" else character())
       expect_identical(co$insufficient_cash_count, expected)
@@ -1576,15 +591,18 @@ test_that("cash refusals count primary execution reasons on live and reopened ru
       expect_identical(co$first_insufficient_cash_decision_ts_utc, first_time)
       s <- summary(bt)
       expect_identical(s$completion, co)
-      check_display <- function(display, object, expected_output) {
+      check_display <- function(display, object, view) {
         lines <- capture.output(result <- withVisible(display))
         expect_false(result$visible)
         expect_identical(result$value, object)
-        expect_identical(lines, expected_output)
+        expect_identical(lines, ws136_display(paste(id, view, sep = "-")))
         if (expected > 0L) {
+          expect_identical(grep("cash refusal[s]? [(]insufficient_cash[)]", trimws(lines), value = TRUE),
+            sprintf("%d cash refusal%s (insufficient_cash)", expected, if (expected == 1L) "" else "s"))
           # The printed call is executable and explains the first refusal.
-          call_lines <- grep("^First cash refusal: ", lines, value = TRUE)
-          call_lines[[1L]] <- sub("^First cash refusal: ", "", call_lines[[1L]])
+          start <- which(lines == "First cash refusal:") + 1L
+          finish <- start - 1L + match(TRUE, endsWith(lines[start:length(lines)], ")"))
+          call_lines <- lines[start:finish]
           why <- eval(parse(text = call_lines), list(bt = bt))
           expect_identical(why$instrument_id, expected_ids[[1L]])
           expect_identical(why$ts_utc, first_time)
@@ -1592,9 +610,9 @@ test_that("cash refusals count primary execution reasons on live and reopened ru
           expect_identical(why$execution_reason, "insufficient_cash")
         }
       }
-      check_display(print(bt), bt, expected_overview)
-      check_display(print(s), s, expected_summary)
-      check_display(print(co), co, expected_completion)
+      check_display(print(bt), bt, "overview")
+      check_display(print(s), s, "summary")
+      check_display(print(co), co, "completion")
     }
     info <- ledgr::ledgr_run_info(snapshot, id)
     expect_false("insufficient_cash_count" %in% names(info))
@@ -1620,3 +638,90 @@ test_that("cash refusals count primary execution reasons on live and reopened ru
     function(ctx, params) if (ctx$ts_utc == "2020-01-01T16:00:00Z") c(AAA = 4) else ctx$hold(),
     character(), "halt")
 })
+
+test_that("a missing bar-native completion still validates the diagnostic summary", {
+  bt <- result_backtest(list(AAA = c(10, 11, 12)), function(ctx, params) c(AAA = 1))
+  on.exit(close(bt))
+  con <- disposable_connection(bt$db_path)
+  DBI::dbExecute(con, "DELETE FROM run_completion")
+  DBI::dbExecute(con, "DELETE FROM run_diagnostic_summary")
+  expect_error(print(bt), class = "ledgr_diagnostic_corrupt")
+})
+
+test_that("financial displays preserve missing equity and share ordered drawdown", {
+  bt <- result_backtest(list(AAA = c(10, 11, 12, 13, 14)), function(ctx, params) c(AAA = 1))
+  on.exit(close(bt))
+  con <- disposable_connection(bt$db_path)
+  times <- ledgr::ledgr_results(bt, "equity")$ts_utc
+  set_equity <- function(values) DBI::dbExecute(con,
+    "UPDATE equity_curve SET equity = ? WHERE ts_utc = ?", params = list(values, times))
+  set_equity(c(NA_real_, 111, 109, 110, NA_real_))
+  expect_warning(report <- summary(bt), "no non-missing arguments to min")
+  expect_identical(report$capital[c("initial_equity", "final_equity")],
+    list(initial_equity = NA_real_, final_equity = NA_real_))
+  expect_warning(shown <- capture.output(print(bt)), "no non-missing arguments to min")
+  expect_identical(gsub(" +", " ", grep("^(Initial|Final) Equity", shown, value = TRUE)),
+    c("Initial Equity unavailable", "Final Equity unavailable"))
+  set_equity(c(110, NA_real_, 109, 110, 112))
+  expect_identical(ledgr::ledgr_compute_metrics(bt)$max_drawdown, 0)
+  expect_output(print(bt), "Max Drawdown +0[.]00%")
+})
+
+test_that("finite values that exceed fixed display width use scientific notation", {
+  rendered <- withr::with_options(list(width = 48L),
+    ledgr:::ledgr_financial_rows(c("Annualized Return" = 1.371183e307,
+      "Max Drawdown" = -0.5, "Average Trade" = 1e200), c("%", "%", "$"), "  "))
+  expect_match(rendered[[1L]], "1.37e+309%", fixed = TRUE)
+  expect_match(rendered[[2L]], "-50.00%", fixed = TRUE)
+  expect_match(rendered[[3L]], "$1.00e+200", fixed = TRUE)
+  expect_true(all(nzchar(rendered) & nchar(rendered) <= 48L))
+  amounts <- ledgr:::ledgr_financial_rows(
+    c("Initial Equity" = 999999999999.99, "Final Equity" = 100400000, "Opening Cash" = 100000001), "$", "  ")
+  expect_identical(sub("^.*[$]", "$", amounts), c("$999,999,999,999.99", "$100,400,000.00", "$100,000,001.00"))
+  expect_lte(max(nchar(amounts, type = "width")), 48L)
+  expect_match(ledgr:::ledgr_financial_rows(c("Closed Trades" = 100000001), "count"), "100,000,001$", fixed = FALSE)
+  expect_match(ledgr:::ledgr_financial_rows(c("Total Return" = 9999999999), "%"), "999999999900.00%", fixed = TRUE)
+  snapshot <- ledgr::ledgr_snapshot_from_df(constant_bars(list(AAA = c(1, 16.55))))
+  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
+  exp <- ledgr::ledgr_experiment(snapshot, function(ctx, params) ctx$hold(),
+    opening = ledgr::ledgr_opening(0, positions = c(AAA = 1), cost_basis = c(AAA = 1)),
+    cost_model = ledgr::ledgr_cost_zero())
+  bt <- ledgr::ledgr_run(exp)
+  on.exit(close(bt), add = TRUE, after = FALSE)
+  expect_true(is.finite(ledgr::ledgr_compute_metrics(bt)$annualized_return))
+  for (object in list(bt, summary(bt))) {
+    shown <- withr::with_options(list(width = 48L), capture.output(print(object)))
+    expect_match(grep("Annualized Return", shown, value = TRUE), "1.37e+309%", fixed = TRUE)
+    expect_lte(max(nchar(shown, type = "width")), 48L)
+    expect_false(any(!nzchar(shown[-1L]) & !nzchar(shown[-length(shown)])))
+  }
+})
+
+test_that("the financial stop sentence quotes a comma inside one affected ID", {
+  completion <- list(stop_reason = "valuation_horizon_exhausted",
+    affected_instrument_ids = c("A, B", "C"),
+    affected_exposure_ts_utc = as.POSIXct("2020-01-03", tz = "UTC"))
+  expect_true('No permissible price for "A, B", C (valuation_horizon_exhausted).' %in%
+    ledgr:::ledgr_result_stop_block(completion, 120L))
+})
+
+test_that("financial missing labels share the percentage endpoint at supported widths", {
+  values <- c("Long label with percentage" = 0, "Annualized Return" = NA_real_,
+    "Win Rate" = NA_real_, "Sharpe Ratio" = NA_real_, "Closed Trades" = 100000001)
+  for (width in c(48L, 80L, 120L)) for (indent in c("", "  ")) {
+    withr::with_options(list(width = width), {
+      lines <- ledgr:::ledgr_financial_rows(values, c("%", "%", "%", "ratio", "count"), indent,
+        withheld = "Annualized Return", unavailable = "unavailable (no closed trades)")
+      starts <- regexpr("withheld|unavailable|N/A", lines[2:4])
+      expect_identical(as.integer(starts + attr(starts, "match.length") - 1L),
+        rep(nchar(lines[1L]), 3L))
+      expect_match(lines[3L], "unavailable (no closed trades)", fixed = TRUE)
+      expect_match(lines[5L], "100,000,001$", fixed = FALSE)
+      wide <- ledgr:::ledgr_financial_rows(c("Initial Equity" = 999999999999.99,
+        "Total Return" = 0, "Annualized Return" = NA_real_), c("$", "%", "%"), indent,
+        withheld = "Annualized Return")
+      expect_identical(nchar(wide[2:3]), rep(nchar(wide[2L]), 2L))
+      expect_lte(max(nchar(wide)), width)
+    })
+  }
+})
diff --git a/tests/testthat/test-corporate-actions-and-valuation.R b/tests/testthat/test-corporate-actions-and-valuation.R
index d99d353b5..e08ebb3e9 100644
--- a/tests/testthat/test-corporate-actions-and-valuation.R
+++ b/tests/testthat/test-corporate-actions-and-valuation.R
@@ -69,6 +69,7 @@ test_that("held refused facts count as unsupported while unheld facts only count
     on.exit(close(bt), add = TRUE)
     report <- summary(bt, what = "actions")
     expect_identical(report$corporate_action_fidelity, "unsupported")
+    expect_identical(capture.output(print(report)), ws136_display(paste0("actions-refused-", strict)))
     expect_identical(report$refusal_counts, c(basis_unverified = 1L))
     expect_identical(report$sealed_refusal_counts, c(basis_unverified = 2L))
     for (width in c(48L, 80L, 120L)) {
@@ -90,6 +91,8 @@ test_that("held refused facts count as unsupported while unheld facts only count
     expect_identical(report$choice_counts[["unsupported_quantity.refuse"]], 0L)
     if (strict) {
       expect_identical(summary(bt, what = "completion")$stop_reason, "corporate_action_quantity_refused")
+      expect_match(paste(trimws(capture.output(print(bt))), collapse = " "),
+        "The corporate-action policy blocked an action on A (corporate_action_quantity_refused).", fixed = TRUE)
       expect_identical(report$choice_counts[["unsupported_quantity.report_only"]], 0L)
       expect_identical(ledgr::ledgr_run_info(source, bt$run_id)$pulse_count, 2L)
       d <- ledgr::ledgr_results(bt, "diagnostics")
@@ -97,15 +100,21 @@ test_that("held refused facts count as unsupported while unheld facts only count
     } else {
       expect_identical(report$unsupported_facts, 1L)
       expect_identical(report$gross_cash_posted, 1)
+      for (object in list(bt, summary(bt))) {
+        expect_match(paste(trimws(capture.output(print(object))), collapse = " "),
+          "Economic events unsupported. At least one supplied effect was not represented.", fixed = TRUE)
+      }
       expect_identical(report$choice_counts[["cash_amount.gross"]], 1L)
       expect_identical(report$choice_counts[["cash_posting.effective_close"]], 1L)
       expect_identical(report$choice_counts[["unsupported_quantity.report_only"]], 1L)
     }
     printed <- capture.output(summary(bt))
-    expect_true(any(grepl("Economic events: UNSUPPORTED", printed, fixed = TRUE)))
+    expect_match(paste(trimws(printed), collapse = " "),
+      "Economic events unsupported. At least one supplied effect was not represented.", fixed = TRUE)
     # Both counts are shown: held at entitlement (1) and every sealed refusal (2).
-    expect_true(any(grepl("basis_unverified: 1", printed, fixed = TRUE)))
-    expect_true(any(grepl("basis_unverified: 2", printed, fixed = TRUE)))
+    at <- match(c("Refusal reasons:", "Sealed refusal reasons:"), trimws(printed))
+    expect_identical(trimws(printed[at]), c("Refusal reasons:", "Sealed refusal reasons:"))
+    expect_identical(trimws(printed[at + 1L]), c("basis_unverified: 1", "basis_unverified: 2"))
     close(bt)
   }
 })
@@ -126,6 +135,10 @@ test_that("unsupported subtypes and missing effective clocks disclose unrepresen
     expect_identical(report$unsupported_facts, 1L)
     expect_identical(report$corporate_action_fidelity, "unsupported")
     expect_identical(report$gross_cash_posted, 0)
+    for (object in list(bt, summary(bt))) {
+      expect_match(paste(trimws(capture.output(print(object))), collapse = " "),
+        "Economic events unsupported. At least one supplied effect was not represented.", fixed = TRUE)
+    }
     expect_identical(ledgr::ledgr_results(bt, "equity")$equity, rep(120, 4))
     close(bt)
     ledgr::ledgr_snapshot_close(snapshot)
@@ -135,7 +148,14 @@ test_that("unsupported subtypes and missing effective clocks disclose unrepresen
 test_that("absent unheld and represented facts have distinct economic event headlines", {
   absent <- result_backtest(list(A = rep(10, 4)), function(ctx, params) ctx$flat())
   expect_identical(summary(absent, what = "actions")$corporate_action_fidelity, "not_supplied")
-  expect_true(any(grepl("Economic events: NOT SUPPLIED", capture.output(print(absent)), fixed = TRUE)))
+  for (object in list(absent, summary(absent), summary(absent, what = "actions"))) {
+    lines <- capture.output(print(object))
+    expect_false(any(grepl("dividends?|distributions?", lines, ignore.case = TRUE)))
+    expect_true((if (inherits(object, "ledgr_corporate_action_summary")) "No corporate-action facts were supplied." else
+      "No economic events were supplied.") %in% trimws(lines))
+    expect_true("Price adjustments are unknown." %in% trimws(lines))
+    expect_length(grep("Check whether your price data", lines, fixed = TRUE), 1L)
+  }
   fact <- ledgr::ledgr_facts_equity_corporate_actions(result_cash_fact("dividend", "A", 0.5))
   snapshot <- availability_snapshot(list(A = rep(10, 4)), families = list(fact),
     venue_id = "XNYS", knowledge_time = NULL)
@@ -148,8 +168,20 @@ test_that("absent unheld and represented facts have distinct economic event head
     report <- summary(bt, what = "actions")
     expect_identical(report$corporate_action_fidelity, if (qty == 0) "none" else "modeled")
     expect_identical(report$gross_cash_posted, qty * 0.5)
-    expect_true(any(grepl(if (qty == 0) "Economic events: NONE" else "Economic events: MODELED",
+    focused <- capture.output(print(report))
+    if (qty == 0) expect_true(
+      "Economic events: NONE - supplied corporate actions did not affect held instruments" %in% focused)
+    expect_length(grep("Check whether your price data", focused, fixed = TRUE), 0L)
+    expect_true(any(grepl(if (qty == 0) "Corporate actions supplied. None affected a held instrument." else "Economic events modeled.",
       capture.output(print(bt)), fixed = TRUE)))
+    financial <- capture.output(print(summary(bt)))
+    annualization <- grep("^Annualization:", financial)
+    expect_identical(financial[(annualization + 1L):(annualization + 2L)], c(
+      if (qty == 0) "Corporate actions supplied. None affected a held instrument." else
+        "Economic events modeled. Configured settlement conventions were exercised.",
+      "Price basis split_adjusted (declared)."))
+    expect_false(any(c("Warnings", "Data limitations") %in% financial))
+    expect_false("Data limitations" %in% capture.output(print(bt)))
     close(bt)
   }
 })
@@ -182,7 +214,8 @@ test_that("frozen valuation discloses carried exposure and the worthless endpoin
   text <- capture.output(print(bt))
   warning <- grep("[Ww]arning|[Aa]ssumption", text)
   expect_true(length(warning) > 0L)
-  expect_true(any(grepl("FROZEN", text, fixed = TRUE)))
+  expect_length(grep("^Valuation: FROZEN", text), 1L)
+  expect_length(grep("^Valuation: STALE", text), 1L)
 })

 test_that("valuation refusal discloses stopped time and holdings without an assumption warning", {
@@ -198,9 +231,11 @@ test_that("valuation refusal discloses stopped time and holdings without an assu
   expect_identical(report$valuation_stop_reason, "valuation_horizon_exhausted")
   expect_identical(report$valuation_stop_ts_utc, as.POSIXct("2020-01-03 16:00:00", tz = "UTC"))
   expect_identical(report$valuation_stop_instruments, "A")
-  expect_true(any(grepl("STOPPED", capture.output(print(bt)), fixed = TRUE)))
+  expect_output(print(bt), "Valuation stopped on 2020-01-03 16:00:00.", fixed = TRUE)
   for (printer in list(print, summary)) {
-    expect_false(any(grepl("Valuation: (CURRENT|STALE|FROZEN)", capture.output(printer(bt)))))
+    output <- capture.output(printer(bt))
+    expect_false(any(grepl("Valuation: (CURRENT|FROZEN)", output)))
+    expect_length(grep("Valuation: STALE", output, fixed = TRUE), 1L)
   }
   expect_length(ledgr:::ledgr_result_assumption_warning(report, summary(bt, what = "actions")), 0L)
 })
@@ -261,6 +296,8 @@ test_that("cash refusal stops at the effective pulse without posting the dividen
     completion <- summary(bt, what = "completion")
     expect_identical(completion$completion_status, "INCOMPLETE")
     expect_identical(completion$stop_reason, "corporate_action_cash_refused")
+    expect_match(paste(trimws(capture.output(print(bt))), collapse = " "),
+      "The corporate-action policy blocked a cash settlement for", fixed = TRUE)
     expect_identical(completion$affected_instrument_ids, "A")
     expect_identical(ledgr::ledgr_run_info(snapshot, bt$run_id)$pulse_count, 2L)
     expect_identical(ledgr::ledgr_results(bt, "equity")$equity, c(120, 120))
@@ -317,7 +354,9 @@ test_that("terminal mark refusal prints only STOPPED and assumed terminals warn
     for (printer in list(print, summary)) {
       output <- capture.output(printer(bt))
       if (missing) {
-        expect_equal(sum(grepl("Valuation: STOPPED", output, fixed = TRUE)), 1)
+        expect_length(grep("^Valuation stopped on 2020-01-02 16:00:00[.]$", output), 1L)
+        expect_match(paste(trimws(output), collapse = " "),
+          "The price needed to settle A was unavailable (terminal_mark_unavailable).", fixed = TRUE)
         expect_false(any(grepl("Valuation: (CURRENT|STALE|FROZEN)", output)))
       } else {
         warning <- grep("[Ww]arning|[Aa]ssumption", output)
@@ -348,10 +387,14 @@ test_that("clean and settlement-only results do not warn and bar-native output o
     expect_length(ledgr:::ledgr_result_assumption_warning(report, corporate), 0L)
     for (printer in list(print, summary)) {
       output <- capture.output(printer(bt))
-      expect_false(any(grepl("WARNING|Warning|Assumption", output)))
+      expect_identical(grep("warning|assum", output[output != "Warnings"], ignore.case = TRUE, value = TRUE), character())
       if (kind == "bar_native") expect_false(any(grepl("[Vv]aluation", output)))
     }
     if (kind == "settlement") {
+      printed_actions <- capture.output(printed <- withVisible(print(corporate)))
+      expect_identical(printed_actions, ws136_display("actions-settlement"))
+      expect_identical(printed, list(value = corporate, visible = FALSE))
+      expect_false(any(grepl("assumed worthless|assumption-backed", printed_actions)))
       expect_identical(corporate$terminal_outcomes$assumption, "evidence")
       expect_identical(corporate$choice_counts[["cash_posting.effective_close"]], 0L)
     }
@@ -407,3 +450,76 @@ test_that("the economic key orders credits before a cash-sensitive decision", {
   expect_identical(tail(equity$cash, 1), (1 + .01) + .12)
   expect_identical(ledgr::ledgr_state_reconstruct(bt$run_id, ledgr:::get_connection(s))$equity_curve$cash, equity$cash)
 })
+
+test_that("corporate-action knowledge assumptions follow the sealed header through the displays", {
+  notice <- "Corporate actions: some knowledge times were assumed from event dates."
+  for (kind in c("assumed", "evidenced", "missing", "declared", "absent")) local({
+    row <- result_cash_fact("dividend", "AAA", 1)
+    if (kind %in% c("assumed", "missing", "declared")) row$knowledge_time[] <- NA
+    if (kind == "missing") {
+      row$effective_time[] <- row$entitlement_time[] <- NA
+      row$complete <- FALSE
+      row$refusal_reason <- "basis_unverified"
+    }
+    facts <- if (kind == "absent") list() else list(ledgr::ledgr_facts_equity_corporate_actions(row))
+    snapshot <- availability_snapshot(list(AAA = rep(10, 4)), families = facts,
+      sessions = if (kind == "declared") availability_sessions() else NULL, knowledge_time = NULL)
+    withr::defer(ledgr::ledgr_snapshot_close(snapshot))
+    exp <- ledgr::ledgr_experiment(snapshot, function(ctx, params) ctx$hold(),
+      opening = ledgr::ledgr_opening(100, positions = c(AAA = 2), cost_basis = c(AAA = 10)),
+      cost_model = ledgr::ledgr_cost_zero())
+    bt <- ledgr::ledgr_run(exp)
+    withr::defer(close(bt))
+    show <- function(x) paste(trimws(capture.output(print(x))), collapse = " ")
+    shown <- show(bt)
+    financial <- summary(bt)
+    focused <- summary(bt, what = "actions")
+    expect_identical(focused$knowledge_assumed, kind %in% c("assumed", "declared"))
+    expect_identical(grepl(notice, show(focused), fixed = TRUE), focused$knowledge_assumed)
+    for (lines in c(shown, show(financial))) {
+      mentions <- regmatches(lines, gregexpr(notice, lines, fixed = TRUE))[[1L]]
+      expect_length(mentions, if (kind == "assumed") 1L else 0L)
+      if (kind == "declared") {
+        expect_length(regmatches(lines, gregexpr("equity_corporate_actions (knowledge assumed effective)", lines,
+          fixed = TRUE))[[1L]], 1L)
+      }
+    }
+    if (kind == "assumed") {
+      reopen <- ledgr::ledgr_run_open(snapshot, bt$run_id)
+      withr::defer(close(reopen))
+      expect_identical(show(reopen), shown)
+      expect_identical(show(summary(reopen)), show(financial))
+      saved <- tempfile()
+      saveRDS(financial, saved)
+      testthat::with_mocked_bindings(
+        expect_identical(show(readRDS(saved)), show(financial)),
+        ledgr_backtest_read_connection = function(...) stop("offline print opened a connection"),
+        .package = "ledgr")
+    }
+  })
+})
+
+test_that("undeclared adjustments warn about double counting only for credited corporate cash", {
+  facts <- ledgr::ledgr_facts_equity_corporate_actions(result_cash_fact("dividend", "AAA", 1))
+  snapshot <- availability_snapshot(families = list(facts), sessions = NULL, price_basis = NULL)
+  withr::defer(ledgr::ledgr_snapshot_close(snapshot))
+  for (quantity in c(0, 2)) {
+    opening <- if (quantity == 0) ledgr::ledgr_opening(100) else
+      ledgr::ledgr_opening(100, positions = c(AAA = quantity), cost_basis = c(AAA = 10))
+    exp <- ledgr::ledgr_experiment(snapshot, function(ctx, params) ctx$hold(),
+      opening = opening, cost_model = ledgr::ledgr_cost_zero())
+    bt <- ledgr::ledgr_run(exp)
+    withr::defer(close(bt))
+    financial <- summary(bt)
+    expect_identical(financial$actions$price_basis, "undeclared")
+    expect_identical(financial$actions$gross_cash_posted, quantity)
+    for (object in list(bt, financial, financial$actions)) {
+      lines <- trimws(capture.output(print(object)))
+      expect_true("Price adjustments are unknown." %in% lines)
+      expect_length(grep("Check whether your price data", lines, fixed = TRUE), 1L)
+      expect_false("No economic events were supplied." %in% lines)
+      expect_identical("If prices already include the credited cash, returns may count it twice." %in% lines,
+        quantity != 0)
+    }
+  }
+})
diff --git a/tests/testthat/test-persistence-completion-evidence.R b/tests/testthat/test-persistence-completion-evidence.R
index 277d79f62..a617ece63 100644
--- a/tests/testthat/test-persistence-completion-evidence.R
+++ b/tests/testthat/test-persistence-completion-evidence.R
@@ -105,7 +105,8 @@ test_that("incomplete terminal evidence reopens and repeats unchanged without re
       expect_false(missing$completion_evidence_available)
       expect_identical(missing$insufficient_cash_count, NA_integer_)
       expect_identical(capture.output(print(missing)),
-        c("INCOMPLETE | Performance: unavailable", "unavailable cash refusals (insufficient_cash)"))
+        c("prefix | INCOMPLETE", "", "Completion evidence unavailable.",
+          "Coverage of the requested period cannot be verified.", "Cash refusal count unavailable."))
     }
     refusal <- if (grepl("run_diagnostics", sql, fixed = TRUE)) "ledgr_diagnostic_corrupt" else "ledgr_run_terminal_evidence_invalid"
     expect_error(ledgr::ledgr_run(exp, run_id = "prefix"), class = refusal)
@@ -235,6 +236,9 @@ test_that("a stopped intraday rotation reopens on the sealed bar axis without re
   on.exit(close(bt), add = TRUE)
   completion <- summary(bt, what = "completion")
   expect_identical(completion$stop_reason, "affordability_reconciliation_failed")
+  expect_match(grep("^  Time ", capture.output(print(completion)), value = TRUE), "not recorded$")
+  expect_identical(ledgr:::ledgr_result_stop_block(completion, 120L),
+    c("", "Recorded cash differed from the expected balance by more than allowed (affordability_reconciliation_failed).", "Time not recorded."))
   expect_identical(completion$achieved_end_utc, times[2])
   expect_identical(ledgr::ledgr_results(bt, "equity")$ts_utc, times[1:2])
   opened <- ledgr::ledgr_run_open(snapshot, "rotate")
@@ -272,29 +276,37 @@ test_that("a stop on the first pulse persists typed empty equity without an inve
   expect_false(anyNA(requested))
   expect_false(ledgr:::ledgr_ts_utc_all_midnight(requested))
   expect_true(all(is.na(c(completion$achieved_start_utc, completion$achieved_end_utc))))
+  expect_identical(completion$last_fully_valued_ts_utc, completion$achieved_end_utc)
+  expect_identical(completion$last_executed_ts_utc, completion$achieved_end_utc)
   for (width in c(48L, 80L, 120L)) {
     withr::with_options(list(width = width), {
       shown <- capture.output(display <- withVisible(print(bt)))
       expect_identical(display, list(value = bt, visible = FALSE))
-      status <- grep("INCOMPLETE", shown, fixed = TRUE)
-      route <- which(shown == 'summary(bt, what = "completion")')
-      expect_length(status, 1L)
-      expect_length(route, 1L)
-      header <- paste(trimws(shown[seq_len(route - 1L)]), collapse = " ")
-      expect_match(header, "no valued pulse", fixed = TRUE)
-      for (endpoint in format(requested, "%Y-%m-%d", tz = "UTC")) {
-        expect_false(grepl(endpoint, header, fixed = TRUE))
-      }
+      expect_identical(shown[[1L]], paste(bt$run_id, "| INCOMPLETE"))
+      expect_length(grep("INCOMPLETE", shown, fixed = TRUE), 1L)
+      expect_identical(grep("^No portfolio valuation was possible[.]$", shown, value = TRUE),
+        "No portfolio valuation was possible.")
+      expect_length(grep("^Valued ", shown), 0L)
+      expect_match(gsub(" +", " ", paste(trimws(shown), collapse = " ")),
+        paste("Requested", paste(format(requested, "%Y-%m-%d %H:%M:%S", tz = "UTC"), collapse = " to "), "UTC"),
+        fixed = TRUE)
+      expect_length(grep('^Use summary[(]bt, what = "completion"[)]', shown), 1L)
       s <- summary(bt)
       summary_lines <- capture.output(display <- withVisible(print(s)))
       expect_identical(display, list(value = s, visible = FALSE))
-      expect_identical(grep("^Window:", summary_lines, value = TRUE),
-        "Window: unknown to unknown UTC; requested window differs")
-      evidence <- grep("^  Requested Window:", summary_lines, value = TRUE)
-      expect_match(evidence, paste(format(requested, "%Y-%m-%dT%H:%M:%SZ", tz = "UTC"),
-                                   collapse = " to "), fixed = TRUE)
-      expect_identical(trimws(grep("^  Achieved Window:", summary_lines, value = TRUE)),
-                       "Achieved Window:  unknown to unknown")
+      focused <- capture.output(print(completion))
+      expect_identical(focused, ws136_display(paste0("first-pulse-completion-", width)))
+      expect_identical(summary_lines, ws136_display(paste0("first-pulse-summary-", width)))
+      for (lines in list(shown, summary_lines, focused)) {
+        expect_identical(grep("^No portfolio valuation was possible[.]$", lines, value = TRUE),
+          "No portfolio valuation was possible.")
+        expect_length(grep("^Valued ", lines), 0L)
+        expect_false("Performance through last valuation" %in% lines)
+        requested_text <- paste(trimws(lines), collapse = " ")
+        for (endpoint in format(requested, "%Y-%m-%d %H:%M:%S", tz = "UTC")) {
+          expect_match(requested_text, endpoint, fixed = TRUE)
+        }
+      }
     })
   }
   metrics <- ledgr::ledgr_compute_metrics(bt)
@@ -319,3 +331,22 @@ test_that("a stop on the first pulse persists typed empty equity without an inve
   expect_identical(state$pnl, empty[c("ts_utc", "realized_pnl", "unrealized_pnl")])
   expect_identical(ledgr::ledgr_results(bt, "equity"), equity)
 })
+
+test_that("missing completion retains the valuation stop from existing mark evidence", {
+  snapshot <- availability_snapshot(list(AAA = c(10, 10, NA_real_, 10), CLOCK = rep(1, 4)))
+  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
+  exp <- ledgr::ledgr_experiment(snapshot, function(ctx, params) ctx$hold(),
+    opening = ledgr::ledgr_opening(100, positions = c(AAA = 2), cost_basis = c(AAA = 10)),
+    valuation_policy = ledgr::ledgr_valuation_stale(0, exhausted = "refuse"),
+    cost_model = ledgr::ledgr_cost_zero())
+  bt <- ledgr::ledgr_run(exp)
+  on.exit(close(bt), add = TRUE)
+  DBI::dbExecute(ledgr:::get_connection(snapshot), "DELETE FROM run_completion")
+  expect_length(summary(bt)$withheld, 0L)
+  for (object in list(bt, summary(bt))) {
+    shown <- capture.output(print(object))
+    expect_true("Completion evidence unavailable." %in% shown)
+    expect_true("Valuation stopped on 2020-01-03 16:00:00." %in% shown)
+    expect_true("No permissible price for AAA (valuation_horizon_exhausted)." %in% shown)
+  }
+})
diff --git a/tests/testthat/test-plan-and-result-disclosure.R b/tests/testthat/test-plan-and-result-disclosure.R
index 58dbbacbb..6698c2dcf 100644
--- a/tests/testthat/test-plan-and-result-disclosure.R
+++ b/tests/testthat/test-plan-and-result-disclosure.R
@@ -60,11 +60,8 @@ test_that("results disclose assumed session knowledge and mark defaults by value
   expect_match(paste(v$assumption_reasons, collapse = " "), "knowledge_assume_effective", fixed = TRUE)
   expect_true(v$max_sessions_default)
   expect_true(all(v$history_policy$default))
-  expect_output(print(bt), "Point in time:", fixed = TRUE)
-  expect_output(print(bt), "valuation stale-mark horizon 5 sessions (default)", fixed = TRUE)
-  expect_output(print(bt), "History policy:", fixed = TRUE)
-  expect_output(print(summary(bt)), "History Policy", fixed = TRUE)
-  expect_output(print(summary(bt)), "Stale-mark horizon:", fixed = TRUE)
+  expect_output(print(bt), "Assumption-backed facts: sessions (knowledge assumed effective)", fixed = TRUE)
+  expect_identical(capture.output(print(v)), ws136_display("valuation-assumed"))
   # The marker follows the value: a declared two-session horizon is not the default.
   declared <- ledgr::ledgr_experiment(snapshot, function(ctx, params) ctx$hold(),
     opening = ledgr::ledgr_opening(cash = 100), cost_model = ledgr::ledgr_cost_zero(),
@@ -74,12 +71,21 @@ test_that("results disclose assumed session knowledge and mark defaults by value
   two <- ledgr::ledgr_run(declared, run_id = "declared-horizon")
   on.exit(close(two), add = TRUE)
   expect_false(summary(two, what = "valuation")$max_sessions_default)
-  expect_output(print(two), "valuation stale-mark horizon 2 sessions (declared)", fixed = TRUE)
+  expect_identical(capture.output(print(summary(two, what = "valuation"))), ws136_display("valuation-declared"))
   for (width in c(48L, 80L, 120L)) {
-    for (case in list(list(bt, "5 sessions (default)"), list(two, "2 sessions (declared)"))) {
-      shown <- withr::with_options(list(width = width), capture.output(print(case[[1L]])))
-      entry <- shown[seq.int(grep("^Point in time:", shown), grep("^History policy:", shown) - 1L)]
-      expect_match(paste(trimws(entry), collapse = " "), paste("valuation stale-mark horizon", case[[2L]]), fixed = TRUE)
+    for (run in list(bt, two)) {
+      valuation <- summary(run, what = "valuation")
+      focused <- withr::with_options(list(width = width), capture.output(print(valuation)))
+      expect_identical(focused, ws136_display(if (identical(run$run_id, two$run_id)) {
+        "valuation-declared"
+      } else "valuation-assumed"))
+      shown <- withr::with_options(list(width = width), capture.output(print(run)))
+      at <- grep("^  Assumption-backed facts:", shown)
+      expect_length(at, 1L)
+      through <- at - 2L + match("", shown[at:length(shown)])
+      expect_identical(paste(trimws(shown[at:through]), collapse = " "),
+        "Assumption-backed facts: sessions (knowledge assumed effective)")
+      expect_lt(match("Data limitations", shown), at)
     }
   }
 })
@@ -93,114 +99,61 @@ test_that("results name a membership universe and show no assumption label when
     run_id <- if (is.character(universe)) "fixed" else "members"
     bt <- ledgr::ledgr_run(exp, run_id = run_id)
     v <- summary(bt, what = "valuation")
-    summarized <- utils::capture.output(summary(bt))
+    summarized <- utils::capture.output(print(v))
+    expect_identical(summarized, ws136_display(paste0("valuation-", run_id)))
+    expect_match(grep("^  Universe:", summarized, value = TRUE),
+      if (is.character(universe)) "fixed basket (the snapshot\u0027s membership facts are not applied)" else "membership rule \u0027U\u0027", fixed = TRUE)
     for (width in c(48L, 80L, 120L)) {
-      point_in_time <- if (is.character(universe)) {
-        switch(as.character(width),
-          "48" = c(
-            "Point in time: fixed basket (the snapshot's",
-            "  membership facts are not applied); valuation",
-            "  stale-mark horizon 5 sessions (default)"
-          ),
-          "80" = c(
-            "Point in time: fixed basket (the snapshot's membership facts are not applied);",
-            "  valuation stale-mark horizon 5 sessions (default)"
-          ),
-          "120" = c(
-            "Point in time: fixed basket (the snapshot's membership facts are not applied); valuation stale-mark horizon 5 sessions",
-            "  (default)"
-          )
-        )
-      } else {
-        switch(as.character(width),
-          "48" = c(
-            "Point in time: membership rule 'U'; valuation",
-            "  stale-mark horizon 5 sessions (default)"
-          ),
-          "80" = c(
-            "Point in time: membership rule 'U'; valuation stale-mark horizon 5 sessions",
-            "  (default)"
-          ),
-          "120" = "Point in time: membership rule 'U'; valuation stale-mark horizon 5 sessions (default)"
-        )
-      }
-      expected <- c(
-        if (width == 48L) {
-          c(
-            run_id,
-            "DONE 2020-01-01 16:00:00 to 2020-01-04 16:00:00",
-            "  UTC"
-          )
-        } else {
-          paste(run_id, "| DONE 2020-01-01 16:00:00 to 2020-01-04 16:00:00 UTC")
-        },
-        "0 cash refusals (insufficient_cash)",
+      expected <- c(paste(run_id, "| DONE"), if (width == 48L) c(
+        "2020-01-01 16:00:00 to 2020-01-04 16:00:00 UTC",
         "",
-        "Opening Cash: $100.00",
-        "Final Equity: $100.00",
-        "Total Return: 0.00%",
-        "Max Drawdown: 0.00%",
-        "Closed Trades: 0",
+        "Initial Equity         $100.00",
+        "Final Equity           $100.00",
         "",
-        if (width == 48L) {
-          c(
-            "Economic events: NOT SUPPLIED - returns may omit",
-            "  distributions"
-          )
-        } else {
-          "Economic events: NOT SUPPLIED - returns may omit distributions"
-        },
-        "Price basis: split_adjusted (declared)",
-        if (width == 48L) {
-          c(
-            "Valuation: CURRENT - every held mark was a",
-            "  current close"
-          )
-        } else {
-          "Valuation: CURRENT - every held mark was a current close"
-        },
-        point_in_time,
-        switch(as.character(width),
-          "48" = c(
-            "History policy: price carry 5 sessions",
-            "  (default); output carry off (default); segment",
-            "  limit 4 per fact, at least 16 (default)"
-          ),
-          "80" = c(
-            "History policy: price carry 5 sessions (default); output carry off (default);",
-            "  segment limit 4 per fact, at least 16 (default)"
-          ),
-          "120" = c(
-            "History policy: price carry 5 sessions (default); output carry off (default); segment limit 4 per fact, at least 16",
-            "  (default)"
-          )
-        ),
+        "Total Return              0.00%",
+        "Annualized Return         0.00%",
+        "Max Drawdown              0.00%",
+        "Sharpe Ratio                N/A",
         "",
-        "Execution Clock: declared_sessions",
-        "Sizing coverage (pooled): N/A",
-        "Final actual invested exposure: 0.00%",
-        switch(as.character(width),
-          "48" = c(
-            "Sizing intent coverage: unavailable (raw",
-            "  quantity targets)",
-            "Metric Calendar: US equity daily (default) (252",
-            "  days/year * 1 bars/day = 252 bars/year)"
-          ),
-          "80" = c(
-            "Sizing intent coverage: unavailable (raw quantity targets)",
-            "Metric Calendar: US equity daily (default) (252 days/year * 1 bars/day = 252",
-            "  bars/year)"
-          ),
-          "120" = c(
-            "Sizing intent coverage: unavailable (raw quantity targets)",
-            "Metric Calendar: US equity daily (default) (252 days/year * 1 bars/day = 252 bars/year)"
-          )
-        ),
+        "Closed Trades             0",
         "",
-        "Use summary(bt) for metrics and evidence"
-      )
+        "Price basis split_adjusted (declared).",
+        "",
+        "Data limitations",
+        "  No economic events were supplied.",
+        "",
+        "  Check whether your price data captures all",
+        "  relevant economic events before interpreting",
+        "  returns.",
+        "",
+        "Use summary(bt) for metrics and evidence."
+      ) else c(
+        "2020-01-01 16:00:00 to 2020-01-04 16:00:00 UTC",
+        "",
+        "Initial Equity         $100.00",
+        "Final Equity           $100.00",
+        "",
+        "Total Return              0.00%",
+        "Annualized Return         0.00%",
+        "Max Drawdown              0.00%",
+        "Sharpe Ratio                N/A",
+        "",
+        "Closed Trades             0",
+        "",
+        "Price basis split_adjusted (declared).",
+        "",
+        "Data limitations",
+        "  No economic events were supplied.",
+        "",
+        if (width == 80L) c("  Check whether your price data captures all relevant economic events before",
+          "  interpreting returns.") else
+          "  Check whether your price data captures all relevant economic events before interpreting returns.",
+        "",
+        "Use summary(bt) for metrics and evidence."
+      ))
       wrapped <- withr::with_options(list(width = width), utils::capture.output(print(bt)))
       expect_identical(wrapped, expected)
+      expect_false(any(grepl("assumption", wrapped, ignore.case = TRUE)))
       expect_false(any(grepl("assumption-backed", wrapped, ignore.case = TRUE)))
     }
     close(bt)
@@ -214,6 +167,8 @@ test_that("results name a membership universe and show no assumption label when
     expect_identical(v$assumption_backed_families, character())
     expect_identical(v$assumption_reasons, character())
     expect_false(any(grepl("assumption-backed", summarized, ignore.case = TRUE)))
+    financial <- capture.output(print(summary(bt)))
+    expect_identical(grep("assumption-backed", financial, ignore.case = TRUE, value = TRUE), character())
   }
 })

@@ -226,12 +181,17 @@ test_that("bar-native results, experiments and plans disclose their clock and no
   expect_false(any(startsWith(plan$assumptions$setting, "history.")))
   bt <- ledgr::ledgr_run(exp, run_id = "bar-native")
   on.exit(close(bt), add = TRUE)
+  expect_identical(capture.output(print(summary(bt, what = "sizing"))), ws136_display("sizing-raw"))
   outputs <- list(experiment = utils::capture.output(print(exp)), plan = utils::capture.output(print(plan)),
     print = utils::capture.output(print(bt)), summary = trimws(utils::capture.output(summary(bt))))
   clock <- c(experiment = "^Clock:\\s+bar_native$", plan = "^Execution clock: bar_native$",
-    print = "^Execution Clock:\\s+bar_native$", summary = "^Execution Clock:\\s+bar_native$")
+    summary = "^Execution Clock:\\s+bar_native$")
   for (surface in names(outputs)) {
-    expect_true(any(grepl(clock[[surface]], outputs[[surface]])), label = surface)
+    if (surface == "print") {
+      expect_false(any(grepl("^Execution Clock:", outputs[[surface]])))
+    } else {
+      expect_true(any(grepl(clock[[surface]], outputs[[surface]])), label = surface)
+    }
     expect_false(any(grepl("^History( policy| Policy)?:?", outputs[[surface]])), label = surface)
     expect_false(any(grepl("Price carry|Output carry|Segment limit", outputs[[surface]])), label = surface)
   }
@@ -251,18 +211,26 @@ test_that("outer schedules disclose decision and skip counts while inner due que
   bt <- ledgr::ledgr_run(outer)
   on.exit(close(bt), add = TRUE)
   # Two declared dates are due, including the terminal callback.
-  expect_output(print(bt), "Decision pulses: 2; scheduled skips: 2", fixed = TRUE)
-  expect_output(print(bt), "Strategy schedule: explicit dates (2)", fixed = TRUE)
   for (width in c(48L, 80L, 120L)) {
-    shown <- withr::with_options(list(width = width), utils::capture.output(print(bt)))
-    expect_identical(grep("^(Strategy schedule:|Decision pulses:)", shown, value = TRUE),
-      c("Strategy schedule: explicit dates (2)", "Decision pulses: 2; scheduled skips: 2"))
-    expect_lt(which(startsWith(shown, "Economic events:")), which(startsWith(shown, "Strategy schedule:")))
-    expect_lt(which(startsWith(shown, "Decision pulses:")), which(startsWith(shown, "Metric Calendar:")))
+    for (shown in withr::with_options(list(width = width),
+      list(capture.output(print(bt)), capture.output(print(summary(bt)))))) {
+      expect_length(grep("^(Strategy schedule:|Decision pulses:)", shown), 0L)
+    }
+  }
+  info <- capture.output(print(ledgr::ledgr_run_info(snapshot, bt$run_id)))
+  expect_identical(grep("^(Strategy schedule:|Decision pulses:)", info, value = TRUE),
+    c("Strategy schedule: explicit dates (2)", "Decision pulses: 2; scheduled skips: 2"))
+  con <- ledgr:::get_connection(snapshot)
+  corrupt_schedule <- function(table, field, damage) {
+    query <- paste("SELECT", field, "FROM", table, "WHERE run_id = ?")
+    original <- DBI::dbGetQuery(con, query, params = list(bt$run_id))[[field]][[1L]]
+    update <- paste("UPDATE", table, "SET", field, "= ? WHERE run_id = ?")
+    DBI::dbExecute(con, update, params = list(damage, bt$run_id))
+    on.exit(DBI::dbExecute(con, update, params = list(original, bt$run_id)))
+    expect_error(print(bt), class = "ledgr_schedule_identity_mismatch")
   }
-  expect_output(print(summary(bt)), "Decision pulses: 2; scheduled skips: 2", fixed = TRUE)
-  expect_output(print(summary(bt)), "Strategy schedule: explicit dates (2)", fixed = TRUE)
-  expect_output(print(ledgr::ledgr_run_info(snapshot, bt$run_id)), "Strategy schedule:", fixed = TRUE)
+  corrupt_schedule("run_telemetry", "scheduled_skip_count", -1L)
+  corrupt_schedule("run_provenance", "schedule_hash", "damaged")
   inner <- ledgr::ledgr_experiment(snapshot, function(ctx, params) {
     schedule <- ledgr::ledgr_schedule_dates(params$dates)
     # Querying twice cannot consume a schedule event.
diff --git a/tests/testthat/test-result-reads-and-explanations.R b/tests/testthat/test-result-reads-and-explanations.R
index accbd1f30..dca866e92 100644
--- a/tests/testthat/test-result-reads-and-explanations.R
+++ b/tests/testthat/test-result-reads-and-explanations.R
@@ -500,64 +500,62 @@ test_that("the print headline states an intraday period in full UTC instants and
   bt <- ledgr::ledgr_run(exp, run_id = "intraday")
   on.exit(close(bt), add = TRUE)
   for (width in c(48L, 80L, 120L)) {
-    expected <- c(
-      if (width == 48L) {
-        c(
-          "intraday",
-          "DONE 2020-01-01 09:30:00 to 2020-01-01 12:30:00",
-          "  UTC"
-        )
-      } else {
-        "intraday | DONE 2020-01-01 09:30:00 to 2020-01-01 12:30:00 UTC"
-      },
-      "0 cash refusals (insufficient_cash)",
+    expected <- if (width == 48L) c(
+      "intraday | DONE",
+      "2020-01-01 09:30:00 to 2020-01-01 12:30:00 UTC",
       "",
-      "Opening Cash: $100.00",
-      "Final Equity: $102.00",
-      "Total Return: 2.00%",
-      "Max Drawdown: 0.00%",
-      "Closed Trades: 1",
+      "Initial Equity         $100.00",
+      "Final Equity           $102.00",
       "",
-      if (width == 48L) {
-        c(
-          "Economic events: NOT SUPPLIED - returns may omit",
-          "  distributions",
-          "Price basis: UNDECLARED - distribution double",
-          "  counting cannot be ruled out"
-        )
-      } else {
-        c(
-          "Economic events: NOT SUPPLIED - returns may omit distributions",
-          "Price basis: UNDECLARED - distribution double counting cannot be ruled out"
-        )
-      },
+      "Total Return              2.00%",
+      "Annualized Return       427.73%",
+      "Max Drawdown              0.00%",
+      "Sharpe Ratio             18.33",
       "",
-      "Execution Clock: bar_native",
-      "Sizing coverage (pooled): N/A",
-      "Final actual invested exposure: 0.00%",
-      switch(as.character(width),
-        "48" = c(
-          "Sizing intent coverage: unavailable (raw",
-          "  quantity targets)",
-          "Metric Calendar: US equity daily (default) (252",
-          "  days/year * 1 bars/day = 252 bars/year)"
-        ),
-        "80" = c(
-          "Sizing intent coverage: unavailable (raw quantity targets)",
-          "Metric Calendar: US equity daily (default) (252 days/year * 1 bars/day = 252",
-          "  bars/year)"
-        ),
-        "120" = c(
-          "Sizing intent coverage: unavailable (raw quantity targets)",
-          "Metric Calendar: US equity daily (default) (252 days/year * 1 bars/day = 252 bars/year)"
-        )
-      ),
+      "Closed Trades             1",
       "",
-      "Use summary(bt) for metrics and evidence"
+      "Data limitations",
+      "  No economic events were supplied.",
+      "  Price adjustments are unknown.",
+      "",
+      "  Check whether your price data captures all",
+      "  relevant economic events before interpreting",
+      "  returns.",
+      "",
+      "Use summary(bt) for metrics and evidence."
+    ) else c(
+      "intraday | DONE",
+      "2020-01-01 09:30:00 to 2020-01-01 12:30:00 UTC",
+      "",
+      "Initial Equity         $100.00",
+      "Final Equity           $102.00",
+      "",
+      "Total Return              2.00%",
+      "Annualized Return       427.73%",
+      "Max Drawdown              0.00%",
+      "Sharpe Ratio             18.33",
+      "",
+      "Closed Trades             1",
+      "",
+      "Data limitations",
+      "  No economic events were supplied.",
+      "  Price adjustments are unknown.",
+      "",
+      if (width == 80L) c("  Check whether your price data captures all relevant economic events before",
+        "  interpreting returns.") else
+        "  Check whether your price data captures all relevant economic events before interpreting returns.",
+      "",
+      "Use summary(bt) for metrics and evidence."
     )
-    lines <- withr::with_options(list(width = width), utils::capture.output(print(bt)))
+    expect_warning(lines <- withr::with_options(list(width = width), utils::capture.output(print(bt))),
+      class = "ledgr_metric_context_cadence_mismatch")
     expect_identical(lines, expected)
-    expect_identical(sub("^Closed Trades:\\s+", "", grep("^Closed Trades:", lines, value = TRUE)), "1")
+    expect_identical(sub("^Closed Trades +", "", grep("^Closed Trades ", lines, value = TRUE)), "1")
+    expect_warning(metrics <- ledgr::ledgr_compute_metrics(bt), class = "ledgr_metric_context_cadence_mismatch")
+    expect_identical(trimws(sub("^Annualized Return +", "", grep("^Annualized Return ", lines, value = TRUE))),
+      sprintf("%.2f%%", metrics$annualized_return * 100))
+    expect_identical(trimws(sub("^Sharpe Ratio +", "", grep("^Sharpe Ratio ", lines, value = TRUE))),
+      sprintf("%.2f", metrics$sharpe_ratio))
   }
 })

@@ -759,7 +757,7 @@ test_that("selected display columns preserve order and summary leaves stored evi
   expect_true(any(grepl("[Mm]etrics|[Rr]eturn", output)))
   # Semantic ordering, without fixing whitespace or whole print transcripts.
   metrics <- grep("Metrics|Total Return", output)
-  evidence <- grep("Evidence", output)
+  evidence <- grep("^Further details:", output)
   expect_true(length(metrics) > 0L && length(evidence) > 0L)
   expect_lt(max(metrics), min(evidence))
   expect_identical(ledgr::ledgr_results(bt, "equity"), before)
@@ -776,7 +774,7 @@ test_that("summary returns a visible value whose focused reads are its component
   bt <- ledgr::ledgr_run(exp, run_id = "summary-value")
   on.exit(close(bt), add = TRUE)
   context <- ledgr::ledgr_metric_context(risk_free_rate = 0.04)
-  fields <- c("run_id", "metrics", "withheld", "withheld_reason", "completion", "valuation", "actions", "sizing",
+  fields <- c("run_id", "metrics", "capital", "withheld", "withheld_reason", "completion", "valuation", "actions", "sizing",
     "schedule", "warmup", "execution_timing", "quantity_step", "off_session_bars")
   for (reopen in c(FALSE, TRUE)) {
     if (reopen) {
@@ -813,6 +811,10 @@ test_that("summary returns a visible value whose focused reads are its component
     expect_null(s$schedule)
     expect_null(s$quantity_step)
     expect_identical(s$off_session_bars, 0L)
+    show <- function(width) withr::with_options(list(width = width), list(
+      capture.output(print(bt)), capture.output(print(s)), capture.output(print(s$completion))))
+    displays <- lapply(c(48L, 80L, 120L), show)
+    if (reopen) expect_identical(displays, live_displays) else live_displays <- displays
     capture.output(printed <- withVisible(print(s)))
     expect_false(printed$visible)
     expect_identical(printed$value, s)
@@ -860,26 +862,33 @@ test_that("summary refuses an unknown selector, unused arguments and focused met
 test_that("a saved summary prints offline and unchanged after its store is renamed", {
   bt <- result_backtest(list(AAA = c(10, 11, 12)), function(ctx, params) c(AAA = 1))
   s <- summary(bt)
-  before <- capture.output(print(s))
+  widths <- c(48L, 80L, 120L)
+  display_at <- function(object, width) withr::with_options(list(width = width), capture.output(print(object)))
+  before <- lapply(widths, function(width) display_at(s, width))
   saved <- tempfile(fileext = ".rds")
   saveRDS(s, saved)
   completion <- summary(bt, what = "completion")
-  completion_before <- capture.output(print(completion))
+  completion_before <- lapply(widths, function(width) display_at(completion, width))
   saved_completion <- tempfile(fileext = ".rds")
   saveRDS(completion, saved_completion)
   close(bt)
   moved <- tempfile(fileext = ".duckdb")
   expect_true(file.rename(bt$db_path, moved))
   expect_error(summary(bt), class = "ledgr_store_rebuild_required")
-  expect_identical(capture.output(print(s)), before)
-  expect_identical(capture.output(print(readRDS(saved))), before)
+  withr::local_options(width = 80L)
+  expect_identical(capture.output(print(s)), before[[2L]])
+  expect_identical(capture.output(print(readRDS(saved))), before[[2L]])
   calls <- 0L
   with_mocked_bindings({
     for (case in list(list(s, before), list(readRDS(saved), before),
                       list(completion, completion_before), list(readRDS(saved_completion), completion_before))) {
-      shown <- capture.output(printed <- withVisible(print(case[[1L]])))
-      expect_identical(shown, case[[2L]])
-      expect_identical(printed, list(value = case[[1L]], visible = FALSE))
+      for (i in seq_along(widths)) {
+        withr::with_options(list(width = widths[[i]]), {
+          shown <- capture.output(printed <- withVisible(print(case[[1L]])))
+          expect_identical(shown, case[[2L]][[i]])
+          expect_identical(printed, list(value = case[[1L]], visible = FALSE))
+        })
+      }
     }
     expect_identical(calls, 0L)
     expect_error(summary(bt), class = "forbidden_read")
diff --git a/tests/testthat/test-standard-metrics.R b/tests/testthat/test-standard-metrics.R
index b45b70b11..95958d7c1 100644
--- a/tests/testthat/test-standard-metrics.R
+++ b/tests/testthat/test-standard-metrics.R
@@ -83,7 +83,7 @@ test_that("annualized return needs two equity rows, a valid cadence and a nonzer
   expect_equal(ledgr:::compute_annualized_return(data.frame(equity = c(100, 90, 121)), 1), 0.1, tolerance = 1e-15)
 })

-test_that("the default calendar marker shows on plan, experiment, run and summary output through reopen", {
+test_that("the default calendar marker shows on plan, experiment and summary output through reopen", {
   snapshot <- ledgr::ledgr_snapshot_from_df(constant_bars(list(AAA = c(10, 11, 12))), db_path = tempfile(fileext = ".duckdb"))
   on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
   marked <- function(lines, label) grep(label, lines, value = TRUE, fixed = TRUE)
@@ -95,13 +95,14 @@ test_that("the default calendar marker shows on plan, experiment, run and summar
     reopened <- ledgr::ledgr_run_open(snapshot, run_id)
     outputs <- list(experiment = utils::capture.output(print(exp)),
       plan = utils::capture.output(print(ledgr::ledgr_experiment_plan(exp))),
-      run = utils::capture.output(print(reopened)), summary = utils::capture.output(summary(reopened)))
+      summary = utils::capture.output(summary(reopened)))
     close(reopened)
-    lines <- c(experiment = "Metrics:", plan = "Metrics:", run = "Metric Calendar:", summary = "Annualization:")
+    lines <- c(experiment = "Metrics:", plan = "Metrics:", summary = "Annualization:")
     for (surface in names(outputs)) {
       line <- marked(outputs[[surface]], lines[[surface]])
       expect_length(line, 1L)
-      expect_identical(grepl("US equity daily (default)", line, fixed = TRUE), is.null(context), label = surface)
+      marker <- if (surface == "summary") "US equity daily, default" else "US equity daily (default)"
+      expect_identical(grepl(marker, line, fixed = TRUE), is.null(context), label = surface)
     }
   }
 })
diff --git a/tests/testthat/test-units-price-basis-and-universe.R b/tests/testthat/test-units-price-basis-and-universe.R
index 8b037d464..7a1dad2e0 100644
--- a/tests/testthat/test-units-price-basis-and-universe.R
+++ b/tests/testthat/test-units-price-basis-and-universe.R
@@ -24,6 +24,7 @@ test_that("fixed baskets ignore membership and an undeclared basis stays distinc
       expect_null(bt$config$data$price_basis)
       expect_true(corporate$price_basis_default)
       expect_output(print(bt), "assumed default", fixed = TRUE)
+      expect_false("  Price adjustments are unknown." %in% capture.output(print(summary(bt))))
     } else {
       expect_identical(bt$config$data$price_basis, "split_adjusted")
       expect_false(corporate$price_basis_default)
@@ -51,7 +52,7 @@ test_that("a bar-native experiment runs with an undeclared basis and shows it as
   # Not the assumed split-adjusted default of an availability-aware run.
   expect_identical(corporate$price_basis, "undeclared")
   expect_false(corporate$price_basis_default)
-  expect_true(any(startsWith(utils::capture.output(print(bt)), "Price basis: UNDECLARED")))
+  expect_true(any(startsWith(utils::capture.output(print(bt)), "  Price adjustments are unknown.")))
   expect_false(any(grepl("assumed default", utils::capture.output(print(bt)), fixed = TRUE)))
 })

diff --git a/tests/testthat/test-valuation-and-terminal-outcomes.R b/tests/testthat/test-valuation-and-terminal-outcomes.R
index bc9732ea5..a01c9b62e 100644
--- a/tests/testthat/test-valuation-and-terminal-outcomes.R
+++ b/tests/testthat/test-valuation-and-terminal-outcomes.R
@@ -43,6 +43,8 @@ test_that("one refused member of a terminal group stops the whole group before a
   completion <- summary(bt, what = "completion")
   expect_identical(completion$completion_status, "INCOMPLETE")
   expect_identical(completion$stop_reason, "terminal_settlement_unsupported")
+  expect_match(paste(trimws(capture.output(print(bt))), collapse = " "),
+    "No supported settlement applied to B (terminal_settlement_unsupported).", fixed = TRUE)
   ledger <- ledgr::ledgr_results(bt, "ledger")
   expect_identical(ledger$event_type, c("CASHFLOW", "CASHFLOW"))
   expect_identical(ledger$position_delta, c(2, 3))
@@ -113,15 +115,26 @@ test_that("an increased long target without a permissible risk mark stops a coun
   on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
   exp <- ledgr::ledgr_experiment(snapshot, function(ctx, params) {
     target <- ctx$hold()
-    if (ctx$ts_utc == "2020-01-02T16:00:00Z") target[["AAA"]] <- 2
+    if (ctx$ts_utc == params$at) target[["AAA"]] <- 2
     target
   }, opening = ledgr::ledgr_opening(cash = 100), risk_chain = ledgr::ledgr_risk_max_weight(0.5),
     cost_model = ledgr::ledgr_cost_zero())
-  bt <- ledgr::ledgr_run(exp)
+  bt <- ledgr::ledgr_run(exp, params = list(at = "2020-01-02T16:00:00Z"))
   on.exit(close(bt), add = TRUE)
   completion <- summary(bt, what = "completion")
   expect_identical(completion$completion_status, "INCOMPLETE")
   expect_identical(completion$stop_reason, "risk_mark_unavailable")
+  final <- ledgr::ledgr_run(exp, params = list(at = "2020-01-04T16:00:00Z"))
+  on.exit(close(final), add = TRUE)
+  at_end <- summary(final, what = "completion")
+  expect_identical(at_end$stop_reason, "risk_mark_unavailable")
+  expect_identical(at_end$achieved_end_utc, at_end$requested_end_utc)
+  for (object in list(final, summary(final))) {
+    expect_match(paste(trimws(capture.output(print(object))), collapse = " "),
+      "Annualized metrics withheld because the run is incomplete.", fixed = TRUE)
+  }
+  expect_match(paste(trimws(capture.output(print(bt))), collapse = " "),
+    "Risk checks found no permitted price for a new or larger position in AAA (risk_mark_unavailable).", fixed = TRUE)
   expect_identical(completion$affected_instrument_ids, "AAA")
   expect_identical(ledgr::ledgr_run_info(snapshot, bt$run_id)$pulse_count, 2L)
   expect_identical(ledgr::ledgr_results(bt, "equity")$equity, c(100, 100))
@@ -351,9 +364,19 @@ test_that("a delisting after fractional trading disposes the whole position and
 })

 test_that("unlabeled inactivity and an unavailable terminal mark stop before any terminal transaction", {
-  for (label in c("", NA_character_, "bankruptcy")) local({
-    snapshot <- availability_snapshot(list(AAA = c(10, NA, NA, 12), CLOCK = rep(1, 4)),
-      families = list(availability_terminal(label = label)))
+  for (case in list("", NA_character_, "bankruptcy", c("bankruptcy", "unheld dividend"))) local({
+    label <- case[[1L]]
+    supplied <- length(case) > 1L
+    families <- list(availability_terminal(label = label))
+    if (supplied) {
+      at <- as.POSIXct("2020-01-03 16:00:00", tz = "UTC")
+      families <- c(families, list(ledgr::ledgr_facts_equity_corporate_actions(data.frame(
+        fact_id = "unheld", subtype = "ordinary_cash_dividend", parent_instrument_id = "CLOCK",
+        entitlement_time = at, effective_time = at, knowledge_time = at - 86400,
+        complete = TRUE, provenance_tier = "snapshot_bound", gross_cash_per_parent_unit = 1,
+        gross_cash_validated = TRUE, source = "fixture"))))
+    }
+    snapshot <- availability_snapshot(list(AAA = c(10, NA, NA, 12), CLOCK = rep(1, 4)), families = families)
     on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
     exp <- ledgr::ledgr_experiment(snapshot, function(ctx, params) ctx$hold(),
       opening = ledgr::ledgr_opening(cash = 100, positions = c(AAA = 2), cost_basis = c(AAA = 10)),
@@ -364,6 +387,20 @@ test_that("unlabeled inactivity and an unavailable terminal mark stop before any
     expect_identical(completion$completion_status, "INCOMPLETE")
     expect_identical(completion$stop_reason,
       if (is.na(label) || label == "") "terminal_settlement_unsupported" else "terminal_mark_unavailable")
+    financial <- summary(bt)
+    expect_identical(financial$actions$corporate_action_fidelity, if (supplied) "none" else "not_supplied")
+    recorded_valuation_stop <- if (identical(label, "bankruptcy")) completion$stop_reason else NA_character_
+    expect_identical(financial$valuation$valuation_stop_reason, recorded_valuation_stop)
+    focused <- capture.output(print(financial$actions))
+    expect_true((if (supplied) "Economic events: NONE - supplied corporate actions did not affect held instruments" else
+      "No corporate-action facts were supplied.") %in% focused)
+    expect_length(grep("Check whether your price data", focused, fixed = TRUE), if (supplied) 0L else 1L)
+    for (object in list(bt, financial)) {
+      shown <- paste(trimws(capture.output(print(object))), collapse = " ")
+      key <- if (supplied) "terminal-unheld-economic-disclosure" else "terminal-no-actions-economic-disclosure"
+      expect_match(shown, ws136_display(key)[[1L]], fixed = TRUE)
+      expect_false(grepl("No economic events were supplied.", shown, fixed = TRUE))
+    }
     ledger <- ledgr::ledgr_results(bt, "ledger")
     expect_false(any(ledger$event_type == "DISPOSITION"))
     expect_equal(nrow(ledgr::ledgr_results(bt, "equity")), 1L)
~~~
