# Preparation 26. Source only the corrected, current campaign draft; no spike
# or historical protocol is loaded. WS3_HELPERS can name a frozen copy later.
short_helper_path <- Sys.getenv("WS3_HELPERS", "dev/audit/ws3_ws9/protocol_draft/ws3-integrated-1/workloads.R")
short_helper_bytes <- readBin(short_helper_path, "raw", n = file.info(short_helper_path)$size)
short_helper_pin <- "373ec20e510cdf14a7c51287c39b59f6f3ec0241457cad416008892a593a9010"
if (!identical(digest::digest(short_helper_bytes, algo = "sha256", serialize = FALSE), short_helper_pin))
  stop("short books: helper bytes differ from frozen digest")
short_helper_con <- rawConnection(short_helper_bytes)
short_helper_code <- parse(short_helper_con, encoding = "UTF-8", keep.source = FALSE)
close(short_helper_con)
eval(short_helper_code, envir = environment())

# Replace only the draft's private environment observer in this script's scope.
# This connection discloses the default, NOT ledgr's held-connection setting.
ws3_environment <- function(snapshot = NULL) {
  if (isTRUE(getOption("ledgr.debug", FALSE)) || !Sys.getenv("LEDGR_INTERNAL_DEBUG") %in% c("", "0"))
    stop("short books: debug must be off at startup")
  if (as.character(utils::packageVersion("duckdb")) != "2.0.0" ||
      as.character(utils::packageVersion("TTR")) != "0.24.4" || any(Sys.getenv(ws3_thread_vars) != "1"))
    stop("short books: dependency/thread environment differs")
  invisible(NULL)
}
short_build <- function() {
  lib <- dirname(find.package("ledgr"))
  stamps <- file.path(lib, c("SOURCE_COMMIT.txt", "timing_arm.txt"))
  stamps <- stamps[file.exists(stamps)]
  if (!length(stamps)) stop("short books: missing build stamp")
  build <- unique(trimws(unlist(lapply(stamps, readLines, warn = FALSE))))
  if (length(build) != 1L || !build %in% c("7539be452ad15f5ee39e408d14c25f83aa58389b",
      "5bec69a3e7e5846789bbb221d46d12dae865450d")) stop("short books: unqualified build")
  build
}
short_check <- function(x, mode = x$mode) {
  plain_numeric <- function(value, n) typeof(value) %in% c("integer", "double") &&
    is.null(attributes(value)) && length(value) == n
  stopifnot(length(mode) == 1L, mode %in% c("clock", "reset", "counts", "profile"), identical(x$mode, mode),
    identical(x$timed, mode %in% c("clock", "reset")), mode != "reset" || x$reset, mode != "clock" || !x$reset)
  stopifnot(x$n >= 2L, length(x$books) == x$n, identical(x$clocks$book, seq_len(x$n)),
    x$build %in% c("7539be452ad15f5ee39e408d14c25f83aa58389b", "5bec69a3e7e5846789bbb221d46d12dae865450d"),
    identical(x$clocks$segment, 1L + as.integer(x$reset & seq_len(x$n) >= 51L)),
    identical(x$axis, sort(unique(as.double(x$bars$ts_utc)))),
    identical(x$input_digest, ws3_input_digest(x$bars)), x$default_threads == 24L,
    x$duckdb == "2.0.0", x$TTR == "0.24.4", !x$debug_requested,
    identical(x$numeric_threads, stats::setNames(rep("1", 5L), ws3_thread_vars)),
    identical(x$rng, c("Mersenne-Twister", "Inversion", "Rejection")))
  if (x$flat) {
    work <- vapply(x$books, function(b) {
      stopifnot(nrow(b$fills) == 0L, identical(as.double(b$equity$ts_utc), x$axis),
        all(is.finite(b$equity$equity)), all(b$equity$equity == 1e7), b$final_equity == 1e7)
      paste("flat 0", ws3_equity_digest(b, x$axis))
    }, "")
  } else work <- vapply(x$books, ws3_work, "", axis = x$axis)
  if (length(unique(work)) != 1L) stop("short books: economic work differs between books")
  stopifnot(length(x$persisted) == x$n)
  for (i in seq_len(x$n)) {
    p <- x$persisted[[i]]; start <- if (x$reset && i >= 51L) 51L else 1L
    stopifnot(identical(p$before, sprintf("book_%03d", if (i == start) integer() else seq.int(start, i - 1L))),
      identical(p$after, sprintf("book_%03d", seq.int(start, i))),
      identical(names(p$rows), c("runs", "equity_curve", "ledger_events")),
      p$rows[["runs"]] == 1, p$rows[["equity_curve"]] == nrow(x$books[[i]]$equity),
      p$rows[["ledger_events"]] == nrow(x$books[[i]]$fills),
      all(is.finite(p$rows)), all(p$rows >= 0))
  }
  stopifnot(length(x$stores) == if (x$reset) 2L else 1L,
    !anyDuplicated(vapply(x$stores, `[[`, "", "path")))
  for (s in x$stores) stopifnot(identical(s$before_create, FALSE), sum(names(s) == "runs") == 1L,
    identical(s[["runs", exact = TRUE]], character()),
    identical(s$path, s$actual), file_test("-f", s$path))
  rows <- vapply(x$persisted, function(p) paste(p$rows, collapse = "/"), "")
  if (length(unique(rows)) != 1L) stop("short books: persisted rows differ")
  work <- paste(work, "persisted", rows)
  expected <- paste("books", x$n, work[[1L]], x$input_digest)
  if (!identical(work, x$clocks$work) || !identical(x$work, expected)) stop("short books: work label differs")
  stopifnot(sum(names(x$clocks) == "seconds") == 1L, plain_numeric(x$clocks[["seconds", exact = TRUE]], x$n),
    identical(names(x$seconds), "series"), plain_numeric(unname(x$seconds), 1L), plain_numeric(x$reset_seconds, 1L))
  if (x$timed && (any(!is.finite(x$clocks$seconds) | x$clocks$seconds < 0) ||
      !identical(x$seconds[["series"]], sum(x$clocks$seconds)) ||
      !is.finite(x$reset_seconds) || x$reset_seconds < 0)) stop("short books: invalid clock")
  if (!x$timed) stopifnot(all(is.na(x$clocks$seconds)), all(is.na(x$seconds)), is.na(x$reset_seconds))
  if (!is.null(x$audit)) {
    stopifnot(identical(vapply(x$audit$storage, `[[`, 0L, "book"), c(0L, c(10L, 50L, 100L)[c(10L, 50L, 100L) <= x$n])),
      nrow(x$audit$commits) > 0L, all(x$audit$counts$x > 0L),
      all(c("dbConnect", "dbDisconnect", "dbGetQuery", "dbAppendTable") %in% x$audit$counts$fn))
    for (s in x$audit$storage) stopifnot(is.finite(s$bytes), s$bytes > 0, is.finite(s$wal_bytes), s$wal_bytes >= 0,
      !anyDuplicated(s$rows$table), all(c("main.runs", "main.snapshot_bars", "main.ledger_events", "main.equity_curve") %in% s$rows$table),
      all(is.finite(s$rows$rows)), all(s$rows$rows >= 0), nrow(s$blocks) == 1L,
      s$blocks$total_blocks == s$blocks$used_blocks + s$blocks$free_blocks)
  }
  invisible(x)
}

