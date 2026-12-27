source("dev/spikes/terminal_publication/fork.R")
source("dev/spikes/terminal_publication/fixtures.R")
args <- commandArgs(TRUE)
out <- args[[1]]
dir.create(out, recursive = TRUE, showWarnings = FALSE)
gut <- "--gut" %in% args
run <- function(path, case, engine) {
  s <- ledgr_snapshot_open(path, verify = TRUE)
  on.exit(ledgr_snapshot_close(s))
  ex <- setup(s, case)
  testthat::local_mocked_bindings(ledgr_fold_envelope = engine, .package = "ledgr")
  batches <- integer()
  append <- DBI::dbAppendTable
  testthat::local_mocked_bindings(dbAppendTable = function(conn, name, value, ...) {
    if (inherits(name, "Id") && identical(name@name[["table"]],"ledger_events")) {
      batches <<- c(batches, nrow(value))
      if (case == "rollback" && length(batches) > 1L) stop("second batch refused")
    }
    append(conn, name, value, ...)
  }, .package = "DBI")
  bt <- tryCatch(ledgr_run(ex, run_id = "same"), error = identity)
  failure <- inherits(bt,"error")
  if (failure && case != "rollback") stop(bt)
  if (!failure) on.exit(close(bt), add = TRUE, after = FALSE)
  con <- ledgr:::get_connection(s)
  tables <- c("ledger_events","equity_curve","run_completion","run_diagnostics",
              "run_diagnostic_summary","run_diagnostic_coverage","run_diagnostic_pulses",
              "run_diagnostic_anchors","run_diagnostic_implicit")
  raw <- setNames(lapply(tables, function(k)
    DBI::dbGetQuery(con, paste("SELECT * FROM", k, "ORDER BY ALL"))), tables)
  info <- ledgr_run_info(s, "same")
  ans <- list(rows = raw, batches = batches, status = info$status, pulses = info$pulse_count,
              error = if (failure) list(class(bt),conditionMessage(bt)))
  if (case == "limit") {
    # Sweeps set Inf. Exercise a finite prefix directly on the same memory sink.
    spec <- fold_input(ex)
    spec$max_pulses <- 3L
    sink <- ledgr:::ledgr_output_sink_memory("fold-input")
    h <- ledgr:::ledgr_output_handler(sink)
    result <- ledgr:::ledgr_fold_envelope(spec,h)
    result$telemetry <- NULL
    ans$memory <- list(result,h$events(),h$completion(),sink$diagnostics())
    return(ans)
  }
  if (case == "rollback") return(ans)
  b <- bt
  ans$readers <- lapply(c("equity","fills","ledger","diagnostics","trades"),
                         function(k) as.data.frame(ledgr_results(b,k)))
  ans$completion <- ledgr_run_completion(b)
  opened <- tryCatch(ledgr_run_open(s, "same"), error = identity)
  ans$reopen <- class(opened)[1]
  if (!inherits(opened, "error")) {
    stopifnot(identical(ans$completion,ledgr_run_completion(opened)))
    close(opened)
  }
  sw <- ledgr_sweep(ex, grid, retain = retention)
  tab <- tibble::as_tibble(sw)
  ans$sweep <- tab[setdiff(names(tab),c("t_engine","t_results","t_fills_extract"))]
  ans$returns <- as.data.frame(ledgr_sweep_returns(sw))
  ans$trades <- as.data.frame(ledgr_sweep_trades(sw))
  ans
}
fork <- arm(TRUE, gut = gut)
compare <- function(case) {
  cat(case,"\n")
  s <- fixture(case)
  ledgr_snapshot_close(s)
  path <- tempfile(fileext = ".duckdb")
  stopifnot(file.copy(s$db_path, path))
  shared_id <- ledgr:::ledgr_generate_sweep_id()
  testthat::local_mocked_bindings(ledgr_generate_sweep_id = function() shared_id, .package = "ledgr")
  x <- run(s$db_path, case, ledgr:::ledgr_fold_envelope)
  y <- run(path, case, fork)
  if (!identical(x,y)) stop(paste(head(all.equal(x,y,tolerance=0),6),collapse="\n"))
  data.frame(case, status=x$status, pulses=x$pulses, events=nrow(x$rows$ledger_events),
    batches=paste(x$batches,collapse="/"), equity=nrow(x$rows$equity_curve),
    completion=nrow(x$rows$run_completion), diagnostics=nrow(x$rows$run_diagnostics),
    stop=if (is.null(x$completion)) NA_character_ else x$completion$stop_reason,
    reopen=x$reopen %||% NA_character_,
    sweep=if (is.null(x$sweep)) NA_character_ else x$sweep$status,
    memory_prefix=if (is.null(x$memory)) NA_integer_ else x$memory[[1]]$processed,
    retained=nrow(x$returns) %||% 0L)
}
`%||%` <- function(a,b) if (is.null(a)) b else a
cases <- c("done","action","limit","p1","p2","p3","wide","rollback")
rows <- do.call(rbind, lapply(cases,compare))
print(rows)
write.csv(rows,file.path(out,"parity.csv"),row.names=FALSE)
