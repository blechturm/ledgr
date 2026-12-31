# WS136 amended test expectations

## WS12 follow-up

| File | Test | Change | Non-text assertions changed |
| --- | --- | --- | --- |
| test-completion-and-valuation-disclosure.R | a summary lead keeps the stop, compact window, return basis and withheld metrics together | The completion table uses wider gaps and the aligned Affected IDs label, with the original endpoints still compared. | none |
| test-completion-and-valuation-disclosure.R | both first screens lead with the run status and show each contracted disclosure once | The exact fixture reflects the economic sentences, grouping, no-trade text and annotated routes. | none |
| test-completion-and-valuation-disclosure.R | cash refusals count primary execution reasons on live and reopened runs | The exact fixture adopts the new editorial presentation while retaining positive and zero refusal coverage. | none |
| test-completion-and-valuation-disclosure.R | focused completion wraps affected IDs without losing them | The decoder finds the new Affected IDs label and still reconstructs every ID. | none |
| test-completion-and-valuation-disclosure.R | status formatting uses the equity bounds even when completion gives other bounds | The fallback uses the approved incomplete-run sentence. | none |
| test-completion-and-valuation-disclosure.R | the overview keeps the valued period, stop and cash evidence in their own entries | The three exact fixture blocks reflect the new wording, table spacing and routes. | none |
| test-completion-and-valuation-disclosure.R | the warning names both assumptions before the return and keeps declaring arguments below the lead | The wrapped terminal detail is checked for deeper indentation. | none |
| test-completion-and-valuation-disclosure.R | without completion evidence both prints show the recorded status and an unavailable cash count | The focused display and exact financial transcripts use the new unavailable-count sentence. | none |
| test-corporate-actions-and-valuation.R | absent unheld and represented facts have distinct economic event headlines | The financial displays use sentence-case economic disclosures, and the summary checks the Annualization placement and absence of an empty Warnings block. | none |
| test-corporate-actions-and-valuation.R | cash refusal stops at the effective pulse without posting the dividend | The display assertion uses the new cash-settlement wording. | none |
| test-corporate-actions-and-valuation.R | held refused facts count as unsupported while unheld facts only count as sealed refusals | The summary matches sentence-case unsupported events and the approved quantity-refusal text. | none |
| test-corporate-actions-and-valuation.R | terminal mark refusal prints only STOPPED and assumed terminals warn before metrics | The stop sentence names the price needed for settlement. | none |
| test-persistence-completion-evidence.R | a stop on the first pulse persists typed empty equity without an invented valuation | The no-valuation case also checks that no prefix heading is printed. | none |
| test-persistence-completion-evidence.R | a stopped intraday rotation reopens on the sealed bar axis without repairing a damaged prefix | The reconciliation stop gives the approved tolerance sentence and explicit unrecorded time. | none |
| test-persistence-completion-evidence.R | incomplete terminal evidence reopens and repeats unchanged without replay | The focused missing-count wording changes. | none |
| test-plan-and-result-disclosure.R | results name a membership universe and show no assumption label when every applied fact is evidenced | The exact overview transcript uses the new economic and price-basis sentences. | none |
| test-result-reads-and-explanations.R | the print headline states an intraday period in full UTC instants and the closed-trade count | The exact intraday overview uses the new economic and undeclared-price-basis sentences. | none |
| test-standard-metrics.R | the default calendar marker shows on plan, experiment and summary output through reopen | The summary expects the flat default annualization label while plan and experiment retain their marker. | none |
| test-units-price-basis-and-universe.R | a bar-native experiment runs with an undeclared basis and shows it as undeclared | The overview assertion uses the new undeclared-price-basis sentence. | none |
| test-valuation-and-terminal-outcomes.R | an increased long target without a permissible risk mark stops a counted pulse before execution | The risk stop sentence identifies the new or larger position and its missing permissible price. | none |
| test-valuation-and-terminal-outcomes.R | one refused member of a terminal group stops the whole group before any disposal | The unsupported settlement sentence names the affected ID. | none |

The [updated exact fixture](../../../tests/testthat/fixtures/result-displays/displays.txt) still compares
whole display blocks at the existing widths. Below are the inline assertion changes.

### test-completion-and-valuation-disclosure.R: status formatting uses the equity bounds even when completion gives other bounds (prior line 278)

~~~diff
@@ -9,3 +9,3 @@

       "Valued       2020-01-01 09:30:07 to 2020-01-02 09:30:07 UTC"))
-  expect_identical(ledgr:::ledgr_result_stop(completion, ""), list(heading = "Run stopped", sentence = "Run stopped"))
+  expect_identical(ledgr:::ledgr_result_stop(completion, ""), list(heading = "Run stopped", sentence = "The run stopped before completion"))
 })
~~~

### test-completion-and-valuation-disclosure.R: a summary lead keeps the stop, compact window, return basis and withheld metrics together (prior line 312)

~~~diff
@@ -37,3 +37,3 @@

           expect_identical(sub(paste0("^", label, " +"), "", grep(paste0("^", label, " "), focused, value = TRUE)),
-                           paste(vapply(fields, stamp, ""), collapse = " "))
+                           paste(vapply(fields, stamp, ""), collapse = "   "))
         }
@@ -43,3 +43,3 @@

       expect_match(grep("^  Reason ", focused, value = TRUE), "valuation_horizon_exhausted$")
-      expect_match(grep("^  Affected IDs:", focused, value = TRUE), "AAA$")
+      expect_match(grep("^  Affected IDs", focused, value = TRUE), "AAA$")
       basis <- grep("^  Exposure Basis", focused)
~~~

### test-completion-and-valuation-disclosure.R: focused completion wraps affected IDs without losing them (prior line 375)

~~~diff
@@ -19,6 +19,6 @@

       shown <- withr::with_options(list(width = width), capture.output(print(completion)))
-      at <- grep("^  Affected IDs:", shown)
+      at <- grep("^  Affected IDs", shown)
       end <- grep("^  Affected Exposure", shown)
       entry <- shown[seq.int(at, end - 1L)]
-      entry[[1L]] <- sub("^  Affected IDs:", "", entry[[1L]])
+      entry[[1L]] <- sub("^  Affected IDs", "", entry[[1L]])
       recovered <- strsplit(paste0(sub("^ +", "", entry), collapse = ""), ", *")[[1L]]
~~~

### test-completion-and-valuation-disclosure.R: the warning names both assumptions before the return and keeps declaring arguments below the lead (prior line 407)

~~~diff
@@ -20,2 +20,4 @@

       expect_lt(first_detail, grep("^Total Return ", printed))
+      terminal <- grep("^    AAA .*default: assumed worthless", printed)
+      if (width <= 80L) expect_match(printed[terminal + 1L], "^ {6}[^ ]")
       expect_lt(grep("frozen_terminal_position", printed, fixed = TRUE), grep("^Total Return ", printed))
~~~

### test-completion-and-valuation-disclosure.R: without completion evidence both prints show the recorded status and an unavailable cash count (prior line 444)

