# Preparation 26. Source only the corrected, current campaign draft; no spike
# or historical protocol is loaded. WS3_HELPERS can name a frozen copy later.
short_helper_path <- Sys.getenv("WS3_HELPERS", "dev/audit/ws3_ws9/protocol_draft/ws3-integrated-1/workloads.R")
short_helper_bytes <- readBin(short_helper_path, "raw", n = file.info(short_helper_path)$size)
short_helper_pin <- "0233710809b1320cab4186a40006b132f5df9f694595221aca79f39a8a294af2"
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
      "ebc9cb24af6697e3e1bf00c7e744aa56fefc07c6")) stop("short books: unqualified build")
  build
}
short_check <- function(x, mode = x[["mode", exact = TRUE]]) {
  plain_numeric <- function(value, n) typeof(value) %in% c("integer", "double") &&
    is.null(attributes(value)) && length(value) == n
  stopifnot(length(mode) == 1L, mode %in% c("clock", "reset", "counts", "profile"), identical(x[["mode", exact = TRUE]], mode),
    identical(x[["timed", exact = TRUE]], mode %in% c("clock", "reset")), mode != "reset" || x[["reset", exact = TRUE]], mode != "clock" || !x[["reset", exact = TRUE]])
  stopifnot(x[["n", exact = TRUE]] >= 2L, length(x[["books", exact = TRUE]]) == x[["n", exact = TRUE]], identical(x[["clocks", exact = TRUE]][["book", exact = TRUE]], seq_len(x[["n", exact = TRUE]])),
    x[["build", exact = TRUE]] %in% c("7539be452ad15f5ee39e408d14c25f83aa58389b", "ebc9cb24af6697e3e1bf00c7e744aa56fefc07c6"),
    identical(x[["clocks", exact = TRUE]][["segment", exact = TRUE]], 1L + as.integer(x[["reset", exact = TRUE]] & seq_len(x[["n", exact = TRUE]]) >= 51L)),
    identical(x[["axis", exact = TRUE]], sort(unique(as.double(x[["bars", exact = TRUE]][["ts_utc", exact = TRUE]])))),
    identical(x[["input_digest", exact = TRUE]], ws3_input_digest(x[["bars", exact = TRUE]])), x[["default_threads", exact = TRUE]] == 16L,
    x[["duckdb", exact = TRUE]] == "2.0.0", x[["TTR", exact = TRUE]] == "0.24.4", !x[["debug_requested", exact = TRUE]],
    identical(x[["numeric_threads", exact = TRUE]], stats::setNames(rep("1", 5L), ws3_thread_vars)),
    identical(x[["rng", exact = TRUE]], c("Mersenne-Twister", "Inversion", "Rejection")))
  if (x[["flat", exact = TRUE]]) {
    work <- vapply(x[["books", exact = TRUE]], function(b) {
      stopifnot(nrow(b[["fills", exact = TRUE]]) == 0L, identical(as.double(b[["equity", exact = TRUE]][["ts_utc", exact = TRUE]]), x[["axis", exact = TRUE]]),
        all(is.finite(b[["equity", exact = TRUE]][["equity", exact = TRUE]])), all(b[["equity", exact = TRUE]][["equity", exact = TRUE]] == 1e7), b[["final_equity", exact = TRUE]] == 1e7)
      paste("flat 0", ws3_equity_digest(b, x[["axis", exact = TRUE]]))
    }, "")
  } else work <- vapply(x[["books", exact = TRUE]], ws3_work, "", axis = x[["axis", exact = TRUE]])
  if (length(unique(work)) != 1L) stop("short books: economic work differs between books")
  stopifnot(length(x[["persisted", exact = TRUE]]) == x[["n", exact = TRUE]])
  for (i in seq_len(x[["n", exact = TRUE]])) {
    p <- x[["persisted", exact = TRUE]][[i]]; start <- if (x[["reset", exact = TRUE]] && i >= 51L) 51L else 1L
    stopifnot(identical(p[["before", exact = TRUE]], sprintf("book_%03d", if (i == start) integer() else seq.int(start, i - 1L))),
      identical(p[["after", exact = TRUE]], sprintf("book_%03d", seq.int(start, i))),
      identical(names(p[["rows", exact = TRUE]]), c("runs", "equity_curve", "ledger_events")),
      p[["rows", exact = TRUE]][["runs"]] == 1, p[["rows", exact = TRUE]][["equity_curve"]] == nrow(x[["books", exact = TRUE]][[i]][["equity", exact = TRUE]]),
      p[["rows", exact = TRUE]][["ledger_events"]] == nrow(x[["books", exact = TRUE]][[i]][["fills", exact = TRUE]]),
      all(is.finite(p[["rows", exact = TRUE]])), all(p[["rows", exact = TRUE]] >= 0))
  }
  stopifnot(length(x[["stores", exact = TRUE]]) == if (x[["reset", exact = TRUE]]) 2L else 1L,
    !anyDuplicated(vapply(x[["stores", exact = TRUE]], `[[`, "", "path")))
  for (s in x[["stores", exact = TRUE]]) stopifnot(identical(s[["before_create", exact = TRUE]], FALSE), sum(names(s) == "runs") == 1L,
    identical(s[["runs", exact = TRUE]], character()),
    identical(s[["path", exact = TRUE]], s[["actual", exact = TRUE]]))
  rows <- vapply(x[["persisted", exact = TRUE]], function(p) paste(p[["rows", exact = TRUE]], collapse = "/"), "")
  if (length(unique(rows)) != 1L) stop("short books: persisted rows differ")
  work <- paste(work, "persisted", rows)
  expected <- paste("books", x[["n", exact = TRUE]], work[[1L]], x[["input_digest", exact = TRUE]])
  if (!identical(work, x[["clocks", exact = TRUE]][["work", exact = TRUE]]) || !identical(x[["work", exact = TRUE]], expected)) stop("short books: work label differs")
  stopifnot(sum(names(x[["clocks", exact = TRUE]]) == "seconds") == 1L, plain_numeric(x[["clocks", exact = TRUE]][["seconds", exact = TRUE]], x[["n", exact = TRUE]]),
    sum(names(x) == "seconds") == 1L,
    identical(names(x[["seconds", exact = TRUE]]), "series"), plain_numeric(unname(x[["seconds", exact = TRUE]]), 1L), plain_numeric(x[["reset_seconds", exact = TRUE]], 1L))
  if (x[["timed", exact = TRUE]] && (any(!is.finite(x[["clocks", exact = TRUE]][["seconds", exact = TRUE]]) | x[["clocks", exact = TRUE]][["seconds", exact = TRUE]] <= 0) ||
      !identical(x[["seconds", exact = TRUE]][["series"]], sum(x[["clocks", exact = TRUE]][["seconds", exact = TRUE]])) ||
      !is.finite(x[["reset_seconds", exact = TRUE]]) || if (x[["reset", exact = TRUE]]) x[["reset_seconds", exact = TRUE]] <= 0 else x[["reset_seconds", exact = TRUE]] < 0)) stop("short books: invalid clock")
  if (!x[["timed", exact = TRUE]]) stopifnot(all(is.na(x[["clocks", exact = TRUE]][["seconds", exact = TRUE]])), all(is.na(x[["seconds", exact = TRUE]])), is.na(x[["reset_seconds", exact = TRUE]]))
  if (!is.null(x[["audit", exact = TRUE]])) {
    stopifnot(identical(vapply(x[["audit", exact = TRUE]][["storage", exact = TRUE]], `[[`, 0L, "book"), c(0L, c(10L, 50L, 100L)[c(10L, 50L, 100L) <= x[["n", exact = TRUE]]])),
      nrow(x[["audit", exact = TRUE]][["commits", exact = TRUE]]) > 0L, all(x[["audit", exact = TRUE]][["counts", exact = TRUE]][["x", exact = TRUE]] > 0L),
      all(c("dbConnect", "dbDisconnect", "dbGetQuery", "dbAppendTable") %in% x[["audit", exact = TRUE]][["counts", exact = TRUE]][["fn", exact = TRUE]]))
    for (s in x[["audit", exact = TRUE]][["storage", exact = TRUE]]) stopifnot(is.finite(s[["bytes", exact = TRUE]]), s[["bytes", exact = TRUE]] > 0, is.finite(s[["wal_bytes", exact = TRUE]]), s[["wal_bytes", exact = TRUE]] >= 0,
      !anyDuplicated(s[["rows", exact = TRUE]][["table", exact = TRUE]]), all(c("main.runs", "main.snapshot_bars", "main.ledger_events", "main.equity_curve") %in% s[["rows", exact = TRUE]][["table", exact = TRUE]]),
      all(is.finite(s[["rows", exact = TRUE]][["rows", exact = TRUE]])), all(s[["rows", exact = TRUE]][["rows", exact = TRUE]] >= 0), nrow(s[["blocks", exact = TRUE]]) == 1L,
      s[["blocks", exact = TRUE]][["total_blocks", exact = TRUE]] == s[["blocks", exact = TRUE]][["used_blocks", exact = TRUE]] + s[["blocks", exact = TRUE]][["free_blocks", exact = TRUE]])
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
  # A paired slot carries no label: its record is named by the harness slot
  # number, because process ids repeat within a window. An untimed exercise has
  # no slot number and uses its process id. An existing file is refused below.
  slot <- sub("^--slot=", "", grep("^--slot=[0-9]+$", commandArgs(TRUE), value = TRUE))
  label <- args$label %||% paste0("slot_", if (length(slot) == 1L) slot else Sys.getpid())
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
  # Only this live process can test that each store is a file at its intended
  # path: the harness removes the slot folder afterwards, so a replayed check
  # of the record cannot.
  for (s in stores) if (!file_test("-f", s$path)) stop("short books: store missing at intended path")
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
  sql <- calls[calls[["fn", exact = TRUE]] == "dbSendQuery" & calls[["edge", exact = TRUE]] == "exit" & calls[["phase", exact = TRUE]] != "storage" & nzchar(calls[["owner", exact = TRUE]]) &
    !grepl(":memory:", calls[["connection", exact = TRUE]], fixed = TRUE), ]
  active <- new.env(parent = emptyenv()); kind <- rep(NA_character_, nrow(sql))
  for (i in seq_len(nrow(sql))) {
    key <- sql[["connection", exact = TRUE]][[i]]; text <- toupper(trimws(sql[["statement", exact = TRUE]][[i]]))
    if (!nzchar(key)) stop("Cannot identify SQL connection for commit inventory")
    if (grepl("^BEGIN", text)) assign(key, TRUE, active)
    if (grepl("^COMMIT", text)) {
      kind[[i]] <- "explicit transaction commit"; assign(key, FALSE, active)
    } else if (grepl("^(INSERT|UPDATE|DELETE|CREATE|ALTER|DROP|TRUNCATE|COPY)\\b", text) &&
        !isTRUE(get0(key, active, inherits = FALSE)) && !grepl("ledgr_current_schema_catalogue", sql[["owner", exact = TRUE]][[i]]))
      kind[[i]] <- "autocommit SQL write"
    if (grepl("^ROLLBACK", text)) assign(key, FALSE, active)
  }
  result <- sql[!is.na(kind), ]; result$boundary <- kind[!is.na(kind)]
  result$scope <- ifelse(grepl("CREATE TEMP|temp[.]|temp_fills_", result[["statement", exact = TRUE]], ignore.case = TRUE), "temporary", "durable")
  result
}

# Descriptive ms/book distributions; each series remains the independent unit.
short_audit_check <- function(x, calls) {
  short_check(x)
  expected <- short_boundaries(calls)
  stopifnot(identical(x[["audit", exact = TRUE]][["commits", exact = TRUE]][names(expected)], expected), identical(x[["audit", exact = TRUE]][["counts", exact = TRUE]], short_counts(calls)))
  invisible(x)
}
short_counts <- function(calls) {
  entries <- calls[calls[["edge", exact = TRUE]] == "entry" & calls[["phase", exact = TRUE]] != "storage" & nzchar(calls[["owner", exact = TRUE]]), ]
  entries$marker <- grepl("^(SELECT|WITH|PRAGMA)", trimws(entries[["statement", exact = TRUE]]), ignore.case = TRUE) &
    grepl("schema_metadata|schema_version", entries[["statement", exact = TRUE]], ignore.case = TRUE)
  entries$checkpoint <- grepl("^CHECKPOINT", trimws(entries[["statement", exact = TRUE]]), ignore.case = TRUE)
  entries$diagnostic <- grepl("diagnostic", entries[["owner", exact = TRUE]]); entries$feature <- grepl("feature", entries[["owner", exact = TRUE]])
  aggregate(rep(1L, nrow(entries)), entries[c("book", "phase", "fn", "table", "marker", "checkpoint", "diagnostic", "feature")], sum)
}
short_observation_check <- function(x, mode, path) {
  short_check(x, mode)
  if (!identical(!is.null(x[["audit", exact = TRUE]]), mode == "counts")) stop("Observation mode and audit payload differ")
  suffix <- switch(mode, profile = c("_Rprof.out", "_profile.csv"),
    counts = c("_calls.csv", "_counts.csv", "_commits.csv", "_storage.csv"), character())
  files <- vapply(suffix, function(s) sub("[.]rds$", s, path), "")
  if (any(!file_test("-f", files)) || any(file.info(files)[["size", exact = TRUE]] <= 0)) stop("Missing required observation artifacts")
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
  if (!x[["timed", exact = TRUE]]) return(data.frame(window = "untimed", n = x[["n", exact = TRUE]], median_ms = NA_real_, minimum_ms = NA_real_, maximum_ms = NA_real_, iqr_ms = NA_real_, sd_ms = NA_real_))
  do.call(rbind, lapply(list(early = 1:10, late = 91:100), function(i) {
    i <- i[i <= x[["n", exact = TRUE]]]; z <- 1000 * x[["clocks", exact = TRUE]][["seconds", exact = TRUE]][i]
    if (!length(z)) return(data.frame(window = "late", n = 0L, median_ms = NA_real_, minimum_ms = NA_real_, maximum_ms = NA_real_, iqr_ms = NA_real_, sd_ms = NA_real_))
    data.frame(window = if (i[[1L]] == 1L) "early" else "late", n = length(z), median_ms = median(z), minimum_ms = min(z), maximum_ms = max(z),
      iqr_ms = IQR(z), sd_ms = stats::sd(z))
  }))
}
