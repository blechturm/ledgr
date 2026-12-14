cut43_momentum <- function(ctx, params) {
  score <- ledgr::ledgr_signal_return(ctx, 252L)
  selected <- ledgr::ledgr_select_top(score, n = params$n, within = ctx$buyable)
  weights <- ledgr::ledgr_weight_equal(selected)
  target <- ledgr::ledgr_target_rebalance(ctx, weights = weights, invest_fraction = 0.95,
    index_leavers = "keep", capital_base = "remaining_equity")
  list(targets = target)
}

cut43_clock <- function() as.numeric(Sys.time())
cut43_opt <- function(name, args = commandArgs(TRUE)) {
  sub(paste0("^--", name, "="), "", grep(paste0("^--", name, "="), args, value = TRUE))
}

# The registered input of the loaded build's store schema.
cut43_input <- function(fixture) {
  schema <- get("ledgr_experiment_store_schema_version", envir = asNamespace("ledgr"))
  inputs <- utils::read.csv(Sys.getenv("CUT43_INPUTS"), stringsAsFactors = FALSE)
  input <- inputs[inputs$schema == schema & inputs$fixture == fixture, , drop = FALSE]
  if (nrow(input) != 1L || !file.exists(input$path) ||
      !grepl("^[a-zA-Z0-9_-]+$", input$source)) stop("Cut 43 input not registered")
  input
}

# Opens the store with verification and checks the declared identity.
cut43_open <- function(path, input) {
  snapshot <- ledgr::ledgr_snapshot_open(path, input$id, verify = TRUE)
  if (!identical(get("ledgr_snapshot_stored_hash", envir = asNamespace("ledgr"))(snapshot), input$root)) {
    ledgr::ledgr_snapshot_close(snapshot)
    stop("Cut 43 snapshot identity does not match the declared input")
  }
  snapshot
}

# The one experiment of Cut 41's six cells. `schedule` is "month" or "none"
# on the Sharadar store; the dense store has no schedule.
cut43_experiment <- function(snapshot, input, real, window, schedule) {
  ledgr::ledgr_experiment(
    snapshot, cut43_momentum, features = list(ledgr::ledgr_ind_returns(252L)),
    opening = ledgr::ledgr_opening(1e6, date = if (identical(window, "short")) as.Date("2024-01-02") else NULL),
    schedule = if (real && identical(schedule, "month")) ledgr::ledgr_schedule_month_start() else NULL,
    universe = if (real) ledgr::ledgr_universe_members(input$universe) else NULL,
    valuation_policy = if (real) ledgr::ledgr_valuation_stale(5L) else NULL,
    cost_model = ledgr::ledgr_cost_zero()
  )
}

# Times every call of the one validation entry and reads the process peak
# working set at its entry and exit. The entry keeps this name and signature
# in both arms (protocol.md, "Endpoints").
cut43_watch <- function() {
  ns <- asNamespace("ledgr")
  name <- "ledgr_diagnostic_require_coverage"
  original <- get(name, envir = ns, inherits = FALSE)
  handle <- ps::ps_handle()
  log <- new.env()
  log$seconds <- log$peak_in <- log$peak_out <- numeric()
  watched <- function(...) {
    peak_in <- ps::ps_memory_info(handle)[["peak_wset"]]
    t0 <- cut43_clock()
    on.exit({
      n <- length(log$seconds) + 1L
      log$seconds[[n]] <- cut43_clock() - t0
      log$peak_in[[n]] <- peak_in
      log$peak_out[[n]] <- ps::ps_memory_info(handle)[["peak_wset"]]
    }, add = TRUE)
    original(...)
  }
  unlockBinding(name, ns)
  assign(name, watched, envir = ns)
  lockBinding(name, ns)
  log
}

# The validation measures of one slot: the longest call is the complete
# uncached validation; a call that reuses a proof returns in milliseconds.
cut43_validation <- function(log) {
  n <- length(log$seconds)
  k <- if (n) which.max(log$seconds) else NA_integer_
  pick <- function(x) if (n) x[[k]] else NA_real_
  c(validation_calls = n, validation_s = pick(log$seconds), validation_total_s = sum(log$seconds),
    validation_peak_in_bytes = pick(log$peak_in), validation_peak_out_bytes = pick(log$peak_out))
}

