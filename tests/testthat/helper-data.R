# Small data helpers shared by the test files. They build inputs and read
# frozen fixtures; they compute no expected value.

# Reads a frozen fixture table (every cell is stored as text; see the
# folder's PROVENANCE.md). Columns named in `numeric`, `integer` or `time`
# are converted explicitly; every other column stays character, so a literal
# "NA" identifier and a missing value stay distinct only where the caller
# says so (`na` lists the columns whose "NA" cells are missing values).
fixture_table <- function(dir, file, numeric = character(), integer = character(), time = character(),
                          na = c(numeric, integer, time)) {
  x <- utils::read.csv(testthat::test_path("fixtures", dir, file), colClasses = "character",
                       na.strings = character(), encoding = "UTF-8")
  for (k in na) x[[k]][x[[k]] == "NA"] <- NA_character_
  for (k in numeric) x[[k]] <- as.numeric(x[[k]])
  for (k in integer) x[[k]] <- as.integer(x[[k]])
  for (k in time) x[[k]] <- as.POSIXct(x[[k]], format = "%Y-%m-%dT%H:%M:%SZ", tz = "UTC")
  x
}

# Daily bars from `start` with one constant price per instrument and day
# (open = high = low = close), volume 1000. `prices` is a named list of
# numeric vectors, one per instrument, all of the same length.
constant_bars <- function(prices, start = "2020-01-01") {
  ts <- as.POSIXct(start, tz = "UTC") + 86400 * (seq_along(prices[[1L]]) - 1L)
  do.call(rbind, lapply(names(prices), function(id) {
    data.frame(instrument_id = id, ts_utc = ts, open = prices[[id]], high = prices[[id]],
               low = prices[[id]], close = prices[[id]], volume = 1000, stringsAsFactors = FALSE)
  }))
}

# Declared daily sessions and bars. NA prices mean an absent observation,
# while the snapshot's instrument table still declares that instrument.
# NULL knowledge_time means one second before each session date's UTC midnight.
availability_sessions <- function(days = 4L, timezone = "UTC", knowledge = "evidenced", venue_id = "TEST",
                                  knowledge_time = as.POSIXct("2019-12-01", tz = "UTC"), start = "2020-01-01") {
  rows <- data.frame(session_date = as.Date(start) + seq_len(days) - 1L,
    status = "open", session_open = "09:30:00", session_close = "16:00:00")
  if (knowledge == "evidenced") {
    rows$knowledge_time <- if (is.null(knowledge_time)) as.POSIXct(rows$session_date, tz = "UTC") - 1 else knowledge_time
  }
  ledgr::ledgr_facts_sessions(rows, venue_id, timezone = timezone, knowledge = knowledge)
}

availability_snapshot <- function(prices = list(AAA = rep(10, 4)), families = list(),
                                  sessions = availability_sessions(length(prices[[1L]]), venue_id = venue_id,
                                    knowledge_time = knowledge_time, start = start),
                                  price_basis = "split_adjusted", db_path = tempfile(fileext = ".duckdb"),
                                  start = "2020-01-01", venue_id = "TEST",
                                  knowledge_time = as.POSIXct("2019-12-01", tz = "UTC")) {
  bars <- constant_bars(prices, start)
  bars$ts_utc <- bars$ts_utc + 16 * 3600
  bars <- bars[!is.na(bars$close), ]
  facts <- c(if (!is.null(sessions)) list(sessions), families)
  ledgr::ledgr_snapshot_from_df(bars, instruments_df = data.frame(instrument_id = names(prices)),
    facts = if (length(facts)) do.call(ledgr::ledgr_facts, facts) else NULL,
    price_basis = price_basis, db_path = db_path)
}