~~~diff
@@ -21,3 +21,3 @@

   expect_identical(focused, c("unevidenced | DONE", "", "Completion evidence unavailable.",
-    "Coverage of the requested period cannot be verified.", "unavailable cash refusals (insufficient_cash)"))
+    "Coverage of the requested period cannot be verified.", "Cash refusal count unavailable."))
   for (width in c(48L, 80L, 120L)) {
~~~

### test-corporate-actions-and-valuation.R: held refused facts count as unsupported while unheld facts only count as sealed refusals (prior line 50)

~~~diff
@@ -44,3 +44,3 @@

       expect_match(paste(trimws(capture.output(print(bt))), collapse = " "),
-        "The policy refused a corporate action on A (corporate_action_quantity_refused).", fixed = TRUE)
+        "The corporate-action policy blocked an action on A (corporate_action_quantity_refused).", fixed = TRUE)
       expect_identical(report$choice_counts[["unsupported_quantity.report_only"]], 0L)
@@ -57,3 +57,3 @@

     printed <- capture.output(summary(bt))
-    expect_true(any(grepl("Economic events: UNSUPPORTED", printed, fixed = TRUE)))
+    expect_true(any(grepl("Economic events unsupported.", printed, fixed = TRUE)))
     # Both counts are shown: held at entitlement (1) and every sealed refusal (2).
~~~

### test-corporate-actions-and-valuation.R: absent unheld and represented facts have distinct economic event headlines (prior line 137)

~~~diff
@@ -3,3 +3,3 @@

   expect_identical(summary(absent, what = "actions")$corporate_action_fidelity, "not_supplied")
-  expect_true(any(grepl("Economic events: NOT SUPPLIED", capture.output(print(absent)), fixed = TRUE)))
+  expect_true(any(grepl("Economic events not supplied.", capture.output(print(absent)), fixed = TRUE)))
   fact <- ledgr::ledgr_facts_equity_corporate_actions(result_cash_fact("dividend", "A", 0.5))
@@ -16,4 +16,11 @@

     expect_identical(report$gross_cash_posted, qty * 0.5)
-    expect_true(any(grepl(if (qty == 0) "Economic events: NONE" else "Economic events: MODELED",
+    expect_true(any(grepl(if (qty == 0) "Economic events supplied." else "Economic events modeled.",
       capture.output(print(bt)), fixed = TRUE)))
+    financial <- capture.output(print(summary(bt)))
+    annualization <- grep("^Annualization:", financial)
+    expect_identical(financial[(annualization + 1L):(annualization + 2L)], c(
+      if (qty == 0) "Economic events supplied. No held instruments were affected." else
+        "Economic events modeled. Configured settlement conventions were exercised.",
+      "Price basis split_adjusted (declared)."))
+    expect_false("Warnings" %in% financial)
     close(bt)
~~~

### test-corporate-actions-and-valuation.R: cash refusal stops at the effective pulse without posting the dividend (prior line 255)

~~~diff
@@ -15,3 +15,3 @@

     expect_match(paste(trimws(capture.output(print(bt))), collapse = " "),
-      "The policy refused a corporate-action cash settlement for", fixed = TRUE)
+      "The corporate-action policy blocked a cash settlement for", fixed = TRUE)
     expect_identical(completion$affected_instrument_ids, "A")
~~~

### test-corporate-actions-and-valuation.R: terminal mark refusal prints only STOPPED and assumed terminals warn before metrics (prior line 304)

~~~diff
@@ -25,3 +25,3 @@

         expect_match(paste(trimws(output), collapse = " "),
-          "The terminal outcome of A needs a permissible price (terminal_mark_unavailable).", fixed = TRUE)
+          "The price needed to settle A was unavailable (terminal_mark_unavailable).", fixed = TRUE)
         expect_false(any(grepl("Valuation: (CURRENT|STALE|FROZEN)", output)))
~~~

### test-persistence-completion-evidence.R: incomplete terminal evidence reopens and repeats unchanged without replay (prior line 65)

~~~diff
@@ -44,3 +44,3 @@

         c("prefix | INCOMPLETE", "", "Completion evidence unavailable.",
-          "Coverage of the requested period cannot be verified.", "unavailable cash refusals (insufficient_cash)"))
+          "Coverage of the requested period cannot be verified.", "Cash refusal count unavailable."))
     }
~~~

### test-persistence-completion-evidence.R: a stopped intraday rotation reopens on the sealed bar axis without repairing a damaged prefix (prior line 223)

~~~diff
@@ -16,4 +16,5 @@

   expect_identical(completion$stop_reason, "affordability_reconciliation_failed")
+  expect_match(grep("^  Time ", capture.output(print(completion)), value = TRUE), "not recorded$")
   expect_identical(ledgr:::ledgr_result_stop_block(completion, 120L),
-    c("", "Recorded cash did not reconcile. No stop time is recorded (affordability_reconciliation_failed)."))
+    c("", "Recorded cash differed from the expected balance by more than allowed (affordability_reconciliation_failed).", "Time not recorded."))
   expect_identical(completion$achieved_end_utc, times[2])
~~~

### test-persistence-completion-evidence.R: a stop on the first pulse persists typed empty equity without an invented valuation (prior line 256)

~~~diff
@@ -39,2 +39,3 @@

         expect_length(grep("^Valued ", lines), 0L)
+        expect_false("Performance through last valuation" %in% lines)
         requested_text <- paste(trimws(lines), collapse = " ")
~~~

### test-plan-and-result-disclosure.R: results name a membership universe and show no assumption label when every applied fact is evidenced (prior line 88)

~~~diff
@@ -26,5 +26,5 @@

         "",
-        "Economic events: NOT SUPPLIED - returns may omit",
-        "  distributions",
-        "Price basis: split_adjusted (declared)",
+        "Economic events not supplied. Returns may omit",
+        "  distributions.",
+        "Price basis split_adjusted (declared).",
         "",
@@ -44,4 +44,4 @@

         "",
-        "Economic events: NOT SUPPLIED - returns may omit distributions",
-        "Price basis: split_adjusted (declared)",
+        "Economic events not supplied. Returns may omit distributions.",
+        "Price basis split_adjusted (declared).",
         "",
~~~

### test-result-reads-and-explanations.R: the print headline states an intraday period in full UTC instants and the closed-trade count (prior line 491)

~~~diff
@@ -26,6 +26,6 @@

       "",
-      "Economic events: NOT SUPPLIED - returns may omit",
-      "  distributions",
-      "Price basis: UNDECLARED - distribution double",
-      "  counting cannot be ruled out",
+      "Economic events not supplied. Returns may omit",
+      "  distributions.",
+      "Price basis undeclared. Distributions may be",
+      "  counted twice.",
       "",
@@ -46,4 +46,4 @@

       "",
-      "Economic events: NOT SUPPLIED - returns may omit distributions",
-      "Price basis: UNDECLARED - distribution double counting cannot be ruled out",
+      "Economic events not supplied. Returns may omit distributions.",
+      "Price basis undeclared. Distributions may be counted twice.",
       "",
~~~

### test-standard-metrics.R: the default calendar marker shows on plan, experiment and summary output through reopen (prior line 86)

~~~diff
@@ -18,3 +18,4 @@

       expect_length(line, 1L)