# One sidecar per slot: measure, value. Never overwritten.
cut43_sidecar <- function(values, text = character()) {
  dir <- Sys.getenv("CUT43_OBSERVATIONS")
  if (!dir.exists(dir)) stop("Cut 43 sidecar folder not set")
  slot <- cut43_opt("slot")
  out <- file.path(dir, paste0(slot, ".csv"))
  if (file.exists(out)) stop("Cut 43 sidecar already exists")
  peak <- unname(ps::ps_memory_info()[["peak_wset"]])
  values <- c(values, peak_bytes = peak)
  utils::write.csv(data.frame(slot = slot, cell = cut43_opt("cell"), arm = cut43_opt("arm"),
    measure = c(names(values), names(text)), value = c(sprintf("%.17g", as.double(values)), unname(text)),
    stringsAsFactors = FALSE), out, row.names = FALSE)
}

# Cells one to six: the invocation of Cut 41's cells, with the validation
# entry watched.
cut43_run <- function(args, work_dir) {
  if (!requireNamespace("ps", quietly = TRUE)) stop("Cut 43 requires the declared peak sampler")
  input <- cut43_input(args$fixture)
  real <- identical(args$fixture, "sharadar")
  window <- args$window
  schedule <- if (is.null(args$schedule)) "month" else args$schedule
  if (!isTRUE(window %in% (if (real) c("long", "short") else "all")) ||
      !isTRUE(args$cycle %in% c("run", "sweep")) || !isTRUE(schedule %in% c("month", "none")) ||
      (identical(schedule, "none") && !(real && identical(window, "long") && identical(args$cycle, "run")))) {
    stop("Cut 43 cell arguments not registered")
  }
  path <- input$path
  if (identical(args$cycle, "run")) {
    path <- file.path(work_dir, "working.duckdb")
    if (!file.copy(input$path, path)) stop("Cut 43 working store not copied")
  }
  options(ledgr.debug = FALSE)
  log <- cut43_watch()
  snapshot <- cut43_open(path, input)
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  exp <- cut43_experiment(snapshot, input, real, window, schedule)
  t0 <- cut43_clock()
  if (identical(args$cycle, "run")) {
    invisible(ledgr::ledgr_run(exp, params = list(n = 10L), seed = 420L))
  } else {
    invisible(ledgr::ledgr_sweep(exp, data.frame(n = c(8L, 10L, 12L)),
                                 workers = 1L, stop_on_error = TRUE, seed = 420L))
  }
  seconds <- stats::setNames(cut43_clock() - t0, args$cycle)
  cut43_sidecar(c(seconds, cut43_validation(log)))
  list(seconds = seconds, work = paste(c(args$fixture, window, input$source,
    if (real && identical(schedule, "none")) "unscheduled"), collapse = ":"))
}

# The frozen requests of the read cells, chosen by rule from the run's own
# ledger: `one` is the instrument with the most buy fills (ties: first by
# name), `other` the instrument in the middle of that order; the times are
# the first pulses at or after an instrument's buy fills at the quarter
# points, where it is held and therefore decided.
cut43_requests <- function(ledger, pulses) {
  pulses <- sort(unique(as.numeric(pulses)))
  buys <- ledger[ledger$event_type == "FILL" & ledger$position_delta > 0, c("instrument_id", "ts_utc"), drop = FALSE]
  if (!nrow(buys)) stop("Cut 43 run has no buy fill to ask about")
  count <- table(buys$instrument_id)
  ids <- names(count)[order(-as.integer(count), names(count), method = "radix")]
  one <- ids[[1L]]
  other <- ids[[(length(ids) + 1L) %/% 2L]]
  at <- function(id, q) {
    t <- sort(as.numeric(buys$ts_utc[buys$instrument_id == id]))
    pulse <- pulses[pulses >= t[[max(1L, ceiling(length(t) * q))]]]
    if (!length(pulse)) stop("Cut 43 request has no pulse after its fill")
    format(as.POSIXct(pulse[[1L]], origin = "1970-01-01", tz = "UTC"), "%Y-%m-%dT%H:%M:%SZ", tz = "UTC")
  }
  ask <- function(read, step, id, ts = "") data.frame(read = read, step = step, instrument_id = id, ts_utc = ts,
    stringsAsFactors = FALSE)
  rbind(
    ask("history", "first", one), ask("history", "later", one), ask("history", "later", one),
    ask("history", "later", one), ask("history", "other", other),
    ask("point", "first", one, at(one, 0.5)),
    ask("point", "later", one, at(one, 0.75)),    # forward
    ask("point", "later", one, at(one, 0.25)),    # backward
    ask("point", "later", one, at(one, 0.25)),    # repeated
    ask("point", "later", other, at(other, 0.5)), # another instrument
    ask("point", "later", other, at(other, 0.75)),
    ask("point", "later", one, at(one, 0.5)))     # the first request again
}

