# Run in the capture directory. These are editorial layouts for these fixtures only.
a <- readRDS("batch.rds")
b <- readRDS("interactive.rds")
now <- a$current[["80"]]
for (w in names(a$current)) {
  changed <- names(Filter(Negate(isTRUE), Map(identical, a$current[[w]], b$current[[w]])))
  stopifnot(all(changed %in% "sweep"),
            identical(a$current[[w]]$sweep[-1], b$current[[w]]$sweep[-1]))
}
row <- a$rows
reason <- c(insufficient_cash = "Insufficient cash", no_target_change = "Target unchanged",
            final_pulse_no_execution = "Final pulse, no execution")
outcome <- c(filled = "Filled", no_action = "No action", no_fill = "No fill")
stamp <- function(x) {
  intraday <- any(as.numeric(x) %% 86400 != 0, na.rm = TRUE)
  format(x, if (intraday) "%Y-%m-%d %H:%M:%S" else "%Y-%m-%d", tz = "UTC")
}
card <- function(x) {
  stopifnot(nrow(x) == 1, x$execution_outcome %in% names(outcome))
  title <- paste(x$instrument_id, " | ", outcome[x$execution_outcome], sep = "")
  if (nchar(title) > 48)
    title <- c(sub("_ACCUMULATION", "\n_ACCUMULATION", x$instrument_id),
               outcome[x$execution_outcome])
  field <- function(k, v) sprintf("  %-18s %s", k, v)
  qty <- function(k,v) field(k, sprintf("%12s", format(v, trim = TRUE, digits = 8)))
  t <- stamp(c(x$ts_utc, x$execution_ts_utc))
  risk <- x$target_before_risk != x$target_after_risk
  c(title,
    if (!is.na(x$execution_reason) && nzchar(x$execution_reason))
      field("Reason", reason[x$execution_reason]),
    "", field("Decision (UTC)", t[1]),
    if (!is.na(t[2])) field(if (x$execution_outcome == "filled") "Execution (UTC)" else "Attempt (UTC)", t[2])
    else if (x$execution_outcome != "no_action") field("Attempt", "None recorded"),
    "", qty("Position before", x$quantity),
    if (risk) qty("Strategy target", x$target_before_risk),
    qty(if (risk) "After risk checks" else "Target position", x$target_after_risk),
    qty("Position after", x$resulting_position))
}
history <- function(x, width) {
  old <- options(width = 240)
  on.exit(options(old))
  y <- head(x, 8)
  tt <- stamp(c(y$ts_utc, y$execution_ts_utc))
  tt[is.na(tt)] <- "-"
  k <- seq_len(nrow(y))
  times <- data.frame(Decision = tt[k], Attempt = tt[k + length(k)])
  result <- data.frame(Outcome = unname(outcome[y$execution_outcome]),
                       Target = y$target_after_risk, Held = y$resulting_position)
  why <- unname(reason[y$execution_reason])
  tab <- function(z) trimws(capture.output(print(z, row.names = FALSE)), "right")
  lines <- tab(cbind(times, result, Reason = why))
  if (max(nchar(lines)) > width) {
    lines <- tab(cbind(times, result))
    if (max(nchar(lines)) > width)
      lines <- c(tab(times), "", tab(result))
    lines <- c(lines, if (length(unique(why)) == 1) paste("Reason", unique(why)) else paste("Row", k, why))
  }
  c(paste(y$instrument_id[1], "|", nrow(x), "decisions (UTC)"),
    if (nrow(x) > 8) "1099 no action, 158 filled, 3 no fill",
    "", lines, if (nrow(x) > 8) paste(nrow(x)-8, "more decisions"),
    "All rows and fields   tibble::as_tibble(x)")
}
# Fixture-specific copy set alongside the complete captured output below.
# No store access, parsing print output or changes to ledgr objects.
overview <- c(
  "first_run | DONE   2018-01-01 to 2022-10-28 UTC",
  "16 cash refusals (insufficient_cash)",
  "",
  "  Opening cash        $10,000.00",
  "  Final equity        $18,764.75",
  "  Total return            87.65%",
  "  Max drawdown            -7.08%",
  "  Closed trades              728",
  "",
  "First refusal",
  '  ledgr_run_explain(bt, "DEMO_08",',
  '                    "2020-04-22")',
  '  Diagnostics    ledgr_results(bt,',
  '                   "diagnostics")',
  "",
  "Economic events NOT SUPPLIED",
  "  Returns may omit distributions.",
  "Price basis UNDECLARED",
  "  Distributions could be counted twice.",
  "",
  "Execution clock     bar_native",
  "Final invested      98.60% (actual exposure)",
  "Pooled sizing       N/A",
  "Sizing intent unavailable (raw quantities)",
  "Metric calendar     US equity daily (default)",
  "  252 days/year x 1 bar/day = 252 bars/year",
  "",
  "Metrics and evidence   summary(bt)")
