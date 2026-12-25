# Rscript --vanilla runner.R <absolute-output-directory> [profile]
args <- commandArgs(TRUE)
stopifnot(length(args) >= 1L)
here <- dirname(normalizePath(sub("^--file=", "", grep("^--file=", commandArgs(), value = TRUE))))
out <- args[1L]
if (!dir.exists(out)) dir.create(out, recursive = TRUE)
scratch <- tempfile("native-")
stopifnot(dir.create(scratch))
Sys.setenv(LEDGR_INTERNAL_DEBUG = "1", TZ = "UTC")
source(file.path(here, "probe.R"))
source(file.path(here, "projection.R"))

# The JSON arm must match the actual stored column for this invocation.
collect <- function(s, ex, grid, id) {
  x <- ledgr_sweep(ex, grid, seed = 12L)
  stopifnot(all(x$status == "DONE"))
  saved <- ledgr_sweep_save(x, s, sweep_id = id)
  list(sweep = rep(saved, nrow(x)), id = x$candidate_id, value = x$params,
       seed = x$execution_seed, final = x$final_equity)
}
execute <- function(ex, p, id, seed) {
  bt <- ledgr_run(ex, params = p, run_id = id, seed = seed)
  on.exit(close(bt))
  list(fills = ledgr_results(bt, "fills"), equity = ledgr_results(bt, "equity"))
}
measure <- function(label, expr) {
  t <- Sys.time()
  value <- force(expr)
  if ("profile" %in% args) cat(label, "ms", as.numeric(difftime(Sys.time(), t, units = "secs")) * 1e3, "\n")
  value
}
main <- function() {
  path <- file.path(scratch, "observed.duckdb")
  s <- make_book(path)
  ex <- experiment(s)
  a <- collect(s, ex, sample_grid(), "first")
  b <- collect(s, ex, ledgr_grid_named(
    front = list(strategy = list(weights = c(back = 3, front = 1))),
    scalar = list(strategy = list(weights = 4L)),
    mixed = list(strategy = list(weights = list(2L, 3.5), limits = c(low = 1, high = 4.5)))),
    "second")
  input <- Map(c, a, b)
  keys <- data.frame(sweep = input$sweep, id = input$id)
  stopifnot(!anyDuplicated(keys))
  write.csv(keys, file.path(scratch, "keys.csv"), row.names = FALSE)
  ledgr_snapshot_close(s)
  db <- DBI::dbConnect(duckdb::duckdb(), path, read_only = TRUE)
  actual <- DBI::dbGetQuery(db, "SELECT sweep_id,candidate_id,params_json FROM sweep_candidates")
  DBI::dbDisconnect(db, shutdown = TRUE)
  arms <- c("json", "typed")
  for (arm in arms) {
    rows <- project(input, arm)
    if ("profile" %in% args) {
      f <- function() for (i in seq_len(10L)) project(input, arm)
      f()
      times <- replicate(5L, {
        t <- Sys.time()
        f()
        as.numeric(difftime(Sys.time(), t, units = "secs")) * 100
      })
      cat(arm, "warm projection ms per batch", median(times), "\n")
    }
    if (arm == "json") {
      sorted <- function(z) z$params_json[order(z$sweep_id, z$candidate_id)]
      stopifnot(identical(sorted(rows), sorted(actual)))
    }
    for (layout in c("forward", "reverse")) {
      base <- file.path(scratch, paste(arm, layout, sep = "-"))
      file <- paste0(base, ".duckdb")
      copy <- paste0(base, "-copy.duckdb")
      ordered <- if (layout == "forward") rows else rows[rev(seq_len(nrow(rows))), , drop = FALSE]
      measure(paste(arm, layout, "write"), store(file, ordered))
      stopifnot(file.copy(file, copy))
      if ("profile" %in% args) cat(arm, layout, "closed file bytes", file.size(copy), "\n")
    }
  }
  rc <- system2(file.path(R.home("bin"), "Rscript"), c("--vanilla",
    shQuote(file.path(here, "reader.R")), shQuote(scratch), args[-1L]))
  if (rc != 0L) stop("Independent reader failed")
  s <- ledgr_snapshot_open(path, verify = TRUE)
  on.exit(ledgr_snapshot_close(s))
  ex <- experiment(s)
  baseline <- lapply(seq_len(nrow(keys)), function(i) {
    execute(ex, input$value[[i]], paste0("original-", i), input$seed[i])
  })
  rows <- list()
  for (arm in arms) {
    # Fresh process results only. Compare the complete projected values before
    # executing one layout. Never use live inputs to fill missing fields.
    layouts <- readRDS(file.path(scratch, paste0(arm, "-result.rds")))
    results <- layouts$reverse
    for (i in seq_len(nrow(keys))) {
      group <- keys$sweep[i]
      key <- keys$id[i]
      one <- results$point[[i]]
      full <- results$full[[group]]
      stopifnot(identical(names(one$values), key),
                setequal(names(full$values), keys$id[keys$sweep == group]))
      restored <- one$values[[key]]
      stopifnot(identical(full$values[[key]], restored), identical(layouts$forward$point[[i]], one))
      ref <- baseline[[i]]
      run <- execute(ex, restored, paste0(arm, "-", i), input$seed[i])
      rows[[length(rows) + 1L]] <- data.frame(arm, sweep = group, candidate = key,
        live_type = typeof(input$value[[i]]$weights), read_type = typeof(restored$weights),
        same_parameters = identical(input$value[[i]], restored),
        same_fills = identical(ref$fills, run$fills), same_equity = identical(ref$equity, run$equity),
        swept = input$final[i], original = tail(ref$equity$equity, 1L),
        restored = tail(run$equity$equity, 1L), qty_before = ref$fills$qty, qty_after = run$fills$qty,
        point_rows = one$rows, full_rows = full$rows, point_candidates = length(one$values),
        full_candidates = length(full$values), repeat_equal = identical(one, results$repeated[[i]]),
        full_equal = identical(restored, full$values[[key]]),
        layouts_equal = identical(one, layouts$forward$point[[i]]) &&
          identical(full, layouts$forward$full[[group]]))
    }
  }
  write.csv(do.call(rbind, rows), file.path(out, "selection.csv"), row.names = FALSE)
}
main()