-      expect_identical(grepl("US equity daily (default)", line, fixed = TRUE), is.null(context), label = surface)
+      marker <- if (surface == "summary") "US equity daily, default" else "US equity daily (default)"
+      expect_identical(grepl(marker, line, fixed = TRUE), is.null(context), label = surface)
     }
~~~

### test-units-price-basis-and-universe.R: a bar-native experiment runs with an undeclared basis and shows it as undeclared (prior line 40)

~~~diff
@@ -14,3 +14,3 @@

   expect_false(corporate$price_basis_default)
-  expect_true(any(startsWith(utils::capture.output(print(bt)), "Price basis: UNDECLARED")))
+  expect_true(any(startsWith(utils::capture.output(print(bt)), "Price basis undeclared.")))
   expect_false(any(grepl("assumed default", utils::capture.output(print(bt)), fixed = TRUE)))
~~~

### test-valuation-and-terminal-outcomes.R: one refused member of a terminal group stops the whole group before any disposal (prior line 30)

~~~diff
@@ -17,3 +17,3 @@

   expect_match(paste(trimws(capture.output(print(bt))), collapse = " "),
-    "Terminal settlement could not proceed for B (terminal_settlement_unsupported).", fixed = TRUE)
+    "No supported settlement applied to B (terminal_settlement_unsupported).", fixed = TRUE)
   ledger <- ledgr::ledgr_results(bt, "ledger")
~~~

### test-valuation-and-terminal-outcomes.R: an increased long target without a permissible risk mark stops a counted pulse before execution (prior line 113)

~~~diff
@@ -15,3 +15,3 @@

   expect_match(paste(trimws(capture.output(print(bt))), collapse = " "),
-    "needs a permissible price (risk_mark_unavailable).", fixed = TRUE)
+    "Risk checks found no permitted price for a new or larger position in AAA (risk_mark_unavailable).", fixed = TRUE)
   expect_identical(completion$affected_instrument_ids, "AAA")
~~~

## Initial amendment review

Old line numbers are from the WS136 checkout at the start of this amendment.
Minus lines are the old text and plus lines are the replacement. Exact console
vectors extracted into the [display fixture](../../../tests/testthat/fixtures/result-displays/displays.txt)
are still compared as full vectors, including blank lines and continuations.
The fixture's case headers match the keys used by the replacement assertions.
These changes are for maintainer disposition before merge.

## test-completion-and-valuation-disclosure.R

### Topic setup (old line 1)

Added a rule witness in the existing case. Existing economic and stored-evidence expectations remain.

~~~diff
+ws136_display <- function(case) {
+  lines <- readLines(test_path("fixtures", "ws136-displays.txt"), encoding = "UTF-8")
+  start <- match(paste("@@", case), lines)
+  stopifnot(!is.na(start))
+  end <- match(TRUE, startsWith(lines[(start + 1L):length(lines)], "@@ "))
+  lines[seq.int(start + 1L, start + end - 1L)]
+}
+
~~~

### run info, reopened summaries and comparisons disclose timing conventions, and differing conventions are not comparable (old line 92 to 97)

C1 moves the printed timing convention and version to run info. Recorded values and comparison assertions stay in place.

~~~diff
-  summary_lines <- function(snapshot, run_id) {
-    reopened <- ledgr::ledgr_run_open(snapshot, run_id)
-    on.exit(close(reopened), add = TRUE)
-    trimws(utils::capture.output(summary(reopened)))
-  }
-  bar_summary <- summary_lines(bar_snapshot, "result")
+  bar_summary <- capture.output(print(ledgr::ledgr_run_info(bar_snapshot, "result")))
~~~

### run info, reopened summaries and comparisons disclose timing conventions, and differing conventions are not comparable (old line 99 to 100)

C1 moves the printed timing convention and version to run info. Recorded values and comparison assertions stay in place.

~~~diff
-  expect_false(any(startsWith(bar_summary, "Timing Version:")))
-  declared_summary <- summary_lines(declared_snapshot, "declared")
+  expect_true(any(grepl("^Timing Version:\\s+N/A$", bar_summary)))
+  declared_summary <- capture.output(print(ledgr::ledgr_run_info(declared_snapshot, "declared")))
~~~

### both first screens lead with the run status and show each contracted disclosure once (old line 188 to 273)

A/B/C1 use separate status, coverage and stop entries, capital at recorded valuation, grouped metrics, and focused routes.

~~~diff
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
~~~

### both first screens lead with the run status and show each contracted disclosure once (old line 275 to 307)

A/B/C1 use separate status, coverage and stop entries, capital at recorded valuation, grouped metrics, and focused routes.

~~~diff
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
~~~

### both first screens lead with the run status and show each contracted disclosure once (old line 321 to 446)

A/B/C1 use separate status, coverage and stop entries, capital at recorded valuation, grouped metrics, and focused routes.

~~~diff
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
~~~

### both first screens lead with the run status and show each contracted disclosure once (old line 451 to 472)

A/B/C1 use separate status, coverage and stop entries, capital at recorded valuation, grouped metrics, and focused routes.

~~~diff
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
~~~

### the overview keeps the valued period, stop and cash evidence in their own entries (old line 504)

A/B/C1 change all three exact transcripts and give the executable cash-refusal call its own entry.

~~~diff
+  objects <- list(bt, overview, completion)
~~~

### the overview keeps the valued period, stop and cash evidence in their own entries (old line 506 to 731)

A/B/C1 change all three exact transcripts and give the executable cash-refusal call its own entry.

~~~diff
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
~~~

### the overview keeps the valued period, stop and cash evidence in their own entries (old line 738 to 741)

A/B/C1 change all three exact transcripts and give the executable cash-refusal call its own entry.

~~~diff
-        at <- grep("^First cash refusal:", shown)
-        route <- which(shown == 'See ledgr_results(bt, "diagnostics").')
-        call_lines <- shown[seq.int(at, route - 1L)]
-        expect_identical(paste(trimws(call_lines), collapse = " "), entry)
+        start <- which(shown == "First cash refusal:") + 1L
+        finish <- start - 1L + match(TRUE, endsWith(shown[start:length(shown)], ")"))
+        call_lines <- shown[start:finish]
+        expect_identical(paste(c("First cash refusal:", trimws(call_lines)), collapse = " "), entry)
~~~

### the overview keeps the valued period, stop and cash evidence in their own entries (old line 744 to 747)

A/B/C1 change all three exact transcripts and give the executable cash-refusal call its own entry.

~~~diff
-        allowed <- if (nchar(argument, type = "width") > width) paste0("  ", argument) else character()
-        expect_true(all(over_width %in% allowed))
-        call <- sub("^First cash refusal: ", "", paste(call_lines, collapse = "\n"))
-        expect_identical(eval(parse(text = call)), expected)
+        expect_true(all(trimws(over_width) %in% argument))
+        expect_identical(eval(parse(text = call_lines)), expected)
~~~

### the overview keeps the valued period, stop and cash evidence in their own entries (old line 751 to 752)

A/B/C1 change all three exact transcripts and give the executable cash-refusal call its own entry.