completion <- c(
  "DONE | Complete performance",
  "16 cash refusals (insufficient_cash)", "",
  "UTC            From          Through",
  "  Requested    2018-01-01    2022-10-28",
  "  Achieved     2018-01-01    2022-10-28",
  "  Last fully valued          2022-10-28",
  "  Last executed              2022-10-27", "",
  "Stop reason           None",
  "Affected IDs          None recorded",
  "Affected exposure     Unknown",
  "Exposure basis        Unknown", "", overview[10:14])
saved <- c("first_run | DONE   2018-01-01 to 2022-10-28 UTC",
           "Return for requested window   87.65%",
           overview[2], overview[10:14], "", overview[16:17], now$full[-(1:8)])
proposed <- list(
  "first-run" = overview, missing = card(row$missing1), bought = card(row$bought1),
  "trade-around" = card(row[["trade-around1"]]), "full-report" = saved,
  "trace-request" = capture.output(print(as.data.frame(row[["trace-request1"]]), row.names = FALSE)),
  reverse = list(card(row[["reverse-lookup1"]]), card(row[["reverse-lookup2"]])),
  "check-window" = completion, "find-refusals" = history(row[["find-refusals1"]], 80))
saveRDS(proposed, "proposed.rds")
# Scratch copies only. The preview label is visible even with code folded.
# Keep the actual output of all expressions outside the nominated examples.
if (dir.exists("vignettes")) {
  for (n in c("quickstart","strategy-authoring-tools","metrics-and-accounting")) {
    src <- readLines(file.path(drafts, paste0(n, ".qmd")), encoding = "UTF-8")
    setup <- c("", paste0("**Proposed console layout** | [Current output](", n,
                          ".html) | [Gallery](gallery.html)"), "",
               "```{r}", "#| include: false",
               'layouts <- readRDS(if (file.exists("proposed.rds")) "proposed.rds" else "../proposed.rds")',
               "knitr::opts_chunk$set(render = function(x, options, ...) {",
               "  use <- inherits(x, c('ledgr_backtest', 'ledgr_run_explanation',",
               "                       'ledgr_run_completion', 'ledgr_backtest_summary'))",
               "  lines <- layouts[[options$label]]",
               "  if (options$label == 'reverse-lookup' && use)",
               "    lines <- layouts$reverse[[if (is.na(x$execution_ts_utc)) 2 else 1]]",
               "  if (use && !is.null(lines)) {",
               "    cat(lines, sep = '\\n')",
               "    return(invisible(NULL))",
               "  }",
               "  knitr::knit_print(x, options = options, ...)",
               "})", "```")
    copy <- append(src, setup, which(src == "---")[2])
    writeLines(copy, file.path("vignettes", paste0(n,"-proposal.qmd")), useBytes = TRUE)
  }
}
sink("gallery.md")
p <- function(...) cat(..., "\n\n", sep = "")
block <- function(x) p("~~~text\n", paste(x, collapse = "\n"), "\n~~~")
fold <- function(label, x) {
  p("<details>\n<summary>", label, "</summary>")
  block(x)
  p("</details>")
}
pair <- function(key, copy, w = "80", label = "Proposed", hide = FALSE) {
  actual <- a$current[[w]][[key]]
  if (hide) fold(paste("Current at", w, "columns"), actual)
  else { p("**Current at ", w, " columns**"); block(actual) }
  p("**", label, "**")
  block(copy)
}
p("# What happened to my order?")
p("**For visual acceptance.** Start with the two decisions. The proposed displays are text studies, never package results. In the private ZIP compare the Quickstart, Portfolio Targets and Reading a Run proposals with the current versions.")
p("**First priority** Give a complete single row a starting position, a clear outcome and two distinct times when present. Protect reasons at narrow widths. Honour explicit selections. **Next** Make refusals easy to find in a finished run and show readable snapshot dates. **Optional** Align focused reports and pulse labels. Keep sweep and walk-forward semantics and displays.")
p("## Quickstart")
p("### Why did we end with nothing?")
p("At 80 columns both endpoints of the request matter. The current row only shows where we ended. At 48 even the explanation for the refusal is cut off.")
pair("missing1", proposed$missing)
fold("Current at 48 columns", a$current[["48"]]$missing1)
fold("Current at 120 columns", a$current[["120"]]$missing1)
p("Use the same compact block at all three widths. ISO dates keep console and history consistent. UTC applies to both times. On daily bars the date identifies a bar, without claiming an exact market opening hour.")
p("### Did the other purchase go through?")
pair("bought1", proposed$bought)
p("The card establishes the position change. Terms come from the separate fill lookup. Keep its ordinary R output.")
block(now$purchase1)
p("### Did the run finish despite the refusals?")
p("This is the first print in the lesson. The old label column pushes values far away and the calendar runs past 100 characters. Keep the two warnings and a copyable route to the first refusal. The first refusal in the portfolio concerns a different instrument.")
pair("first-run1", overview)
p("### Which data did I use?")
p("Typing snapshot is an extra check. Epoch seconds make the date range hard to recognise. Preserve verification scope and connection state.")
pair("snapshot", c("prices | Snapshot", "  2018-01-01 to 2022-10-28 UTC",
  "  12,600 bars across 10 instruments", "", "  Hash rule 6 verified in this process",
  "  Database     <temporary file>", "  Connection   Closed, opens on demand"))
