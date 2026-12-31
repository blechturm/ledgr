# Run from the package root with the intended installed build on R_LIBS.
# Capture actual S3 output at the three requested widths.
Sys.setenv(LEDGR_INTERNAL_DEBUG = "1", TZ = "UTC")
library(ledgr)
source(file.path("tests", "testthat", "helper-data.R"))

capture_cases <- function(out) {
  dir.create(out, recursive = TRUE, showWarnings = FALSE)
  widths <- c(48L, 80L, 120L)
  files <- file.path(out, paste0(widths, "-columns.txt"))
  for (file in files) writeLines(character(), file)
  replay <- new.env()
  definitions <- parse(file.path("dev", "audit", "cut58", "ws119", "gallery_replay.R"))
  for (definition in definitions) {
    if (is.call(definition) && identical(definition[[1L]], as.name("<-")) &&
        as.character(definition[[2L]]) %in% c("ws119_coverage", "ws119_run_screen", "ws119_first_screen")) {
      eval(definition, replay)
    }
  }
  gates <- controls <- list()
  show <- function(case, bt, focused_only = FALSE, show_actions = FALSE) {
    if (!focused_only) overview <- summary(bt)
    completion <- summary(bt, what = "completion")
    for (i in seq_along(widths)) {
      lines <- withr::with_options(list(width = widths[[i]]), c(
        paste("##", case), "",
        if (!focused_only) c("print(bt)", capture.output(print(bt)), "",
          "print(summary(bt))", capture.output(print(overview)), ""),
        'print(summary(bt, what = "completion"))', capture.output(print(completion)), "",
        if (show_actions) c('print(summary(bt, what = "actions"))',
          capture.output(print(overview$actions)), "")
      ))
      cat(lines, file = files[[i]], append = TRUE, sep = "\n")
      if (widths[[i]] == 80L && !focused_only) {
        views <- list(overview = capture.output(print(bt)), summary = capture.output(print(overview)))
        for (view in names(views)) {
          summary_view <- view == "summary"
          assumptions <- ledgr:::ledgr_result_assumption_report(overview$valuation, overview$actions)
          expected <- list(run_id = bt$run_id, status = completion$completion_status,
            summary_view = summary_view, coverage = replay$ws119_coverage(completion), refusals = if (is.na(completion$insufficient_cash_count)) 0L else
              completion$insufficient_cash_count,
            outcome = paste("Total Return:", if (is.finite(overview$metrics$total_return)) {
              sprintf("%.2f%%", overview$metrics$total_return * 100)
            } else "unavailable"),
            warnings = c(if (length(assumptions$kinds)) {
              if (summary_view) ledgr:::ledgr_result_assumption_headline(assumptions$kinds) else
                "WARNING: this result relies on declared valuation or terminal assumptions."
            }, if (length(overview$withheld)) "Withheld: annualized metrics"))
          if (!is.na(completion$stop_reason)) {
            expected$status <- sprintf("%s (%s)", expected$status, completion$stop_reason)
          }
          layout <- views[[view]]
          gate <- replay$ws119_first_screen(layout, expected, role = "candidate")
          gates[[length(gates) + 1L]] <<- cbind(role = "candidate", case = case, view = view, gate)
          if (identical(case, "Stopped prefix, long run ID and quoted refusal instrument") && summary_view) {
            cash <- grep("cash refusals", layout, fixed = TRUE)
            planted <- append(layout[-cash], layout[cash], after = match("Further details:", layout) - 1L)
            moved <- replay$ws119_first_screen(planted, expected, role = "candidate")
            controls[[length(controls) + 1L]] <<- data.frame(role = "candidate", case = case,
              control = "move cash count below its explanation", clean = gate$gate, planted = moved$gate)
          }
          if (identical(case, "Held-only stopped prefix, no execution") && summary_view) {
            planted <- append(layout[-gate$outcome_line], layout[gate$outcome_line],
              after = match("", layout))
            probes <- list("move return before its performance block" = planted,
              "remove prefix heading and coverage" = layout[!grepl("^(Performance through|Requested |Valued )", layout)],
              "move status below return" = append(layout[-gate$status_line], layout[gate$status_line],
                after = gate$outcome_line))
            for (name in names(probes)) {
              moved <- replay$ws119_first_screen(probes[[name]], expected, role = "candidate")
              controls[[length(controls) + 1L]] <<- data.frame(role = "candidate", case = case,
                control = name, clean = gate$gate, planted = moved$gate)
            }
          }
        }
      }
    }
  }
  open <- function(snapshot, id, strategy = function(ctx, params) ctx$hold(),
                   opening = ledgr_opening(100), params = list(), ...) {
    withr::defer(ledgr_snapshot_close(snapshot), envir = parent.frame())
    exp <- ledgr_experiment(snapshot, strategy, opening = opening, cost_model = ledgr_cost_zero(), ...)
    bt <- ledgr_run(exp, params = params, run_id = id)
    withr::defer(close(bt), envir = parent.frame())
    bt
  }
  held <- ledgr_opening(100, positions = c(AAA = 2), cost_basis = c(AAA = 10))
  refuse <- ledgr_valuation_stale(0, exhausted = "refuse")

  clean <- open(ledgr_snapshot_from_df(constant_bars(list(AAA = 10:12))), "clean")
  show("Clean, midnight, zero cash refusals", clean)
  show("One cash refusal", open(availability_snapshot(list(AAA = c(10, 10))),
    "one-refusal", strategy = function(ctx, params) c(AAA = 20)))
  bars <- constant_bars(list(AAA = 10:13))
  bars$ts_utc <- as.POSIXct("2020-01-01 09:30:07", tz = "UTC") + 3600 * 0:3
  show("Intraday seconds and one closed trade", open(ledgr_snapshot_from_df(bars), "intraday",
    metric_context = ledgr_metric_us_equity(bars_per_day = 4L),
    strategy = function(ctx, params) {
      c(AAA = if (ctx$ts_utc %in% c("2020-01-01T09:30:07Z", "2020-01-01T10:30:07Z")) 1 else 0)
    }))
  show("Scheduled decisions", open(availability_snapshot(), "scheduled",
    schedule = ledgr_schedule_dates(as.Date(c("2020-01-02", "2020-01-04")))))
  membership <- availability_snapshot(families = list(availability_membership(list("AAA"))))
  show("Fixed basket and default stale-mark horizon", open(membership, "fixed", universe = "AAA"))
  show("Membership rule and declared horizon", open(membership, "members",
    universe = ledgr_universe_members("U"), valuation_policy = ledgr_valuation_stale(2)))

  instrument <- 'Buy "this instrument" with a deliberately long identifier'
  prices <- stats::setNames(list(c(10, 10, NA, 10), rep(20000, 4)), c("AAA", instrument))
  show("Stopped prefix, long run ID and quoted refusal instrument", open(
    availability_snapshot(prices), strrep("r", 64),
    strategy = function(ctx, params) {
      targets <- ctx$hold()
      targets[[params$refused]] <- 1
      targets
    }, opening = ledgr_opening(10000, positions = c(AAA = 2), cost_basis = c(AAA = 10)),
    params = list(refused = instrument), valuation_policy = refuse
  ))
  show("Held-only stopped prefix, no execution", open(
    availability_snapshot(list(AAA = c(10, 10, NA, 10), CLOCK = rep(1, 4))),
    "held-stopped", opening = held, valuation_policy = refuse
  ))
  show("Stopped on the first pulse, no portfolio valuation", open(
    availability_snapshot(list(AAA = c(NA, NA, 10, 10), CLOCK = rep(1, 4)),
      venue_id = "V", knowledge_time = NULL),
    "no-valued-pulse", opening = held, valuation_policy = refuse
  ))
  show("Stale and frozen marks, assumed session knowledge", open(
    availability_snapshot(list(AAA = c(10, NA, NA, NA), CLOCK = rep(1, 4)),
      sessions = availability_sessions(knowledge = "assume_effective")),
    "stale-frozen", opening = held, valuation_policy = ledgr_valuation_stale(1, exhausted = "freeze")))
  show("Frozen marks and assumed terminal outcome", open(availability_snapshot(
    list(AAA = c(10, NA, NA, NA, NA), CLOCK = rep(1, 5)), families = list(availability_terminal("AAA", day = 4L))),
    "assumptions", opening = held, valuation_policy = ledgr_valuation_stale(0, exhausted = "freeze")
  ))

  at <- as.POSIXct("2020-01-03 16:00:00", tz = "UTC")
  facts <- ledgr_facts_equity_corporate_actions(data.frame(
    fact_id = c("held", "unheld"), subtype = "ordinary_cash_dividend", parent_instrument_id = c("AAA", "BBB"),
    entitlement_time = at, effective_time = at, knowledge_time = at - 86400,
    complete = FALSE, refusal_reason = "basis_unverified", provenance_tier = "snapshot_bound",
    gross_cash_per_parent_unit = NA_real_, gross_cash_validated = FALSE, source = "capture"
  ))
  show("Held and sealed corporate-action refusal counts", open(
    availability_snapshot(list(AAA = rep(10, 4), BBB = rep(20, 4)), families = list(facts)),
    "refused-actions", opening = held, corporate_action_policy = ledgr_corporate_actions_research()
  ))

  assumed <- ledgr_facts_equity_corporate_actions(data.frame(
    fact_id = "assumed-dividend", subtype = "ordinary_cash_dividend", parent_instrument_id = "AAA",
    entitlement_time = at, effective_time = at, complete = TRUE, provenance_tier = "snapshot_bound",
    gross_cash_per_parent_unit = 1, gross_cash_validated = TRUE, source = "capture"))
  show("Bar-native dividend with an assumed knowledge time", open(
    availability_snapshot(list(AAA = rep(10, 4)), families = list(assumed), sessions = NULL, price_basis = NULL),
    "assumed-dividend", opening = held), show_actions = TRUE)

  unheld_dividend <- ledgr_facts_equity_corporate_actions(data.frame(
    fact_id = "unheld-dividend", subtype = "ordinary_cash_dividend", parent_instrument_id = "CLOCK",
    entitlement_time = at, effective_time = at, knowledge_time = at - 86400,
    complete = TRUE, provenance_tier = "snapshot_bound", gross_cash_per_parent_unit = 1,
    gross_cash_validated = TRUE, source = "capture"))
  for (supplied in c(FALSE, TRUE)) {
    families <- c(list(availability_terminal("AAA", label = "bankruptcy")),
      if (supplied) list(unheld_dividend))
    show(if (supplied) "Held terminal stop with an unheld dividend" else "Held terminal stop without action facts",
      open(availability_snapshot(list(AAA = c(10, NA, NA, 12), CLOCK = rep(1, 4)), families = families),
        if (supplied) "terminal-unheld-dividend" else "terminal-no-actions",
        opening = held, valuation_policy = refuse), show_actions = supplied)
  }

  snapshot <- availability_snapshot()
  unavailable <- open(snapshot, "unavailable")
  stopifnot(DBI::dbExecute(ledgr:::get_connection(snapshot),
    "DELETE FROM run_completion WHERE run_id = 'unavailable'") == 1L)
  show("Unavailable completion on a disposable store", unavailable)

  show_affected <- function(case, ids, run_id) {
    prices <- c(stats::setNames(rep(list(c(10, 10, NA, 10)), length(ids)), ids),
                list(CLOCK = rep(1, 4L)))
    opening <- ledgr_opening(100, positions = stats::setNames(rep(1, length(ids)), ids),
                             cost_basis = stats::setNames(rep(10, length(ids)), ids))
    show(case, open(availability_snapshot(prices), run_id, opening = opening,
                   valuation_policy = refuse), focused_only = TRUE)
  }
  show_affected("Stopped prefix with one 64-character affected ID", strrep("L", 64L), "long-affected")
  show_affected("Stopped prefix with 97 affected IDs",
                c(sprintf("HELD-%03d", seq_len(96L)), strrep("M", 60L)), "many-affected")
  utils::write.csv(do.call(rbind, gates), file.path(out, "gallery-first-screen.csv"), row.names = FALSE)
  utils::write.csv(do.call(rbind, controls), file.path(out, "gallery-controls.csv"), row.names = FALSE)
}

capture_cases(file.path("dev", "audit", "ws136", "output"))