# A small membership schedule, including explicit empty complete sets.
availability_membership <- function(members, days = seq_along(members), known_days = days,
                                    complete = TRUE) {
  rows <- data.frame(effective_from = as.POSIXct("2020-01-01", tz = "UTC") + (days - 1) * 86400,
    knowledge_time = as.POSIXct("2020-01-01", tz = "UTC") + (known_days - 1) * 86400,
    set_id = paste0("set-", seq_along(members)))
  rows$members <- members
  ledgr::ledgr_facts_membership_snapshots(rows, "U", complete = complete)
}

# One known-inactive lifetime assertion, effective at a declared close.
availability_terminal <- function(ids = "AAA", day = 2L, label = "bankruptcy") {
  at <- as.POSIXct("2020-01-01 16:00:00", tz = "UTC") + (day - 1) * 86400
  ledgr::ledgr_facts_lifetime(data.frame(instrument_id = ids, effective_from = at,
    knowledge_time = at - 1, assertion = "known_inactive", terminal_event = label))
}

# Daily bars from 2021-01-04, one row per instrument and day, prices swinging
# `drift` around each instrument's level in `px` (open on a cosine, close on a
# sine), volume 1000: the input of several pin gate workloads.
wave_bars <- function(px, n_days, drift) {
  dates <- as.POSIXct("2021-01-04", tz = "UTC") + 86400 * (seq_len(n_days) - 1L)
  do.call(rbind, lapply(names(px), function(id) {
    step <- seq_len(n_days)
    close <- px[[id]] * (1 + drift * sin(step + match(id, names(px))))
    open <- px[[id]] * (1 + drift * cos(step + match(id, names(px))))
    data.frame(instrument_id = id, ts_utc = dates, open = open, high = pmax(open, close) * 1.001,
               low = pmin(open, close) * 0.999, close = close, volume = 1000, stringsAsFactors = FALSE)
  }))
}

# A declared session calendar (venue XNYS, known from the start of each day)
# whose open sessions are `dates`; the other civil days between them are
# closed.
session_facts <- function(dates, open = "09:30:00", close = "16:00:00") {
  dates <- as.Date(dates)
  days <- seq(min(dates), max(dates), by = "day")
  is_open <- days %in% dates
  ledgr::ledgr_facts_sessions(data.frame(session_date = days, status = ifelse(is_open, "open", "closed"),
    session_open = ifelse(is_open, open, NA), session_close = ifelse(is_open, close, NA),
    knowledge_time = as.POSIXct(days, tz = "UTC") - 1), venue_id = "XNYS")
}

# Rows of a store, read with their own connection, closed on every exit.
store_rows <- function(db_path, sql, params = list()) {
  con <- DBI::dbConnect(duckdb::duckdb(), db_path, read_only = TRUE)
  on.exit(DBI::dbDisconnect(con, shutdown = TRUE), add = TRUE)
  DBI::dbGetQuery(con, sql, params = params)
}

# Instrument rows as snapshot_instruments stores them (USD equities,
# multiplier 1, tick 0.01, empty metadata).
instrument_rows <- function(ids) {
  n <- length(ids)
  data.frame(instrument_id = ids, symbol = ids, currency = rep("USD", n), asset_class = rep("equity", n), multiplier = rep(1, n),
             tick_size = rep(0.01, n), source_text = rep("{}", n), stringsAsFactors = FALSE)
}

# A snapshot built the low-level way: ledgr_snapshot_create() in a new store,
# `instruments` and `bars` appended to its tables exactly as given, then sealed
# unless `seal = FALSE`. Returns the store path, the snapshot ID and the root
# the seal returned (NULL when not sealed); the connection is closed on return.
direct_snapshot <- function(instruments, bars, path = tempfile(fileext = ".duckdb"), snapshot_id = "direct",
                            threads = 1L, seal = TRUE, meta = list()) {
  con <- ledgr::ledgr_db_init(path)
  on.exit(DBI::dbDisconnect(con, shutdown = TRUE), add = TRUE)
  DBI::dbExecute(con, sprintf("SET threads = %d", as.integer(threads)))
  id <- ledgr::ledgr_snapshot_create(con, snapshot_id, meta)
  if (nrow(instruments)) {
    DBI::dbAppendTable(con, "snapshot_instruments", cbind(snapshot_id = id, instruments, stringsAsFactors = FALSE))
  }
  if (nrow(bars)) DBI::dbAppendTable(con, "snapshot_bars", cbind(snapshot_id = id, bars, stringsAsFactors = FALSE))
  root <- if (seal) ledgr::ledgr_snapshot_seal(con, id) else NULL
  list(path = path, snapshot_id = id, root = root)
}