p("## Strategy Basics and Portfolio Targets")
p("### What could the rule see?")
p("Keep named vectors together and the existing target print. The optional pulse print uses Daxis and a plural for one feature. Name the instrument count and align balances without assuming a currency.")
block(c(now[["try-one1"]], now[["try-one2"]], now[["try-one3"]], "", now$pipeline1))
pair("pulse", c("Pulse | 2018-01-26 00:00:00 UTC", "  Universe       DEMO_01, DEMO_02",
 "  Instruments    2", "  Feature count  1", "  State          None", "",
"  Cash             10,000.00", "  Equity           10,000.00", "  Nonzero holdings         0"))
p("### Did we buy eleven shares?")
block(now$additional1)
p("The earlier table gives desired holdings. The starting two shares explain why the fill is for nine. Keep the fill and account reads separate.")
pair("trade-around1", proposed[["trade-around"]])
block(c(now[["trade-around2"]], now[["trade-around3"]]))
p("## Reading a Run")
p("### Which decisions failed?")
p("Keep one row per decision. Target is after risk and Held is the resulting position. Keep the route to all fields on histories, once. For a single decision teach the route in help and the article instead of repeating it.")
pair("find-refusals1", proposed[["find-refusals"]])
pair("find-refusals1", history(row[["find-refusals1"]], 48), "48")
p("### What if I asked for just four columns?")
p("Avoid relabelling a selection. Use the actual field names, in order. At narrow widths allow the usual table continuation. Never infer a decision from a partial schema.")
selected <- function(x) capture.output(print(as.data.frame(x), row.names = FALSE))
pair("trace-request1", selected(row[["trace-request1"]]))
pair("chosen", selected(row$chosen))
pair("empty", c("No decisions in this result.", "Fields   names(x)"))
p("### How much history am I seeing?")
p("Keep the outcome tally over the entire history, first eight rows and remaining count. A dash means no recorded attempt. Check the first held position separately.")
pair("history", history(row$history, 120), "120", hide = TRUE)
pair("unchanged", card(row$unchanged))
p("### Does the result cover the requested period?")
p("Make the full report opening match the overview. Preserve the performance, trade, exposure, execution, sizing, completion and action detail verbatim below it.")
pair("full", head(saved, 11), label = "Proposed opening only", hide = TRUE)
p("In the focused read, align requested and achieved dates. Keep the last execution separate from the last valuation.")
pair("completion", completion)
p("### What can the figures tell me?")
p("The actions read starts as a list. A short interpretation before the same record would make missing inputs harder to confuse with zero events.")
pair("actions", overview[16:19], label = "Optional introduction before the unchanged list", hide = TRUE)
p("Raw share targets have no sizing intent coverage in this run. Group the unavailable measures together. Keep the actual exposure separate.")
pair("sizing", c("Sizing | Intent unavailable on 1,260 decisions",
 "  Final actual invested exposure    98.60%", "  At the final valued pulse", "",
 "Accepted decision mark | USD", "  Evidenced decisions (may overlap)  0",
 "  No sizing instruction              0", "  Rounded to zero                    0", "",
 "Coverage weighted by priced sizing exposure", "  Pooled, minimum and last          N/A",
 "Cross-decision sums (neither exposure nor P&L)", "  Requested, post-guard before floor,",
 "  rounded and rounding difference    NA"), hide = TRUE)