~~~diff
-      route <- which(shown == 'summary(bt, what = "completion")')
-      expect_identical(eval(parse(text = shown[[route]])), completion)
+      route <- sub("^Use (summary.*[)]).*$", "\\1",
+        grep('^Use summary[(]bt, what = "completion"', shown, value = TRUE))
+      expect_identical(eval(parse(text = route)), completion)
~~~

### status formatting uses the equity bounds even when completion gives other bounds (old line 765 to 767)

A/B separate the status from the valued window. The independent valued endpoints stay exact. Added the unknown-code fallback witness.

~~~diff
-  line <- ledgr:::ledgr_backtest_overview_header("bounds", headline, completion, 120L)
-  expect_identical(line,
-    "bounds | INCOMPLETE (recorded_stop) 2020-01-01 09:30:07 to 2020-01-02 09:30:07 UTC")
+  expect_identical(ledgr:::ledgr_result_window(completion, headline$start_ts_utc, headline$end_ts_utc, 120L),
+    c("", "Requested    2020-01-05 09:30:07 to 2020-01-06 09:30:07 UTC",
+      "Valued       2020-01-01 09:30:07 to 2020-01-02 09:30:07 UTC"))
+  expect_identical(ledgr:::ledgr_result_stop(completion, ""), list(heading = "Run stopped", sentence = "Run stopped"))
~~~

### a clean overview shows DONE and zero cash refusals without routes (old line 776 to 777)

A/B/C1 make zero cash refusals silent and omit completed stop fields. General evidence routes remain discoverable.

~~~diff
-      expect_identical(shown[[1L]], "result | DONE 2020-01-01 to 2020-01-03 UTC")
-      expect_identical(shown[[2L]], "0 cash refusals (insufficient_cash)")
+      expect_identical(shown[1:2], c("result | DONE", "2020-01-01 to 2020-01-03 UTC"))
+      expect_length(grep("cash refusals", shown, fixed = TRUE), 0L)
~~~

### a clean overview shows DONE and zero cash refusals without routes (old line 782 to 784)

A/B/C1 make zero cash refusals silent and omit completed stop fields. General evidence routes remain discoverable.

~~~diff
-        expect_identical(grep("cash refusals (insufficient_cash)", output, fixed = TRUE, value = TRUE),
-                         "0 cash refusals (insufficient_cash)")
-        expect_false(any(grepl("WARNING:|ledgr_(run_explain|results)\\(", output)))
+        expect_length(grep("cash refusals (insufficient_cash)", output, fixed = TRUE), 0L)
+        expect_false(any(grepl("WARNING:|ledgr_run_explain", output)))
~~~

### a clean overview shows DONE and zero cash refusals without routes (old line 786)

A/B/C1 make zero cash refusals silent and omit completed stop fields. General evidence routes remain discoverable.

~~~diff
-          expect_match(grep("^Exposure Basis:", output, value = TRUE), "not applicable$")
+          expect_false(any(grepl("^  (Reason|Affected Exposure|Exposure Basis) ", output)))
~~~

### a summary lead keeps the stop, compact window, return basis and withheld metrics together (old line 808 to 894)

A/C1 move full completion evidence to the focused view and label it Valued. Exact endpoints and the zero-versus-unknown exposure distinction stay tested.

~~~diff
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
~~~

### a summary lead keeps the stop, compact window, return basis and withheld metrics together (old line 899 to 913)

A/C1 move full completion evidence to the focused view and label it Valued. Exact endpoints and the zero-versus-unknown exposure distinction stay tested.

~~~diff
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
-      }
-
+      expect_identical(shown, ws136_display(paste0("held-summary-", width)))
~~~

### a summary lead keeps the stop, compact window, return basis and withheld metrics together (old line 916)

A/C1 move full completion evidence to the focused view and label it Valued. Exact endpoints and the zero-versus-unknown exposure distinction stay tested.

~~~diff
-      expect_identical(focused[1:2], c("INCOMPLETE | Performance: incomplete", "0 cash refusals (insufficient_cash)"))
+      expect_identical(focused[1L], shown[1L])
+      expect_identical(co$run_id, bt$run_id)
~~~

### a summary lead keeps the stop, compact window, return basis and withheld metrics together (old line 927)

A/C1 move full completion evidence to the focused view and label it Valued. Exact endpoints and the zero-versus-unknown exposure distinction stay tested.

~~~diff
-          label <- tools::toTitleCase(window)
+          label <- if (window == "achieved") "Valued" else "Requested"
~~~

### a summary lead keeps the stop, compact window, return basis and withheld metrics together (old line 933 to 937)

A/C1 move full completion evidence to the focused view and label it Valued. Exact endpoints and the zero-versus-unknown exposure distinction stay tested.

~~~diff
-      expect_match(grep("^Last Fully Valued:", focused, value = TRUE), stamp("last_fully_valued_ts_utc"), fixed = TRUE)
-      expect_match(grep("^Last Executed:", focused, value = TRUE), "unknown$")
-      expect_match(grep("^Stop Reason:", focused, value = TRUE), "valuation_horizon_exhausted$")
-      expect_match(grep("^Affected IDs:", focused, value = TRUE), "AAA$")
-      expect_match(grep("^Exposure Basis:", focused, value = TRUE), "last_accepted_close_gross$")
+      expect_match(grep("^Last Fully Valued ", focused, value = TRUE), stamp("last_fully_valued_ts_utc"), fixed = TRUE)
+      expect_match(grep("^Last Executed ", focused, value = TRUE), "unknown$")
+      expect_match(grep("^  Reason ", focused, value = TRUE), "valuation_horizon_exhausted$")
+      expect_match(grep("^  Affected IDs:", focused, value = TRUE), "AAA$")
+      basis <- grep("^  Exposure Basis", focused)
+      expect_match(paste(trimws(focused[basis:(basis + 1L)]), collapse = " "), "Last accepted close (gross)", fixed = TRUE)
~~~

### a summary lead keeps the stop, compact window, return basis and withheld metrics together (old line 939)

A/C1 move full completion evidence to the focused view and label it Valued. Exact endpoints and the zero-versus-unknown exposure distinction stay tested.

~~~diff
-      expect_false(any(grepl("ledgr_(run_explain|results)\\(", focused)))
+      expect_false(any(grepl("ledgr_run_explain", focused, fixed = TRUE)))
~~~

### a summary lead keeps the stop, compact window, return basis and withheld metrics together (old line 947)

A/C1 move full completion evidence to the focused view and label it Valued. Exact endpoints and the zero-versus-unknown exposure distinction stay tested.