short_run_ids <- function(con) as.character(DBI::dbGetQuery(con, "SELECT run_id FROM runs ORDER BY run_id")$run_id)
short_persisted <- function(con, run_id, before) {
  tables <- c("runs", "equity_curve", "ledger_events")
  rows <- vapply(tables, function(table) as.double(DBI::dbGetQuery(con,
    paste("SELECT count(*) n FROM", DBI::dbQuoteIdentifier(con, table), "WHERE run_id = ?"), params = list(run_id))$n), 0)
  list(before = before, after = short_run_ids(con), rows = rows)
}
short_open_store <- function(setup, snapshot, existed) {
  path <- normalizePath(setup$store, winslash = "/", mustWork = TRUE)
  actual <- normalizePath(snapshot$db_path, winslash = "/", mustWork = TRUE)
  if (existed || !identical(path, actual)) stop("short books: store was not freshly created at intended path")
  con <- DBI::dbConnect(duckdb::duckdb(), dbdir = path)
  runs <- short_run_ids(con)
  if (length(runs)) { DBI::dbDisconnect(con, shutdown = FALSE); stop("short books: fresh store contains runs") }
  list(con = con, evidence = list(path = path, actual = actual, runs = runs, before_create = existed))
}

# One process owns the whole series. Checks and sidecar writes follow all clocks.
# Audit hooks are deliberately absent from the paired workload's arguments.
short_series <- function(args, work_dir, observe = function(...) NULL) {
  build <- short_build()
  n <- as.integer(args$n %||% "100"); reset <- identical(args$reset, "yes")
  flat <- identical(args$prices, "flat"); mode <- args$mode %||% "clock"; timed <- mode %in% c("clock", "reset")
  stopifnot(length(n) == 1L, !is.na(n), n >= 2L, n <= 100L, !reset || n >= 51L)
  label <- args$label %||% paste0("slot_", Sys.getpid())
  stopifnot(grepl("^[A-Za-z0-9_-]+$", label))
  output <- file.path(Sys.getenv("WS3_SIDECAR"), paste0(label, ".rds"))
  if (file.exists(output)) stop("short books: output already exists")
  setup <- ws3_setup(list(shape = "12x90"), work_dir)
  if (flat) {
    for (field in c("open", "high", "low", "close")) setup$bars[[field]] <- rep(100, nrow(setup$bars))
    setup$input_digest <- ws3_input_digest(setup$bars)
  }
  con <- DBI::dbConnect(duckdb::duckdb(), dbdir = ":memory:")
  default_threads <- DBI::dbGetQuery(con, "SELECT current_setting('threads') n")$n[[1L]]
  DBI::dbDisconnect(con, shutdown = TRUE)
  snapshot <- NULL
  proof <- NULL; stores <- list(); persisted <- vector("list", n)
  on.exit(if (!is.null(proof)) DBI::dbDisconnect(proof$con, shutdown = FALSE), add = TRUE, after = FALSE)
  on.exit(if (!is.null(snapshot)) ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  observe(0L, "open", setup$store)
  existed <- file.exists(setup$store); snapshot <- ws3_open(setup)
  proof <- short_open_store(setup, snapshot, existed); stores[[1L]] <- proof$evidence
  observe(0L, "storage", setup$store)
  books <- vector("list", n); seconds <- rep(NA_real_, n); reset_seconds <- if (timed) 0 else NA_real_
  for (i in seq_len(n)) {
    if (reset && i == 51L) {
      observe(i, "reset", setup$store)
      DBI::dbDisconnect(proof$con, shutdown = FALSE); proof <- NULL
      started <- if (timed) as.numeric(Sys.time()) else NA_real_
      ledgr::ledgr_snapshot_close(snapshot); snapshot <- NULL
      setup$store <- file.path(work_dir, "reset.duckdb")
      existed <- file.exists(setup$store); snapshot <- ws3_open(setup)
      if (timed) reset_seconds <- as.numeric(Sys.time()) - started
      proof <- short_open_store(setup, snapshot, existed); stores[[2L]] <- proof$evidence
    }
    observe(i, "book", setup$store)
    before <- short_run_ids(proof$con)
    started <- if (timed) as.numeric(Sys.time()) else NA_real_
    books[[i]] <- ws3_book(setup, snapshot, sprintf("book_%03d", i))
    if (timed) seconds[[i]] <- as.numeric(Sys.time()) - started
    persisted[[i]] <- short_persisted(proof$con, sprintf("book_%03d", i), before)
    start <- if (reset && i >= 51L) 51L else 1L
    if (!identical(persisted[[i]]$after, sprintf("book_%03d", seq.int(start, i)))) stop("short books: unexpected durable runs in clock")
    if (i %in% c(10L, 50L, 100L)) observe(i, "storage", setup$store)
  }
  observe(n, "close", setup$store)
  DBI::dbDisconnect(proof$con, shutdown = FALSE); proof <- NULL
  ledgr::ledgr_snapshot_close(snapshot); snapshot <- NULL
  x <- list(n = n, reset = reset, flat = flat, timed = timed, mode = mode, persisted = persisted, stores = stores, books = books, bars = setup$bars,
    axis = setup$axis, input_digest = setup$input_digest, build = build, default_threads = default_threads,
    duckdb = as.character(getNamespaceVersion("duckdb")), TTR = as.character(getNamespaceVersion("TTR")),
    debug_requested = isTRUE(getOption("ledgr.debug", FALSE)) || Sys.getenv("LEDGR_INTERNAL_DEBUG") != "0",
    numeric_threads = Sys.getenv(ws3_thread_vars), rng = RNGkind(), reset_seconds = reset_seconds,
    clocks = data.frame(book = seq_len(n), segment = 1L + as.integer(reset & seq_len(n) >= 51L), seconds = seconds))
  x$clocks$work <- if (flat) vapply(books, function(b) paste("flat 0", ws3_equity_digest(b, setup$axis)), "") else vapply(books, ws3_work, "", axis = setup$axis)
  x$clocks$work <- paste(x$clocks$work, "persisted", vapply(persisted, function(p) paste(p$rows, collapse = "/"), ""))
  x$seconds <- c(series = if (timed) sum(seconds) else NA_real_)
  x$work <- paste("books", n, x$clocks$work[[1L]], setup$input_digest)
  saveRDS(x, output) # Preserve even a rejected observation, before checking it.
  short_check(x)
  utils::write.csv(x$clocks, sub("[.]rds$", "_books.csv", output), row.names = FALSE)
  x
}
short_books <- function(args, work_dir) {
  x <- short_series(args, work_dir)
  list(seconds = x$seconds, work = x$work)
}

# Lowest DBI SQL layer, with explicit transaction state per connection. Keep
# autocommit writes too; their raw SQL/owner is the boundary's address.
short_boundaries <- function(calls) {
  sql <- calls[calls$fn == "dbSendQuery" & calls$edge == "exit" & calls$phase != "storage" & nzchar(calls$owner) &
    !grepl(":memory:", calls$connection, fixed = TRUE), ]
  active <- new.env(parent = emptyenv()); kind <- rep(NA_character_, nrow(sql))
  for (i in seq_len(nrow(sql))) {
    key <- sql$connection[[i]]; text <- toupper(trimws(sql$statement[[i]]))
    if (!nzchar(key)) stop("Cannot identify SQL connection for commit inventory")
    if (grepl("^BEGIN", text)) assign(key, TRUE, active)
    if (grepl("^COMMIT", text)) {
      kind[[i]] <- "explicit transaction commit"; assign(key, FALSE, active)
    } else if (grepl("^(INSERT|UPDATE|DELETE|CREATE|ALTER|DROP|TRUNCATE|COPY)\\b", text) &&
        !isTRUE(get0(key, active, inherits = FALSE)) && !grepl("ledgr_current_schema_catalogue", sql$owner[[i]]))
      kind[[i]] <- "autocommit SQL write"
    if (grepl("^ROLLBACK", text)) assign(key, FALSE, active)
  }
  result <- sql[!is.na(kind), ]; result$boundary <- kind[!is.na(kind)]
  result$scope <- ifelse(grepl("CREATE TEMP|temp[.]|temp_fills_", result$statement, ignore.case = TRUE), "temporary", "durable")
  result
}

# Descriptive ms/book distributions; each series remains the independent unit.
short_audit_check <- function(x, calls) {
  short_check(x)
  expected <- short_boundaries(calls)
  stopifnot(identical(x$audit$commits[names(expected)], expected), identical(x$audit$counts, short_counts(calls)))
  invisible(x)
}
short_counts <- function(calls) {
  entries <- calls[calls$edge == "entry" & calls$phase != "storage" & nzchar(calls$owner), ]
  entries$marker <- grepl("^(SELECT|WITH|PRAGMA)", trimws(entries$statement), ignore.case = TRUE) &
    grepl("schema_metadata|schema_version", entries$statement, ignore.case = TRUE)
  entries$checkpoint <- grepl("^CHECKPOINT", trimws(entries$statement), ignore.case = TRUE)
  entries$diagnostic <- grepl("diagnostic", entries$owner); entries$feature <- grepl("feature", entries$owner)
  aggregate(rep(1L, nrow(entries)), entries[c("book", "phase", "fn", "table", "marker", "checkpoint", "diagnostic", "feature")], sum)
}
short_observation_check <- function(x, mode, path) {
  short_check(x, mode)
  if (!identical(!is.null(x$audit), mode == "counts")) stop("Observation mode and audit payload differ")
  suffix <- switch(mode, profile = c("_Rprof.out", "_profile.csv"),
    counts = c("_calls.csv", "_counts.csv", "_commits.csv", "_storage.csv"), character())
  files <- vapply(suffix, function(s) sub("[.]rds$", s, path), "")
  if (any(!file_test("-f", files)) || any(file.info(files)$size <= 0)) stop("Missing required observation artifacts")
  if (mode == "profile") {
    summaryRprof(files[[1L]])
    stopifnot(all(c("fun", "total.time", "self.time") %in% names(utils::read.csv(files[[2L]]))))
  }
  if (mode == "counts") {
    calls <- utils::read.csv(files[[1L]], stringsAsFactors = FALSE)
    short_audit_check(x, calls)
    exported <- utils::read.csv(files[[2L]], stringsAsFactors = FALSE, check.names = FALSE)
    if (!identical(exported, short_counts(calls))) stop("Exported counts CSV differs from raw-call groups")
  }
  invisible(x)
}
short_summary <- function(x) {
  short_check(x)
  if (!x$timed) return(data.frame(window = "untimed", n = x$n, median_ms = NA_real_, minimum_ms = NA_real_, maximum_ms = NA_real_, iqr_ms = NA_real_, sd_ms = NA_real_))
  do.call(rbind, lapply(list(early = 1:10, late = 91:100), function(i) {
    i <- i[i <= x$n]; z <- 1000 * x$clocks$seconds[i]
    if (!length(z)) return(data.frame(window = "late", n = 0L, median_ms = NA_real_, minimum_ms = NA_real_, maximum_ms = NA_real_, iqr_ms = NA_real_, sd_ms = NA_real_))
    data.frame(window = if (i[[1L]] == 1L) "early" else "late", n = length(z), median_ms = median(z), minimum_ms = min(z), maximum_ms = max(z),
      iqr_ms = IQR(z), sd_ms = stats::sd(z))
  }))
}
