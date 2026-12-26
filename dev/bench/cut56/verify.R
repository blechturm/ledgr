# One fresh process per arm, workflow and observation. No instrumentation.
library(ledgr)
args <- commandArgs(TRUE)
dest <- args[1]
kind <- args[2]
arm <- args[3]
rep <- args[4]
here <- dirname(normalizePath(sub("^--file=", "", grep("^--file=", commandArgs(), value = TRUE))))
source(file.path(here, "../timing/protocols/cut56-assembly/workloads.R"))
stopifnot(!ledgr:::.ledgr_debug, kind %in% c("sweep","walk"))
invisible(ps::ps_memory_info())
start <- as.double(Sys.time())
s <- assembly_snapshot(kind, tempfile(fileext = ".duckdb"))
v <- assembly_run(s, kind)
cold <- as.double(Sys.time()) - start
peak <- ps::ps_memory_info()[c("peak_wset","peak_pagefile")]
stopifnot(all(is.finite(peak)), all(peak > 0))
cat("OBS", kind, arm, rep, cold, sprintf("%.0f", peak), "\n")
cat(assembly_check(v, kind), "\n")
exact <- function(x,y) identical(x,y,num.eq = FALSE)
if (kind == "sweep") {
  id <- attr(v,"sweep_id")
  stopifnot(is.character(id), length(id) == 1L, grepl("^sweep_[0-9a-f]{16}$", id))
  ledgr_sweep_save(v, s, sweep_id = "saved")
  restored <- ledgr_sweep_open(s, "saved")
  stopifnot(identical(attr(restored, "sweep_id"), "saved"))
  strip <- function(x) {
    for (field in intersect(names(x), c("t_engine","t_results","t_fills_extract"))) {
      val <- x[[field]]
      stopifnot(is.double(val), length(val) == nrow(x), all(is.na(val) | val >= 0))
      x[[field]][!is.na(val)] <- 0
    }
    if (identical(attr(x,"sweep_id"), id)) attr(x,"sweep_id") <- "live"
    x
  }
  ranking <- ledgr_sweep_review(v, rank_by = desc(final_equity))
  stopifnot(identical(attr(ranking$issues, "sweep_id"), id))
  ranking$ranked <- strip(ranking$ranked)
  ranking$issues <- strip(ranking$issues)
  created <- attr(restored,"saved_sweep")$created_at_utc
  stopifnot(inherits(created,"POSIXct"), identical(attr(created,"tzone"),"UTC"),
            length(created) == 1L, is.finite(created))
  attr(restored,"saved_sweep")$created_at_utc[] <- as.POSIXct("2000-01-01",tz = "UTC")
  facts <- list(live = strip(v), restored = strip(restored), subset = strip(v[c(3,1),]),
                ranking = ranking)
} else {
  opened <- ledgr_walk_forward_open(s, v$session_id)
  grid <- ledgr_walk_forward_grid(s, v$session_id)
  stopifnot(nrow(grid) == 1000L, all(grid$session_id == v$session_id),
    exact(v$folds$selected_at_utc, opened$folds$selected_at_utc),
    identical(unlist(opened$test_runs, use.names = FALSE), v$folds$test_run_id))
  inspect <- function(i) {
    id <- v$folds$test_run_id[i]
    bt <- ledgr_run_open(s,id)
    on.exit(close(bt))
    ledger <- ledgr_results(bt,"ledger")
    rows <- v$scores$window == "test" & v$scores$fold_seq == i
    stopifnot(identical(v$test_runs[[i]]$run_id,id), all(ledger$run_id == id),
              !anyDuplicated(ledger$event_id), all(v$scores$execution_seed[rows] == bt$config$engine$seed))
    list(config = bt$config, ledger = ledger, fills = ledgr_results(bt,"fills"),
         equity = ledgr_results(bt,"equity"), diagnostics = ledgr_results(bt,"diagnostics"))
  }
  runs <- lapply(1:2,inspect)
  v$test_runs <- lapply(v$test_runs, function(x) list(id = x$run_id, config = x$config))
  strip <- function(x) {
    at <- x$folds$selected_at_utc
    stopifnot(inherits(at,"POSIXct"), identical(attr(at,"tzone"),"UTC"), all(is.finite(at)),
              file.exists(attr(x,"db_path")))
    x$folds$selected_at_utc[] <- as.POSIXct("2000-01-01",tz = "UTC")
    attr(x,"db_path") <- NULL
    x
  }
  facts <- list(live = strip(v), restored = strip(opened), grid = grid, tests = runs)
}
ledgr_snapshot_close(s)
ref <- file.path(dest, paste0(kind,"-reference.rds"))
if (arm == "base" && rep == "reference") {
  stopifnot(!file.exists(ref))
  saveRDS(facts,ref)
}
expected <- readRDS(ref)
if (!exact(expected, facts)) {
  saveRDS(facts, file.path(dest,paste(kind,arm,rep,"diff.rds",sep="-")))
  print(head(all.equal(expected,facts,tolerance = 0),15))
  stop("native comparison failed")
}
cat("NATIVE PASS\n")