~~~diff
-  for (case in list(list(zero, "0"), list(unknown, "unknown"))) {
+  for (case in list(list(zero, "$0.00"), list(unknown, "unknown"))) {
~~~

### a summary lead keeps the stop, compact window, return basis and withheld metrics together (old line 949)

A/C1 move full completion evidence to the focused view and label it Valued. Exact endpoints and the zero-versus-unknown exposure distinction stay tested.

~~~diff
-    expect_identical(sub("^Affected Exposure: +", "", grep("^Affected Exposure:", shown, value = TRUE)), case[[2L]])
+    expect_identical(sub("^  Affected Exposure +", "", grep("^  Affected Exposure", shown, value = TRUE)), case[[2L]])
~~~

### focused completion wraps affected IDs without losing them (old line 974 to 975)

A indents the stop rows and displays the same IDs without loss.

~~~diff
-      at <- grep("^Affected IDs:", shown)
-      end <- grep("^Affected Exposure:", shown)
+      at <- grep("^  Affected IDs:", shown)
+      end <- grep("^  Affected Exposure", shown)
~~~

### focused completion wraps affected IDs without losing them (old line 977)

A indents the stop rows and displays the same IDs without loss.

~~~diff
-      entry[[1L]] <- sub("^Affected IDs:", "", entry[[1L]])
+      entry[[1L]] <- sub("^  Affected IDs:", "", entry[[1L]])
~~~

### the warning names both assumptions before the return and keeps declaring arguments below the lead (old line 1000)

B/C1 put the one-line warning and declaring arguments before any return in the new groups.

~~~diff
-      first_detail <- grep('exhausted = "freeze"', printed, fixed = TRUE)
+      first_detail <- grep("^  Frozen valuation:", printed)
~~~

### the warning names both assumptions before the return and keeps declaring arguments below the lead (old line 1006 to 1007)

B/C1 put the one-line warning and declaring arguments before any return in the new groups.

~~~diff
-      expect_lt(first_detail, grep("^Opening Cash:", printed))
-      expect_lt(grep("frozen_terminal_position", printed, fixed = TRUE), grep("^Opening Cash:", printed))
+      expect_lt(first_detail, grep("^Total Return ", printed))
+      expect_lt(grep("frozen_terminal_position", printed, fixed = TRUE), grep("^Total Return ", printed))
~~~

### the warning names both assumptions before the return and keeps declaring arguments below the lead (old line 1009 to 1013)

B/C1 put the one-line warning and declaring arguments before any return in the new groups.

~~~diff
-      end <- which(startsWith(shown, "Economic events:"))
-      lead <- shown[seq_len(end)]
-      expect_lte(length(lead), 8L)
-      expect_true(all(nzchar(lead)))
-      expect_lte(max(nchar(lead)), 80L)
~~~

### the warning names both assumptions before the return and keeps declaring arguments below the lead (old line 1015)

B/C1 put the one-line warning and declaring arguments before any return in the new groups.

~~~diff
+      details <- which(shown == "Assumption details:")
+      returns <- grep("^  Total Return ", shown)
~~~

### the warning names both assumptions before the return and keeps declaring arguments below the lead (old line 1016 to 1021)

B/C1 put the one-line warning and declaring arguments before any return in the new groups.

~~~diff
-      expect_lt(warning, grep("^Total Return:", shown))
-      expect_match(shown[warning], "frozen marks, assumed terminal outcomes", fixed = TRUE)
-      expect_identical(shown[end + 2L], "Assumption details:")
-      metrics <- grep("^Performance Metrics:", shown)
-      pre_metrics <- shown[seq.int(end + 1L, metrics - 1L)]
-      expect_true(any(grepl('exhausted = "freeze"', pre_metrics, fixed = TRUE)))
+      expect_lt(warning, details)
+      expect_lt(details, returns)
+      expect_match(paste(trimws(shown[warning:(details - 1L)]), collapse = " "),
+        "frozen marks, assumed terminal outcomes", fixed = TRUE)
+      pre_metrics <- shown[seq.int(details + 1L, returns - 1L)]
+      expect_true(grepl('exhausted = "freeze"', paste(trimws(pre_metrics), collapse = " "), fixed = TRUE))
~~~

### without completion evidence both prints show the recorded status and an unavailable cash count (old line 1047 to 1120)

A/B/C1 separate the recorded status and missing-evidence text while preserving the explicit unavailable count.

~~~diff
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
+    "Coverage of the requested period cannot be verified.", "unavailable cash refusals (insufficient_cash)"))
~~~

### without completion evidence both prints show the recorded status and an unavailable cash count (old line 1122 to 1199)

A/B/C1 separate the recorded status and missing-evidence text while preserving the explicit unavailable count.

~~~diff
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
~~~

### cash refusals count primary execution reasons on live and reopened runs (old line 1231 to 1555)

A/B/C1 group the console output. Exact transcripts, primary-reason diagnostics, the first refusal keys and the explanation result remain checked.

~~~diff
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
~~~

### cash refusals count primary execution reasons on live and reopened runs (old line 1579)

A/B/C1 group the console output. Exact transcripts, primary-reason diagnostics, the first refusal keys and the explanation result remain checked.

~~~diff
-      check_display <- function(display, object, expected_output) {
+      check_display <- function(display, object, view) {
~~~

### cash refusals count primary execution reasons on live and reopened runs (old line 1583)

A/B/C1 group the console output. Exact transcripts, primary-reason diagnostics, the first refusal keys and the explanation result remain checked.

~~~diff
-        expect_identical(lines, expected_output)
+        expect_identical(lines, ws136_display(paste(id, view, sep = "-")))
~~~

### cash refusals count primary execution reasons on live and reopened runs (old line 1586 to 1587)

A/B/C1 group the console output. Exact transcripts, primary-reason diagnostics, the first refusal keys and the explanation result remain checked.

~~~diff
-          call_lines <- grep("^First cash refusal: ", lines, value = TRUE)
-          call_lines[[1L]] <- sub("^First cash refusal: ", "", call_lines[[1L]])
+          start <- which(lines == "First cash refusal:") + 1L
+          finish <- start - 1L + match(TRUE, endsWith(lines[start:length(lines)], ")"))
+          call_lines <- lines[start:finish]
~~~

### cash refusals count primary execution reasons on live and reopened runs (old line 1595 to 1597)

A/B/C1 group the console output. Exact transcripts, primary-reason diagnostics, the first refusal keys and the explanation result remain checked.

~~~diff
-      check_display(print(bt), bt, expected_overview)
-      check_display(print(s), s, expected_summary)
-      check_display(print(co), co, expected_completion)
+      check_display(print(bt), bt, "overview")
+      check_display(print(s), s, "summary")
+      check_display(print(co), co, "completion")
~~~

## test-corporate-actions-and-valuation.R

### held refused facts count as unsupported while unheld facts only count as sealed refusals (old line 93)

Added a rule witness in the existing case. Existing economic and stored-evidence expectations remain.

~~~diff
+      expect_match(paste(trimws(capture.output(print(bt))), collapse = " "),
+        "The policy refused a corporate action on A (corporate_action_quantity_refused).", fixed = TRUE)
~~~

### frozen valuation discloses carried exposure and the worthless endpoint bound (old line 185)

Added a rule witness in the existing case. Existing economic and stored-evidence expectations remain.

~~~diff
-  expect_true(any(grepl("FROZEN", text, fixed = TRUE)))
+  expect_length(grep("^Valuation: FROZEN", text), 1L)
+  expect_length(grep("^Valuation: STALE", text), 1L)
~~~

### valuation refusal discloses stopped time and holdings without an assumption warning (old line 201)

B/C1 replace the STOPPED headline and retain prior stale marks on a stopped run.

~~~diff
-  expect_true(any(grepl("STOPPED", capture.output(print(bt)), fixed = TRUE)))
+  expect_output(print(bt), "Valuation stopped on 2020-01-03 16:00:00.", fixed = TRUE)
~~~

### valuation refusal discloses stopped time and holdings without an assumption warning (old line 203)

B/C1 replace the STOPPED headline and retain prior stale marks on a stopped run.

~~~diff
-    expect_false(any(grepl("Valuation: (CURRENT|STALE|FROZEN)", capture.output(printer(bt)))))
+    output <- capture.output(printer(bt))
+    expect_false(any(grepl("Valuation: (CURRENT|FROZEN)", output)))
+    expect_length(grep("Valuation: STALE", output, fixed = TRUE), 1L)
~~~

### cash refusal stops at the effective pulse without posting the dividend (old line 264)

Added a rule witness in the existing case. Existing economic and stored-evidence expectations remain.

~~~diff
+    expect_match(paste(trimws(capture.output(print(bt))), collapse = " "),
+      "The policy refused a corporate-action cash settlement for", fixed = TRUE)
~~~

### terminal mark refusal prints only STOPPED and assumed terminals warn before metrics (old line 320)

B/C1 identify a terminal-mark stop in the stop block, and still rule out nonexistent prior stale or frozen marks on this fixture.

~~~diff
-        expect_equal(sum(grepl("Valuation: STOPPED", output, fixed = TRUE)), 1)
+        expect_length(grep("^Valuation stopped on 2020-01-02 16:00:00[.]$", output), 1L)
+        expect_match(paste(trimws(output), collapse = " "),
+          "The terminal outcome of A needs a permissible price (terminal_mark_unavailable).", fixed = TRUE)
~~~

### clean and settlement-only results do not warn and bar-native output omits valuation (old line 351)

C1 introduces a Warnings section. The test still rules out assumption warnings.

~~~diff
-      expect_false(any(grepl("WARNING|Warning|Assumption", output)))
+      expect_false(any(grepl("^WARNING:|Assumption details:", output)))
~~~

## test-persistence-completion-evidence.R

### incomplete terminal evidence reopens and repeats unchanged without replay (old line 108)

A uses the run ID and recorded status followed by the two missing-evidence sentences and unavailable count.

~~~diff
-        c("INCOMPLETE | Performance: unavailable", "unavailable cash refusals (insufficient_cash)"))
+        c("prefix | INCOMPLETE", "", "Completion evidence unavailable.",
+          "Coverage of the requested period cannot be verified.", "unavailable cash refusals (insufficient_cash)"))
~~~

