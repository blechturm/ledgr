# Rscript --vanilla forms.R <root> <output> [base-output]
library(ledgr)
args <- commandArgs(TRUE)
candidate <- length(args) == 3L
src <- parse(file.path(args[1], "tests/testthat/test-context-ttr-adapter.R"))
for (expr in src) if (is.call(expr) && identical(expr[[1]], quote(`<-`))) eval(expr)
cases <- ttr_cases()
for (n in 1:2) cases <- c(cases, list(list(fn = "WMA", input = "close", args = list(n = n))))
for (z in ttr_cases()) if (z$fn == "MACD" && is.null(z$args$percent)) {
  z$args$nFast <- 26
  z$args$nSlow <- 12
  cases <- c(cases, list(z))
}
strategy <- function(ctx, params) {
  stopifnot(identical(ctx$signal, ctx[[params$id]]))
  signalCondition(structure(list(value = ctx$signal[[1]]), class = c("seen", "condition")))
  ctx$hold()
}
# Capture the actual registration input, including a refused old width.
ns <- asNamespace("ledgr")
trace("ledgr_run_config", quote(assign("registered", config, envir = .GlobalEnv)), where = ns, print = FALSE)
run <- function(clock) {
  d <- ttr_bars()
  days <- as.Date(d$ts_utc, tz = "UTC")
  d$ts_utc <- as.POSIXct(paste(days, "21:00:00"), tz = "UTC")
  facts <- if (clock == "sessions") ledgr_facts(ledgr_facts_sessions(
    data.frame(session_date = days, status = "open", session_open = "14:30:00", session_close = "21:00:00"),
    venue_id = "V", knowledge = "assume_effective"))
  snap <- ledgr_snapshot_from_df(d, facts = facts, price_basis = "split_adjusted", db_path = tempfile(fileext = ".duckdb"))
  on.exit(ledgr_snapshot_close(snap))
  measure <- function(i) {
    z <- cases[[i]]
    ind <- ttr_indicator(z)
    id <- paste0("test", i)
    cat(clock, id, ind$id, "\n")
    ex <- ledgr_experiment(snap, strategy, features = ledgr_feature_map(signal = ind),
      opening = ledgr_opening(10000), cost_model = ledgr_cost_zero())
    observed <- numeric()
    result <- tryCatch(withCallingHandlers(ledgr_run(ex, params = list(id = ind$id), run_id = id),
      seen = function(e) observed <<- c(observed, e$value)), error = identity)
    failed <- inherits(result, "error")
    if (failed && (candidate || i <= 48)) stop(result)
    if (!failed) close(result)
    info <- ledgr_run_info(snap, id)
    cfg <- registered
    f <- cfg$features$defs[[1]]
    stopifnot(f$id == ind$id, identical(info$config_hash, ns$config_hash(cfg)))
    if (!failed) {
      y <- ind$series_fn(d)
      y[seq_len(ind$stable_after - 1L)] <- NA_real_
      stopifnot(identical(observed, as.numeric(y)))
    }
    # Alter just the provider version and derive a fresh definition fingerprint.
    altered <- ind
    altered$params$ttr_version <- "0.0.0"
    other <- ns$ledgr_precompute_feature_def_from_indicator(altered)
    f2 <- if (clock == "sessions") ns$ledgr_active_feature_fingerprint(other) else other$fingerprint
    alt <- cfg
    alt$features$defs[[1]]$params <- altered$params
    alt$features$defs[[1]]$fingerprint <- f2
    alt$features$feature_set_hash <- ns$ledgr_feature_set_hash(f2)
    stopifnot(f$fingerprint != f2, cfg$features$feature_set_hash != alt$features$feature_set_hash,
              info$config_hash != ns$config_hash(alt))
    if (candidate) {
      db <- ns$ledgr_run_store_open(snap$db_path)
      record <- DBI::dbGetQuery(db$con, "SELECT * FROM run_features WHERE run_id = ?", params = list(id))
      ns$ledgr_run_store_close(db)
      stopifnot(nrow(record) == 1, record$kind == "verified_adapter", record$feature_id == ind$id,
                record$history_class == ind$history_class, record$input_carry == ind$input_carry)
    }
    data.frame(clock, id = ind$id, width = ind$requires_bars, history = ind$history_class,
      snapshot = cfg$data$snapshot_hash, fingerprint = f$fingerprint, set = cfg$features$feature_set_hash,
      config = info$config_hash, values = digest::digest(observed, algo = "sha256"),
      status = if (failed) class(result)[1] else "DONE", version_config = ns$config_hash(alt))
  }
  do.call(rbind, lapply(seq_along(cases), measure))
}
tab <- rbind(run("bars"), run("sessions"))
write.csv(tab, args[2], row.names = FALSE)
if (candidate) {
  old <- read.csv(args[3])
  stopifnot(identical(tab$id, old$id), identical(tab$snapshot, old$snapshot), nrow(tab) == 108L)
  width <- tab$width != old$width
  moved <- tab$history != old$history
  changed <- width | (tab$clock == "sessions" & moved)
  stopifnot(sum(width) == 12L, sum(moved & !width) == 30L, all(tab$status == "DONE"),
            identical(tab$values[!width], old$values[!width]))
  for (field in c("fingerprint", "set", "config")) stopifnot(identical(tab[[field]] != old[[field]], changed))
  print(table(tab$clock, changed))
}