# Runs `code(con)` on a fresh connection to the store at `path`, closing it on
# exit (also on error).
with_store <- function(path, code) {
  con <- ledgr::ledgr_db_init(path)
  on.exit(DBI::dbDisconnect(con, shutdown = TRUE), add = TRUE)
  code(con)
}

# The recorded refusal `id` of fixtures/<dir>/refusals.csv: its class chain
# (joined by "/") and literal message.
refusal_record <- function(dir, id) {
  x <- utils::read.csv(testthat::test_path("fixtures", dir, "refusals.csv"), colClasses = "character",
                       na.strings = character(), fileEncoding = "UTF-8")
  row <- x[x$id == id, , drop = FALSE]
  if (nrow(row) != 1L) stop("no recorded refusal ", dir, "/", id, call. = FALSE)
  c(class = row$class, message = row$message)
}

# The class chain and message of the condition `expr` raises, in the form of
# refusal_record(), or class "none" when it raises none.
refusal_of <- function(expr) {
  e <- tryCatch({
    force(expr)
    NULL
  }, error = identity)
  if (is.null(e)) return(c(class = "none", message = NA_character_))
  c(class = paste(class(e), collapse = "/"), message = conditionMessage(e))
}

# A sealed snapshot on declared venue sessions: closes at 21:00 UTC on `days`
# (open sessions; the days between are closed), open = high = low = close and
# volume 100. `closes` is a named list of numeric vectors aligned to `days`;
# NA means no print that session. `membership` is a list of member vectors for
# universe "u", each effective from the session its name gives (from before
# the first session when unnamed). With `halted`, every instrument gets a
# trading status, halted for those named and active otherwise. `lifetime` is
# a data frame of lifetime facts (ledgr_facts_lifetime()).
session_snapshot <- function(closes, days = as.Date("2021-01-04") + 0:3, membership = list(names(closes)),
                             halted = NULL, lifetime = NULL) {
  utc <- function(d) as.POSIXct(paste(d, "21:00:00"), tz = "UTC")
  bars <- do.call(rbind, lapply(names(closes), function(id) {
    ok <- !is.na(closes[[id]])
    data.frame(instrument_id = id, ts_utc = utc(days[ok]), open = closes[[id]][ok], high = closes[[id]][ok],
               low = closes[[id]][ok], close = closes[[id]][ok], volume = 100, stringsAsFactors = FALSE)
  }))
  calendar <- seq(min(days), max(days), by = "day")
  open <- calendar %in% days
  sessions <- data.frame(session_date = calendar, status = ifelse(open, "open", "closed"),
                         session_open = ifelse(open, "14:30:00", NA), session_close = ifelse(open, "21:00:00", NA))
  from <- if (is.null(names(membership))) rep(1L, length(membership)) else as.integer(names(membership))
  start <- ifelse(from == 1L, utc(days[[1L]] - 1), utc(days[from]) - 6.5 * 3600)
  members <- data.frame(effective_from = as.POSIXct(start, origin = "1970-01-01", tz = "UTC"), source = "t")
  members$knowledge_time <- members$effective_from
  members$members <- I(unname(membership))
  families <- list(
    ledgr::ledgr_facts_sessions(sessions, venue_id = "V", knowledge = "assume_effective"),
    ledgr::ledgr_facts_membership_snapshots(members, universe_id = "u", complete = TRUE, knowledge = "assume_effective"))
  if (!is.null(halted)) {
    status <- data.frame(instrument_id = names(closes), effective_from = utc(days[[1L]] - 1),
                         status = ifelse(names(closes) %in% halted, "halted", "active"), source = "t")
    families <- c(families, list(ledgr::ledgr_facts_trading_status(status, knowledge = "assume_effective")))
  }
  if (!is.null(lifetime)) families <- c(families, list(ledgr::ledgr_facts_lifetime(lifetime)))
  ledgr::ledgr_snapshot_from_df(bars, data.frame(instrument_id = names(closes)), db_path = tempfile(fileext = ".duckdb"),
                                facts = do.call(ledgr::ledgr_facts, families), price_basis = "split_adjusted")
}