# The run a read cell reads, made in its own process so the slot's process
# meets the stored run cold. Called at the foot of this file.
cut43_child <- function() {
  suppressPackageStartupMessages(library(ledgr, lib.loc = cut43_opt("lib")))
  options(ledgr.debug = FALSE)
  input <- cut43_input("sharadar")
  snapshot <- cut43_open(cut43_opt("store"), input)
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  exp <- cut43_experiment(snapshot, input, TRUE, "long", cut43_opt("schedule"))
  bt <- ledgr::ledgr_run(exp, params = list(n = 10L), seed = 420L, run_id = "cut43")
  on.exit(try(close(bt), silent = TRUE), add = TRUE, after = FALSE)
  ledger <- as.data.frame(ledgr::ledgr_results(bt, "ledger"))
  pulses <- ledgr::ledgr_results(bt, "equity")$ts_utc
  utils::write.csv(cut43_requests(ledger, pulses), cut43_opt("requests"), row.names = FALSE)
}

# Cells seven to ten: reads of a stored full-history Sharadar run in a
# process that has not seen it. `read` is full, history or point.
cut43_read <- function(args, work_dir) {
  if (!requireNamespace("ps", quietly = TRUE)) stop("Cut 43 requires the declared peak sampler")
  if (!identical(args$fixture, "sharadar") || !isTRUE(args$schedule %in% c("month", "none")) ||
      !isTRUE(args$read %in% c("full", "history", "point"))) stop("Cut 43 cell arguments not registered")
  input <- cut43_input("sharadar")
  path <- file.path(work_dir, "working.duckdb")
  if (!file.copy(input$path, path)) stop("Cut 43 working store not copied")
  requests_path <- file.path(work_dir, "requests.csv")
  lib <- dirname(getNamespaceInfo(asNamespace("ledgr"), "path"))
  status <- system2(file.path(R.home("bin"), "Rscript"), c("--vanilla",
    shQuote(file.path(cut43_opt("protocol"), "workloads.R")), "--cut43-child", shQuote(paste0("--lib=", lib)),
    shQuote(paste0("--store=", path)), paste0("--schedule=", args$schedule),
    shQuote(paste0("--requests=", requests_path))), stdout = FALSE, stderr = FALSE)
  if (!identical(as.integer(status), 0L) || !file.exists(requests_path)) stop("Cut 43 stored run was not produced")
  requests <- utils::read.csv(requests_path, stringsAsFactors = FALSE, colClasses = "character")
  requests <- requests[requests$read == args$read, , drop = FALSE]
  options(ledgr.debug = FALSE)
  log <- cut43_watch()
  t0 <- cut43_clock()
  snapshot <- cut43_open(path, input)
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  t1 <- cut43_clock()
  bt <- ledgr::ledgr_run_open(snapshot, "cut43")
  on.exit(try(close(bt), silent = TRUE), add = TRUE, after = FALSE)
  t2 <- cut43_clock()
  rows <- integer()
  once <- function(i) {
    t <- cut43_clock()
    got <- if (identical(args$read, "full")) {
      ledgr::ledgr_results(bt, "diagnostics")
    } else if (identical(args$read, "history")) {
      ledgr::ledgr_run_explain(bt, requests$instrument_id[[i]])
    } else {
      ledgr::ledgr_run_explain(bt, requests$instrument_id[[i]],
        as.POSIXct(requests$ts_utc[[i]], tz = "UTC", format = "%Y-%m-%dT%H:%M:%SZ"))
    }
    seconds <- cut43_clock() - t
    rows[[length(rows) + 1L]] <<- NROW(got)
    seconds
  }
  steps <- if (identical(args$read, "full")) c("first", "later", "later", "later") else requests$step
  first_read <- once(1L)
  validation <- cut43_validation(log)
  rest <- vapply(seq_along(steps)[-1L], once, numeric(1L))
  later <- rest[steps[-1L] == "later"]
  other <- rest[steps[-1L] == "other"]
  first <- (t2 - t1) + first_read
  values <- c(first = first, snapshot_open_s = t1 - t0, run_open_s = t2 - t1, first_read_s = first_read, validation,
    later_s = stats::median(later), later_max_s = max(later), later_calls = length(later),
    other_s = if (length(other)) stats::median(other) else NA_real_)
  cut43_sidecar(values, c(requests_md5 = unname(tools::md5sum(requests_path)), rows = paste(rows, collapse = " ")))
  list(seconds = c(first = first), work = paste(c("sharadar", "long", input$source,
    if (identical(args$schedule, "none")) "unscheduled", args$read), collapse = ":"))
}

if ("--cut43-child" %in% commandArgs(TRUE)) cut43_child()