### a stopped intraday rotation reopens on the sealed bar axis without repairing a damaged prefix (old line 238)

Added a rule witness in the existing case. Existing economic and stored-evidence expectations remain.

~~~diff
+  expect_identical(ledgr:::ledgr_result_stop_block(completion, 120L),
+    c("", "Recorded cash did not reconcile. No stop time is recorded (affordability_reconciliation_failed)."))
~~~

### a stop on the first pulse persists typed empty equity without an invented valuation (old line 279 to 287)

A/B/C1 state that no valuation was possible, retain the requested endpoints, and omit the Valued row.

~~~diff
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
+      expect_identical(grep("^No portfolio valuation was possible[.]$", shown, value = TRUE),
+        "No portfolio valuation was possible.")
+      expect_length(grep("^Valued ", shown), 0L)
+      expect_length(grep('^Use summary[(]bt, what = "completion"[)]', shown), 1L)
~~~

### a stop on the first pulse persists typed empty equity without an invented valuation (old line 291 to 297)

A/B/C1 state that no valuation was possible, retain the requested endpoints, and omit the Valued row.

~~~diff
-      expect_identical(grep("^Window:", summary_lines, value = TRUE),
-        "Window: unknown to unknown UTC; requested window differs")
-      evidence <- grep("^  Requested Window:", summary_lines, value = TRUE)
-      expect_match(evidence, paste(format(requested, "%Y-%m-%dT%H:%M:%SZ", tz = "UTC"),
-                                   collapse = " to "), fixed = TRUE)
-      expect_identical(trimws(grep("^  Achieved Window:", summary_lines, value = TRUE)),
-                       "Achieved Window:  unknown to unknown")
+      focused <- capture.output(print(completion))
+      for (lines in list(shown, summary_lines, focused)) {
+        expect_identical(grep("^No portfolio valuation was possible[.]$", lines, value = TRUE),
+          "No portfolio valuation was possible.")
+        expect_length(grep("^Valued ", lines), 0L)
+        requested_text <- paste(trimws(lines), collapse = " ")
+        for (endpoint in format(requested, "%Y-%m-%d %H:%M:%S", tz = "UTC")) {
+          expect_match(requested_text, endpoint, fixed = TRUE)
+        }
+      }
~~~

## test-plan-and-result-disclosure.R

### results disclose assumed session knowledge and mark defaults by value (old line 63 to 67)

B retains the assumed-knowledge line. B/C1 put the horizon and history policy in focused valuation.

~~~diff
-  expect_output(print(bt), "Point in time:", fixed = TRUE)
-  expect_output(print(bt), "valuation stale-mark horizon 5 sessions (default)", fixed = TRUE)
-  expect_output(print(bt), "History policy:", fixed = TRUE)
-  expect_output(print(summary(bt)), "History Policy", fixed = TRUE)
-  expect_output(print(summary(bt)), "Stale-mark horizon:", fixed = TRUE)
+  expect_output(print(bt), "Assumption-backed facts: sessions (knowledge assumed effective)", fixed = TRUE)
+  expect_output(print(v), "History Policy", fixed = TRUE)
+  expect_output(print(v), "Stale-mark horizon:          5 sessions (default)", fixed = TRUE)
~~~

### results disclose assumed session knowledge and mark defaults by value (old line 77)

B retains the assumed-knowledge line. B/C1 put the horizon and history policy in focused valuation.

~~~diff
-  expect_output(print(two), "valuation stale-mark horizon 2 sessions (declared)", fixed = TRUE)
+  expect_output(print(summary(two, what = "valuation")), "2 sessions (declared)", fixed = TRUE)
~~~

### results disclose assumed session knowledge and mark defaults by value (old line 79 to 82)

B retains the assumed-knowledge line. B/C1 put the horizon and history policy in focused valuation.