# A temporary bar-native run. Both handles close even if the caller's test
# fails; callers inspect the returned handle directly, without cached output.
result_backtest <- function(prices, strategy, cash = 1000, positions = NULL, cost_basis = NULL,
                            cost_model = ledgr::ledgr_cost_zero(), metric_context = ledgr::ledgr_metric_context(),
                            envir = parent.frame()) {
  snapshot <- ledgr::ledgr_snapshot_from_df(constant_bars(prices), db_path = tempfile(fileext = ".duckdb"))
  withr::defer(ledgr::ledgr_snapshot_close(snapshot), envir = envir)
  exp <- ledgr::ledgr_experiment(snapshot, strategy,
    opening = ledgr::ledgr_opening(cash = cash, positions = positions, cost_basis = cost_basis),
    cost_model = cost_model, metric_context = metric_context)
  bt <- ledgr::ledgr_run(exp, run_id = "result")
  withr::defer(close(bt), envir = envir)
  bt
}

# Two completed candidates (one freezes then writes off A), one terminal
# refusal on B, and one strategy error; all share the liquid clock C.
mixed_result_experiment <- function(envir = parent.frame()) {
  at <- as.POSIXct(c("2020-01-05 16:00:00", "2020-01-04 16:00:00"), tz = "UTC")
  lifetime <- ledgr::ledgr_facts_lifetime(data.frame(instrument_id = c("A", "B"), effective_from = at,
    knowledge_time = at - 1, assertion = "known_inactive", terminal_event = c("bankruptcy", "delisted")))
  snapshot <- availability_snapshot(list(A = c(10, 11, rep(NA_real_, 8)), B = c(20, 21, 22, rep(NA_real_, 7)),
    C = c(5, 6, 5, 7, 6, 8, 7, 9, 8, 10)), families = list(lifetime),
    venue_id = "XNYS", knowledge_time = NULL)
  withr::defer(ledgr::ledgr_snapshot_close(snapshot), envir = envir)
  strategy <- function(ctx, params) {
    if (params$mode == "error" && ctx$ts_utc == "2020-01-03T16:00:00Z") stop("deliberate candidate failure")
    target <- ctx$hold()
    target[["C"]] <- params$qty
    if (ctx$ts_utc == "2020-01-01T16:00:00Z") {
      if (params$mode == "freeze") target[["A"]] <- 1
      if (params$mode == "refuse") target[["B"]] <- 1
    }
    target
  }
  exp <- ledgr::ledgr_experiment(snapshot, strategy, opening = ledgr::ledgr_opening(cash = 1000),
    cost_model = ledgr::ledgr_cost_zero(), valuation_policy = ledgr::ledgr_valuation_stale(1),
    corporate_action_policy = ledgr::ledgr_corporate_actions(
      held_terminal_position = c(delisted = "refuse", default = "last_permissible")))
  list(snapshot = snapshot, exp = exp)
}

# Read the whole session, including native grid records skipped by ordinary
# inspection. In these disposable stores keep all run bindings and completions.
close_walk_test_runs <- function(runs) {
  for (run in runs) if (inherits(run, "ledgr_backtest")) close(run)
  invisible(NULL)
}