pair("valuation", now$valuation, label = "Keep the explicit reason")
p("## When a decision has no ordinary fill")
p("### Did risk prevent this purchase?")
p("The 25% cap reduced the request. The smaller target filled in full. Show both targets only when different. A subsequent unchanged fractional holding still needs that distinction.")
for (k in c("risk","fraction")) pair(k, card(row[[k]]))
p("### Did both legs execute?")
p("Same decision, two instruments and only one purchase. This is a partially completed rebalance. Neither row supplies evidence of a partial order fill. Keep seconds even when only the attempt needs them.")
for (k in c("paid","refusal")) pair(k, card(row[[k]]))
p("### Was there a next open?")
p("On the last pulse the clock ran out. Distinguish an absent attempt from a cash refusal. A long instrument ID should wrap intact.")
for (k in c("last","long")) pair(k, card(row[[k]]), "48")
pair("intraday", history(row$intraday, 80), "80")
p("## When a result needs a warning")
p("A valuation stop limits what the return measures. A freeze lets the run continue under an assumption. Lead with the distinction before any return, keeping the remaining evidence and existing warnings in full.")
pair("stopped", c("refuse | INCOMPLETE", "  valuation_horizon_exhausted",
 "  AAA has no permissible mark", "  2025-01-08 21:00:00 UTC", "",
 "Achieved prefix only", "  2025-01-06 21:00:00 UTC through",
 "  2025-01-07 21:00:00 UTC", "  Return 3.33%       Max drawdown 0.00%",
 '  summary(bt, what = "completion")'), label = "Proposed opening", hide = TRUE)
pair("prefix", c("INCOMPLETE | valuation_horizon_exhausted", "UTC | 2025-01-06 21:00:00 start",
 "  Requested end       2025-01-09 21:00:00", "  Achieved end        2025-01-07 21:00:00",
 "  Last fully valued   2025-01-07 21:00:00", "  Last executed       Unknown", "",
 "  Affected ID         AAA", "  Exposure            24",
 "  Basis               last_accepted_close_gross", "  Cash refusals       0 (insufficient_cash)",
 "  Performance         Incomplete"), hide = TRUE)
pair("frozen", c("WARNING | freeze completed with assumptions", now$frozen[4:5],
 "DONE | Check frozen marks before interpreting", '  summary(bt, what = "valuation")'),
 label = "Proposed opening, retain warning verbatim", hide = TRUE)
pair("marks", c("FROZEN | 1 holding for 1 session",
 "  Peak frozen value    24 (19.35% of equity)", "  At end                0 (0.00% of equity)"),
 label = "Proposed opening before the same policy detail", hide = TRUE)
p("## Research controls")
p("Is this a ranking, or just table order? Keep the sweep ordering warning, attempted population and explicit review criterion. In walk-forward the fold scores already sit together. Keep the failed training count, state policy, short-window warning and evidence routes. The long session ID can wrap in narrow consoles. No substantive redesign proposed.")
for (key in c("sweep","review1","walk")) {
  fold(paste("Current",key), now[[key]])
  fold("Proposed | keep", now[[key]])
}
p("## Evidence and handoff")
p("Private ledgr 0.3.0 at 3c64111e, Windows R 4.6.1. Rterm --ess and Rscript --vanilla, colour off, ASCII, widths 48, 80 and 120. Same prints except the generated sweep ID. Only trailing spaces and the temporary database path normalised. Saved summary and decision print identically after closure. Snapshot and pulse are extra inspections. The gap example follows the round-three inspection gallery. The two-leg case adds seconds and a binding cap.")
p("Use [capture.R](capture.R) in a fresh scratch directory with drafts set to the absolute WS12 draft path in both sessions. Then source [render.R](render.R) there. It writes the comparison and, with a scratch vignettes folder, three labelled copies for targeted pkgdown rendering. The cards and histories use returned rows. The larger headings and reports are fixture-specific copy set against the captured text. The local ZIP includes all six plain transcripts. There is no printer registration or change to a reader.")
p("Release lead | first assess print.ledgr_run_explanation in R/availability-results.R. Keep its exact schema test, selected order, multi-instrument IDs, UTC times, counts and full-data discovery. Map quantity, target_before_risk, target_after_risk and resulting_position separately. Use the existing time, width and wrapping conventions. Keep unknown values explicit. No price, fee, inferred fill quantity or new database read. Check the unconditional conversion route against WS119 and the inspection contract before moving it.")
p("Secondary surfaces are print.ledgr_backtest and its summary in R/backtest-results.R, completion in R/availability-results.R, valuation and sizing in R/valuation-summary.R and R/sizing-evidence.R, actions via list dispatch, snapshot and pulse in R/snapshot.R and R/pulse-snapshot.R. Preserve the full report and all qualifications. Leave target, sweep, review and walk-forward methods alone. Recheck the four opening articles and Experiment Store after any approved implementation. Await visual acceptance before proposing production work.")
sink()
writeLines(head(readLines("gallery.md"), -1L), "gallery.md")