~~~diff
-    for (case in list(list(bt, "5 sessions (default)"), list(two, "2 sessions (declared)"))) {
-      shown <- withr::with_options(list(width = width), capture.output(print(case[[1L]])))
-      entry <- shown[seq.int(grep("^Point in time:", shown), grep("^History policy:", shown) - 1L)]
-      expect_match(paste(trimws(entry), collapse = " "), paste("valuation stale-mark horizon", case[[2L]]), fixed = TRUE)
+    for (run in list(bt, two)) {
+      shown <- withr::with_options(list(width = width), capture.output(print(run)))
+      at <- grep("^Assumption-backed facts:", shown)
+      expect_length(at, 1L)
+      through <- at - 2L + match("", shown[at:length(shown)])
+      expect_identical(paste(trimws(shown[at:through]), collapse = " "),
+        "Assumption-backed facts: sessions (knowledge assumed effective)")
~~~

### results name a membership universe and show no assumption label when every applied fact is evidenced (old line 96)

B removes routine point-in-time and execution lines from the exact overview blocks. Universe and absent assumption labels are checked on focused valuation.

~~~diff
-    summarized <- utils::capture.output(summary(bt))
+    summarized <- utils::capture.output(print(v))
+    expect_match(grep("^  Universe:", summarized, value = TRUE),
+      if (is.character(universe)) "fixed basket (the snapshot\u0027s membership facts are not applied)" else "membership rule \u0027U\u0027", fixed = TRUE)
~~~

### results name a membership universe and show no assumption label when every applied fact is evidenced (old line 98 to 137)

B removes routine point-in-time and execution lines from the exact overview blocks. Universe and absent assumption labels are checked on focused valuation.

~~~diff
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
~~~

### results name a membership universe and show no assumption label when every applied fact is evidenced (old line 139 to 143)

B removes routine point-in-time and execution lines from the exact overview blocks. Universe and absent assumption labels are checked on focused valuation.

~~~diff
-        "Opening Cash: $100.00",
-        "Final Equity: $100.00",
-        "Total Return: 0.00%",
-        "Max Drawdown: 0.00%",
-        "Closed Trades: 0",
+        "Initial Equity         $100.00",
+        "Final Equity           $100.00",
~~~

### results name a membership universe and show no assumption label when every applied fact is evidenced (old line 145 to 152)

B removes routine point-in-time and execution lines from the exact overview blocks. Universe and absent assumption labels are checked on focused valuation.

~~~diff
-        if (width == 48L) {
-          c(
-            "Economic events: NOT SUPPLIED - returns may omit",
-            "  distributions"
-          )
-        } else {
-          "Economic events: NOT SUPPLIED - returns may omit distributions"
-        },
+        "Total Return              0.00%",
+        "Annualized Return         0.00%",
+        "Max Drawdown              0.00%",
+        "Sharpe Ratio            N/A",
+        "",
+        "Closed Trades             0",
+        "",
+        "Economic events: NOT SUPPLIED - returns may omit",
+        "  distributions",
~~~

### results name a membership universe and show no assumption label when every applied fact is evidenced (old line 154 to 177)

B removes routine point-in-time and execution lines from the exact overview blocks. Universe and absent assumption labels are checked on focused valuation.

~~~diff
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
~~~

### results name a membership universe and show no assumption label when every applied fact is evidenced (old line 179 to 198)

B removes routine point-in-time and execution lines from the exact overview blocks. Universe and absent assumption labels are checked on focused valuation.

~~~diff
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
+        "Use summary(bt) for metrics and evidence."
+      ) else c(
+        "2020-01-01 16:00:00 to 2020-01-04 16:00:00 UTC",
~~~

### results name a membership universe and show no assumption label when every applied fact is evidenced (old line 200 to 201)

B removes routine point-in-time and execution lines from the exact overview blocks. Universe and absent assumption labels are checked on focused valuation.

~~~diff
-        "Use summary(bt) for metrics and evidence"
-      )
+        "Initial Equity         $100.00",
+        "Final Equity           $100.00",
+        "",
+        "Total Return              0.00%",
+        "Annualized Return         0.00%",
+        "Max Drawdown              0.00%",
+        "Sharpe Ratio            N/A",
+        "",
+        "Closed Trades             0",
+        "",
+        "Economic events: NOT SUPPLIED - returns may omit distributions",
+        "Price basis: split_adjusted (declared)",
+        "",
+        "Use summary(bt) for metrics and evidence."
+      ))
~~~

### bar-native results, experiments and plans disclose their clock and no history policy (old line 232)

B removes the execution clock from the overview. C1 keeps it in the summary.

~~~diff
-    print = "^Execution Clock:\\s+bar_native$", summary = "^Execution Clock:\\s+bar_native$")
+    summary = "^Execution Clock:\\s+bar_native$")
~~~

### bar-native results, experiments and plans disclose their clock and no history policy (old line 234)

B removes the execution clock from the overview. C1 keeps it in the summary.

~~~diff
-    expect_true(any(grepl(clock[[surface]], outputs[[surface]])), label = surface)
+    if (surface == "print") {
+      expect_false(any(grepl("^Execution Clock:", outputs[[surface]])))
+    } else {
+      expect_true(any(grepl(clock[[surface]], outputs[[surface]])), label = surface)
+    }
~~~

### outer schedules disclose decision and skip counts while inner due queries leave callbacks on every pulse (old line 254 to 255)

B/C1 move the same decision and skip counts and schedule label to run info.

~~~diff
-  expect_output(print(bt), "Decision pulses: 2; scheduled skips: 2", fixed = TRUE)
-  expect_output(print(bt), "Strategy schedule: explicit dates (2)", fixed = TRUE)
~~~

### outer schedules disclose decision and skip counts while inner due queries leave callbacks on every pulse (old line 257 to 261)

B/C1 move the same decision and skip counts and schedule label to run info.

~~~diff
-    shown <- withr::with_options(list(width = width), utils::capture.output(print(bt)))
-    expect_identical(grep("^(Strategy schedule:|Decision pulses:)", shown, value = TRUE),
-      c("Strategy schedule: explicit dates (2)", "Decision pulses: 2; scheduled skips: 2"))
-    expect_lt(which(startsWith(shown, "Economic events:")), which(startsWith(shown, "Strategy schedule:")))
-    expect_lt(which(startsWith(shown, "Decision pulses:")), which(startsWith(shown, "Metric Calendar:")))
+    for (shown in withr::with_options(list(width = width),
+      list(capture.output(print(bt)), capture.output(print(summary(bt)))))) {
+      expect_length(grep("^(Strategy schedule:|Decision pulses:)", shown), 0L)
+    }
~~~

### outer schedules disclose decision and skip counts while inner due queries leave callbacks on every pulse (old line 263 to 265)

B/C1 move the same decision and skip counts and schedule label to run info.

~~~diff
-  expect_output(print(summary(bt)), "Decision pulses: 2; scheduled skips: 2", fixed = TRUE)
-  expect_output(print(summary(bt)), "Strategy schedule: explicit dates (2)", fixed = TRUE)
-  expect_output(print(ledgr::ledgr_run_info(snapshot, bt$run_id)), "Strategy schedule:", fixed = TRUE)
+  info <- capture.output(print(ledgr::ledgr_run_info(snapshot, bt$run_id)))
+  expect_identical(grep("^(Strategy schedule:|Decision pulses:)", info, value = TRUE),
+    c("Strategy schedule: explicit dates (2)", "Decision pulses: 2; scheduled skips: 2"))
~~~

## test-result-reads-and-explanations.R

### the print headline states an intraday period in full UTC instants and the closed-trade count (old line 503 to 513)

B gives status and intraday endpoints separate lines, adds two metrics, and raises the same cadence warning. The whole-block comparison and exact closed-trade witness stay.

~~~diff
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
~~~

### the print headline states an intraday period in full UTC instants and the closed-trade count (old line 515 to 519)