walk_publication_rows <- function(con, id) {
  tables <- c(paste0("walk_forward_", c("sessions", "grid", "folds", "evaluations", "scores")),
              "parameter_owners", "parameter_nodes", "runs", "run_completion")
  lapply(stats::setNames(tables, tables), function(table) {
    if (table %in% c("runs", "run_completion")) {
      return(DBI::dbGetQuery(con, paste("SELECT * FROM", table, "ORDER BY ALL")))
    }
    filter <- if (startsWith(table, "parameter_")) "owner_kind='walk_grid' AND parent_id=?" else "session_id=?"
    DBI::dbGetQuery(con, paste("SELECT * FROM", table, "WHERE", filter, "ORDER BY ALL"), params = list(id))
  })
}

# A caller-owned temporary connection, closed even when its test fails.
disposable_connection <- function(path = ":memory:", envir = parent.frame()) {
  con <- DBI::dbConnect(duckdb::duckdb(), path)
  withr::defer(if (DBI::dbIsValid(con)) DBI::dbDisconnect(con, shutdown = TRUE), envir = envir)
  con
}

# Locate the authored documentation when tests run in a checkout or in the
# source tree retained by R CMD check. This reads documentation fixtures only.
documentation_root <- function() {
  candidates <- c(testthat::test_path("..", ".."), testthat::test_path("..", "..", "00_pkg_src", "ledgr"),
    Sys.getenv("R_PACKAGE_SOURCE"))
  found <- candidates[file.exists(file.path(candidates, "man", "ledgr_strategy_context.Rd"))]
  if (!length(found)) stop("The authored documentation source tree is unavailable.")
  found[[1L]]
}

# A feature-free, zero-cost fold input from an experiment's production substrate.
# Callers own the snapshot and choose the executed pulse subset explicitly.
fold_input <- function(exp, pulses = NULL) {
  substrate <- ledgr:::ledgr_history_substrate_for_experiment(exp)
  projection <- ledgr:::ledgr_projection_from_feature_matrix(list(), exp$universe, substrate$axis)
  substrate <- ledgr:::ledgr_history_substrate_bind_features(substrate, projection)
  provider <- ledgr:::ledgr_availability_provider_from_substrate(substrate,
    ledgr:::ledgr_execution_provider_config(exp), substrate$snapshot_hash)
  if (is.null(pulses)) pulses <- substrate$axis
  positions <- stats::setNames(rep(0, length(exp$universe)), exp$universe)
  positions[names(exp$opening$positions)] <- exp$opening$positions
  ledgr:::ledgr_execution_spec(run_id = "fold-input", instrument_ids = exp$universe,
    strategy_fn = exp$strategy, strategy_params = list(),
    strategy_call_signature = ledgr:::ledgr_strategy_signature(exp$strategy),
    pulses_posix = pulses, pulses_iso = format(pulses, "%Y-%m-%dT%H:%M:%SZ", tz = "UTC"), max_pulses = Inf,
    state = list(cash = exp$opening$cash, positions = positions,
      lot_state = ledgr:::ledgr_lot_book_from_opening(exp$universe, exp$opening$positions, exp$opening$cost_basis)),
    strategy_state = list(values = ledgr:::ledgr_strategy_state_defaults(exp$strategy_state, exp$universe),
      axis = exp$universe), strategy_state_declaration = exp$strategy_state,
    history_substrate = substrate, feature_defs = list(),
    cost_resolver = ledgr:::ledgr_cost_resolver_from_model(ledgr::ledgr_cost_zero()),
    event_seq_start = 1L, telemetry = new.env(parent = emptyenv()), availability_provider = provider,
    execution_opportunities_posix = pulses[-1L])
}

