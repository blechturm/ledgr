# Run directly, once per fresh process; --mode=clock|reset|counts|profile|check|negative.
# Required for observations: --lib, --commit (full SHA), --pin, --out, --label.
# Optional: --reset=yes (audit/profile), --prices=flat, --n=100 (smaller sizing only).
source("dev/bench/timing/protocol.R")
source("dev/audit/ws3_ws9/night/measure/common.R")
source("dev/audit/ws3_ws9/protocol_draft/ws3-short-split-1/workloads.R")
opt <- timing_args(); mode <- opt("mode"); out <- measure_scratch(opt("out"))
write_csv <- function(x, suffix) utils::write.csv(x, file.path(out, paste0(opt("label"), suffix)), row.names = FALSE)
if (mode %in% c("check", "negative")) {
  if (mode == "check") {
    expected <- utils::read.csv(opt("expected"), stringsAsFactors = FALSE)
    stopifnot(all(c("build", "n", "reset", "flat", "exit_status") %in% names(expected)), all(expected$exit_status == 0L))
    paths <- measure_complete(expected, out)
    xs <- lapply(paths, readRDS)
    for (i in seq_along(xs)) {
      short_check(xs[[i]])
      stopifnot(identical(xs[[i]]$build, expected$build[[i]]), xs[[i]]$n == expected$n[[i]],
        xs[[i]]$reset == expected$reset[[i]], xs[[i]]$flat == expected$flat[[i]])
      if (expected$cell[[i]] == "counts" && is.null(xs[[i]]$audit)) stop("Missing audit outputs")
      if (!is.null(xs[[i]]$audit)) short_audit_check(xs[[i]], utils::read.csv(sub("[.]rds$", "_calls.csv", paths[[i]]), stringsAsFactors = FALSE))
    }
    groups <- split(xs, vapply(xs, function(x) paste(x$n, x$flat), ""))
    for (group in groups) if (length(unique(vapply(group, `[[`, "", "work"))) != 1L)
      stop("short books: cross-series/build economic work differs")
    rows <- lapply(seq_along(xs), function(i) cbind(file = expected$file[[i]], short_summary(xs[[i]])))
    write_csv(do.call(rbind, rows), "_summary.csv")
    cat("SHORT CHECK PASS", length(xs), "observations; manifest completeness and equal work\n")
  } else {
    x <- readRDS(opt("input")); short_check(x)
    defects <- list(missing_book = function(z) { z$books[[2L]] <- NULL; z },
      book_order = function(z) { z$clocks$book[1:2] <- 2:1; z },
      reset_segment = function(z) { z$clocks$segment[[1L]] <- 2L; z },
      axis = function(z) { z$axis <- rev(z$axis); z },
      input = function(z) { z$bars$close[[1L]] <- z$bars$close[[1L]] + 1; z },
      dependency = function(z) { z$duckdb <- "wrong"; z },
      build = function(z) { z$build <- "wrong"; z },
      TTR = function(z) { z$TTR <- "wrong"; z },
      threads = function(z) { z$default_threads <- 1L; z },
      numeric_threads = function(z) { z$numeric_threads[[1L]] <- "2"; z },
      debug = function(z) { z$debug_requested <- TRUE; z },
      rng = function(z) { z$rng[[1L]] <- "Wichmann-Hill"; z },
      equity_axis = function(z) { z$books[[2L]]$equity <- z$books[[2L]]$equity[-1L, ]; z },
      no_fills = function(z) { z$books[[2L]]$fills <- z$books[[2L]]$fills[FALSE, ]; z },
      missing_column = function(z) { z$books[[2L]]$fills$price <- NULL; z },
      infinite_equity = function(z) { z$books[[2L]]$final_equity <- Inf; z },
      economic_fill = function(z) { z$books[[2L]]$fills$price[[1L]] <- z$books[[2L]]$fills$price[[1L]] + 1e-12; z },
      economic_equity = function(z) { z$books[[2L]]$final_equity <- z$books[[2L]]$final_equity + 1; z },
      label = function(z) { z$work <- "wrong"; z },
      per_book_label = function(z) { z$clocks$work[[2L]] <- "wrong"; z },
      clock = function(z) { z$clocks$seconds[[1L]] <- Inf; z },
      reset_clock = function(z) { z$reset_seconds <- Inf; z },
      total_clock = function(z) { z$seconds[["series"]] <- -1; z })
    if (!is.null(x$audit)) defects <- c(defects, list(storage_point = function(z) { z$audit$storage[[1L]] <- NULL; z },
      storage_rows = function(z) { z$audit$storage[[1L]]$rows$rows[[1L]] <- -1; z },
      storage_blocks = function(z) { z$audit$storage[[1L]]$blocks$used_blocks <- -1; z },
      store_bytes = function(z) { z$audit$storage[[1L]]$bytes <- NA_real_; z },
      counts = function(z) { z$audit$counts$x[[1L]] <- 0L; z }, commits = function(z) { z$audit$commits <- z$audit$commits[FALSE, ]; z }))
    if (!x$timed) defects <- defects[!names(defects) %in% c("clock", "total_clock", "reset_clock")]
    rows <- lapply(names(defects), function(name) {
      bad <- defects[[name]](x); saveRDS(bad, file.path(out, paste0("defect_", name, ".rds")))
      refusal <- tryCatch({ short_check(bad); NA_character_ }, error = conditionMessage)
      if (is.na(refusal)) stop("Planted defect escaped: ", name)
      data.frame(defect = name, refusal = refusal)
    })
    write_csv(do.call(rbind, rows), "_refusals.csv")
  }
} else {
  stopifnot(mode %in% c("clock", "reset", "counts", "profile"))
  .libPaths(c(normalizePath(opt("pin"), winslash = "/", mustWork = TRUE), .libPaths()))
  measure_build(opt("lib"), opt("commit"), "2.0.0")
  suppressPackageStartupMessages(library(ledgr, lib.loc = opt("lib")))
  label <- opt("label"); stopifnot(grepl("^[A-Za-z0-9_-]+$", label))
  work <- file.path(out, label)
  if (file.exists(work)) stop("Observation work directory already exists")
  dir.create(work); Sys.setenv(WS3_SIDECAR = out)
  state <- new.env(); state$book <- 0L; state$phase <- "setup"; state$at <- 0L
  state$calls <- vector("list", 4096L); state$storage <- list()
  short_log <- function(fn, edge, frame) {
    statement <- get0("statement", envir = frame, inherits = FALSE, ifnotfound = "")
    table <- get0("name", envir = frame, inherits = FALSE, ifnotfound = "")
    if (methods::is(table, "Id")) table <- paste(table@name, collapse = ".")
    value <- get0("value", envir = frame, inherits = FALSE)
    conn <- get0("conn", envir = frame, inherits = FALSE)
    stack <- vapply(sys.calls(), function(z) paste(deparse(z[[1L]]), collapse = ""), "")
    state$at <- state$at + 1L
    if (state$at > length(state$calls)) length(state$calls) <- 2L * length(state$calls)
    state$calls[[state$at]] <- data.frame(book = state$book, phase = state$phase,
      fn = fn, edge = edge, statement = paste(statement, collapse = " "), table = paste(table, collapse = "."),
      connection = if (fn == "dbSendQuery") paste(format(methods::slot(conn, "conn_ref")), DBI::dbGetInfo(conn)$dbname) else "",
      rows_in = if (is.data.frame(value)) nrow(value) else NA_integer_,
      owner = paste(stack[grepl("ledgr", stack, fixed = TRUE)], collapse = "/"))
  }
  functions <- c("dbConnect", "dbDisconnect", "dbGetQuery", "dbExecute", "dbAppendTable", "dbWriteTable",
    "dbSendQuery", "dbSendStatement", "dbFetch", "dbBegin", "dbCommit", "dbRollback", "dbWithTransaction")
  if (mode == "counts") {
    loadNamespace("duckdb")
    for (fn in functions) suppressMessages(trace(fn, where = asNamespace("DBI"), print = FALSE,
      tracer = bquote(short_log(.(fn), "entry", environment())),
      exit = bquote(short_log(.(fn), "exit", environment()))))
  }
  observe <- function(book, phase, store) {
    state$book <- book; state$phase <- phase
    if (mode != "counts" || phase != "storage") return(invisible(NULL))
    con <- DBI::dbConnect(duckdb::duckdb(), dbdir = store)
    on.exit(DBI::dbDisconnect(con, shutdown = FALSE))
    tables <- DBI::dbGetQuery(con, "SELECT table_schema, table_name FROM information_schema.tables WHERE table_catalog=current_database() AND table_type='BASE TABLE'")
    rows <- lapply(seq_len(nrow(tables)), function(i) data.frame(table = paste(tables$table_schema[[i]], tables$table_name[[i]], sep = "."),
      rows = as.double(DBI::dbGetQuery(con, paste("SELECT count(*) n FROM", DBI::dbQuoteIdentifier(con,
        DBI::Id(schema = tables$table_schema[[i]], table = tables$table_name[[i]]))))$n)))
    size <- DBI::dbGetQuery(con, "PRAGMA database_size")
    state$storage[[length(state$storage) + 1L]] <- list(book = book, rows = do.call(rbind, rows), blocks = size,
      bytes = file.size(store), wal_bytes = if (file.exists(paste0(store, ".wal"))) file.size(paste0(store, ".wal")) else 0)
  }
  args <- list(n = opt("n", "100"), reset = if (mode == "reset") "yes" else opt("reset", "no"),
    prices = opt("prices", "ordinary"), label = label, untimed = mode %in% c("counts", "profile"))
  profile <- file.path(out, paste0(label, "_Rprof.out"))
  if (mode == "profile") Rprof(profile, interval = 0.01)
  x <- tryCatch(short_series(args, work, observe), finally = {
    if (mode == "profile") Rprof(NULL)
    if (mode == "counts") {
      for (fn in functions) suppressMessages(untrace(fn, where = asNamespace("DBI")))
      state$calls <- state$calls[seq_len(state$at)]
      saveRDS(state$storage, file.path(work, "storage.rds"))
      write_csv(do.call(rbind, state$calls), "_calls.csv")
    }
  })
  if (mode == "profile") { p <- summaryRprof(profile)$by.total; write_csv(cbind(fun = rownames(p), p), "_profile.csv") }
  if (mode == "counts") {
    calls <- do.call(rbind, state$calls); entries <- calls[calls$edge == "entry" & calls$phase != "storage" & nzchar(calls$owner), ]
    entries$marker <- grepl("^(SELECT|WITH|PRAGMA)", trimws(entries$statement), ignore.case = TRUE) &
      grepl("schema_metadata|schema_version", entries$statement, ignore.case = TRUE)
    entries$checkpoint <- grepl("^CHECKPOINT", trimws(entries$statement), ignore.case = TRUE)
    entries$diagnostic <- grepl("diagnostic", entries$owner); entries$feature <- grepl("feature", entries$owner)
    counts <- aggregate(rep(1L, nrow(entries)), entries[c("book", "phase", "fn", "table", "marker", "checkpoint", "diagnostic", "feature")], sum)
    write_csv(counts, "_counts.csv")
    commits <- short_boundaries(calls)
    commits$before_public <- "No exact public stop inside this call; process termination is unsynchronised"
    commits$after_public <- "Only at return of owning public call; internal commits need an observer latch"
    write_csv(commits, "_commits.csv")
    storage <- do.call(rbind, lapply(state$storage, function(s) cbind(book = s$book, s$rows, s$blocks,
      store_bytes = s$bytes, wal_bytes = s$wal_bytes)))
    storage$category <- ifelse(grepl("snapshot|bars|fact|instrument", storage$table), "input",
      ifelse(grepl("diagnostic", storage$table), "diagnostics", ifelse(grepl("event|fill|equity|holding|cash", storage$table),
        "economics", "identity/provenance/control")))
    write_csv(storage, "_storage.csv")
    x$audit <- list(counts = counts, commits = commits, storage = state$storage)
    saveRDS(x, file.path(out, paste0(label, ".rds"))); short_audit_check(x, calls)
  }
  if (x$timed) write_csv(short_summary(x), "_summary.csv")
  cat("PREPARATION ONLY", label, mode, x$n, x$work, "\n")
}