B gives status and intraday endpoints separate lines, adds two metrics, and raises the same cadence warning. The whole-block comparison and exact closed-trade witness stay.

~~~diff
-      "Opening Cash: $100.00",
-      "Final Equity: $102.00",
-      "Total Return: 2.00%",
-      "Max Drawdown: 0.00%",
-      "Closed Trades: 1",
+      "Initial Equity         $100.00",
+      "Final Equity           $102.00",
~~~

### the print headline states an intraday period in full UTC instants and the closed-trade count (old line 521 to 533)

B gives status and intraday endpoints separate lines, adds two metrics, and raises the same cadence warning. The whole-block comparison and exact closed-trade witness stay.

~~~diff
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
~~~

### the print headline states an intraday period in full UTC instants and the closed-trade count (old line 535 to 554)

B gives status and intraday endpoints separate lines, adds two metrics, and raises the same cadence warning. The whole-block comparison and exact closed-trade witness stay.

~~~diff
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
~~~

### the print headline states an intraday period in full UTC instants and the closed-trade count (old line 556)

B gives status and intraday endpoints separate lines, adds two metrics, and raises the same cadence warning. The whole-block comparison and exact closed-trade witness stay.

~~~diff
-      "Use summary(bt) for metrics and evidence"
+      "Economic events: NOT SUPPLIED - returns may omit",
+      "  distributions",
+      "Price basis: UNDECLARED - distribution double",
+      "  counting cannot be ruled out",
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
+      "Economic events: NOT SUPPLIED - returns may omit distributions",
+      "Price basis: UNDECLARED - distribution double counting cannot be ruled out",
+      "",
+      "Use summary(bt) for metrics and evidence."
~~~

### the print headline states an intraday period in full UTC instants and the closed-trade count (old line 558)

B gives status and intraday endpoints separate lines, adds two metrics, and raises the same cadence warning. The whole-block comparison and exact closed-trade witness stay.

~~~diff
-    lines <- withr::with_options(list(width = width), utils::capture.output(print(bt)))
+    expect_warning(lines <- withr::with_options(list(width = width), utils::capture.output(print(bt))),
+      class = "ledgr_metric_context_cadence_mismatch")
~~~

### the print headline states an intraday period in full UTC instants and the closed-trade count (old line 560)

B gives status and intraday endpoints separate lines, adds two metrics, and raises the same cadence warning. The whole-block comparison and exact closed-trade witness stay.

~~~diff
-    expect_identical(sub("^Closed Trades:\\s+", "", grep("^Closed Trades:", lines, value = TRUE)), "1")
+    expect_identical(sub("^Closed Trades +", "", grep("^Closed Trades ", lines, value = TRUE)), "1")
+    expect_warning(metrics <- ledgr::ledgr_compute_metrics(bt), class = "ledgr_metric_context_cadence_mismatch")
+    expect_identical(trimws(sub("^Annualized Return +", "", grep("^Annualized Return ", lines, value = TRUE))),
+      sprintf("%.2f%%", metrics$annualized_return * 100))
+    expect_identical(trimws(sub("^Sharpe Ratio +", "", grep("^Sharpe Ratio ", lines, value = TRUE))),
+      sprintf("%.2f", metrics$sharpe_ratio))
~~~

### selected display columns preserve order and summary leaves stored evidence untouched (old line 762)

C1 puts further evidence routes below the metrics. The persistent-equity assertion remains.

~~~diff
-  evidence <- grep("Evidence", output)
+  evidence <- grep("^Further details:", output)
~~~

### summary returns a visible value whose focused reads are its components, live and reopened (old line 779)

C1 adds only capital to the expected summary field list. The live/reopened comparison adds display parity.

~~~diff
-  fields <- c("run_id", "metrics", "withheld", "withheld_reason", "completion", "valuation", "actions", "sizing",
+  fields <- c("run_id", "metrics", "capital", "withheld", "withheld_reason", "completion", "valuation", "actions", "sizing",
~~~

### summary returns a visible value whose focused reads are its components, live and reopened (old line 816)

C1 adds only capital to the expected summary field list. The live/reopened comparison adds display parity.

~~~diff
+    show <- function(width) withr::with_options(list(width = width), list(
+      capture.output(print(bt)), capture.output(print(s)), capture.output(print(s$completion))))
+    displays <- lapply(c(48L, 80L, 120L), show)
+    if (reopen) expect_identical(displays, live_displays) else live_displays <- displays
~~~

## test-standard-metrics.R

### the default calendar marker shows on plan, experiment, run and summary output through reopen (old line 86)

B moves routine calendar text out of the overview. The experiment, plan and summary still disclose the default marker.

~~~diff
-test_that("the default calendar marker shows on plan, experiment, run and summary output through reopen", {
+test_that("the default calendar marker shows on plan, experiment and summary output through reopen", {
~~~

### the default calendar marker shows on plan, experiment, run and summary output through reopen (old line 98)

B moves routine calendar text out of the overview. The experiment, plan and summary still disclose the default marker.

~~~diff
-      run = utils::capture.output(print(reopened)), summary = utils::capture.output(summary(reopened)))
+      summary = utils::capture.output(summary(reopened)))
~~~

### the default calendar marker shows on plan, experiment, run and summary output through reopen (old line 100)

B moves routine calendar text out of the overview. The experiment, plan and summary still disclose the default marker.

~~~diff
-    lines <- c(experiment = "Metrics:", plan = "Metrics:", run = "Metric Calendar:", summary = "Annualization:")
+    lines <- c(experiment = "Metrics:", plan = "Metrics:", summary = "Annualization:")
~~~


## New stop witnesses

The existing terminal-settlement-unsupported and risk-mark-unavailable
fixtures in test-valuation-and-terminal-outcomes.R now also assert the
printed stop wording. Their previous economic and refusal assertions are
unchanged.

## Saved values across widths

test-result-reads-and-explanations.R, a saved summary prints offline and unchanged after its store is renamed, old lines 860 to 894. A and C1 retain exact offline equality and the forbidden-connection check across all supported widths.

~~~diff
@@ -3,3 +3,5 @@

   s <- summary(bt)
-  before <- capture.output(print(s))
+  widths <- c(48L, 80L, 120L)
+  display_at <- function(object, width) withr::with_options(list(width = width), capture.output(print(object)))
+  before <- lapply(widths, function(width) display_at(s, width))
   saved <- tempfile(fileext = ".rds")
@@ -7,3 +9,3 @@

   completion <- summary(bt, what = "completion")
-  completion_before <- capture.output(print(completion))
+  completion_before <- lapply(widths, function(width) display_at(completion, width))
   saved_completion <- tempfile(fileext = ".rds")
@@ -14,4 +16,5 @@

   expect_error(summary(bt), class = "ledgr_store_rebuild_required")
-  expect_identical(capture.output(print(s)), before)
-  expect_identical(capture.output(print(readRDS(saved))), before)
+  withr::local_options(width = 80L)
+  expect_identical(capture.output(print(s)), before[[2L]])
+  expect_identical(capture.output(print(readRDS(saved))), before[[2L]])
   calls <- 0L
@@ -20,5 +23,9 @@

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
~~~