# The sizing-basis synthesis's books (dev/spikes/portfolio-sizing-basis/probe.R,
# make_book; Cut 45): weekday bars from 2024-01-08 to 2024-02-08 on declared
# UTC sessions closing 16:00, decided on 2024-02-01, whose next open is 100
# for every instrument. "rotation": AAA to EEE at constant levels until
# 2024-01-30 and at 100 from 2024-01-31; opening AAA 22, BBB 30, CCC 12,
# EEE 10 and cash 2,600 (equity 10,000 on 2024-02-01). `absent_sale_bar`
# removes EEE's 2024-02-02 bar, the next open after the decision. "core"
# and "drop": AAA, BBB and CORE (and DROP) on fixed return paths through 100
# on 2024-02-01; opening AAA 600, BBB 120, CORE 200 (and DROP 50) at cost
# 100 with cash to an equity of 100,000; "drop" removes DROP's 2024-01-23
# bar, so a twelve-session history read excludes it. Returns the snapshot
# and the opening.
basis_book <- function(geometry, absent_sale_bar = FALSE) {
  dates <- seq(as.Date("2024-01-08"), as.Date("2024-02-08"), by = "day")
  is_open <- as.POSIXlt(dates)$wday %in% 1:5
  midnight <- as.POSIXct(dates, tz = "UTC")
  calendar <- data.frame(session_date = dates, status = ifelse(is_open, "open", "closed"),
    session_open = midnight + 10 * 3600, session_close = midnight + 16 * 3600)
  calendar[!is_open, c("session_open", "session_close")] <- NA
  open_dates <- dates[is_open]
  k <- which(open_dates == as.Date("2024-02-01"))
  n <- length(open_dates)
  if (identical(geometry, "rotation")) {
    old <- c(AAA = 90, BBB = 80, CCC = 85, DDD = 75, EEE = 105)
    prices <- lapply(old, function(p) ifelse(open_dates < as.Date("2024-01-31"), p, 100))
    positions <- c(AAA = 22, BBB = 30, CCC = 12, EEE = 10)
    cash <- 2600
  } else {
    paths <- list(AAA = cumsum(rep(c(1, -1, 1, -1) * 0.008, length.out = n)),
      BBB = cumsum(rep(c(1, 1, -1, -1) * 0.008, length.out = n)), CORE = numeric(n))
    positions <- c(AAA = 600, BBB = 120, CORE = 200)
    if (identical(geometry, "drop")) {
      paths$DROP <- cumsum(rep(c(1, -1, -1, 1) * 0.008, length.out = n))
      positions <- c(positions, DROP = 50)
    }
    prices <- lapply(paths, function(p) 100 * exp(p - p[k]))
    cash <- 100000 - sum(positions) * 100
  }
  bars <- do.call(rbind, lapply(names(prices), function(id) {
    p <- prices[[id]]
    open <- p
    open[k + 1L] <- 100
    data.frame(instrument_id = id, ts_utc = midnight[is_open] + 16 * 3600, open = open,
      high = pmax(p, open), low = pmin(p, open), close = p, volume = 100000)
  }))
  drop <- (identical(geometry, "drop") & bars$instrument_id == "DROP" &
    as.Date(bars$ts_utc, tz = "UTC") == as.Date("2024-01-23")) |
    (absent_sale_bar & bars$instrument_id == "EEE" & as.Date(bars$ts_utc, tz = "UTC") == as.Date("2024-02-02"))
  bars <- bars[!drop, ]
  snapshot <- ledgr::ledgr_snapshot_from_df(bars, db_path = tempfile(fileext = ".duckdb"),
    facts = ledgr::ledgr_facts(ledgr::ledgr_facts_sessions(calendar, venue_id = "TEST",
      knowledge = "assume_effective", timezone = "UTC")), price_basis = "split_adjusted")
  list(snapshot = snapshot, opening = ledgr::ledgr_opening(cash = cash, positions = positions,
    cost_basis = positions * 0 + 100))
}

ws136_display <- function(case) {
  lines <- readLines(test_path("fixtures", "result-displays", "displays.txt"), encoding = "UTF-8")
  start <- match(paste("@@", case), lines)
  stopifnot(!is.na(start))
  end <- match(TRUE, startsWith(lines[(start + 1L):length(lines)], "@@ "))
  lines[seq.int(start + 1L, start + end - 1L)]
}
