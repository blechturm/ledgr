# LDG-3292 item 8: one measured process of the deferred resource gates, on
# one installed arm (the pin 7f65733f or the switch candidate). Launched and
# sampled by driver.R; it writes timestamped phase marks so the driver's
# process samples can be cut into phase windows.
#
#   Rscript worker.R --lib=<arm library> --mode=prepare --workload=<id> --db=<new store>
#   Rscript worker.R --lib=<arm library> --mode=run   --workload=<id> --db=<sealed store> --out=<new dir> [--duck=1]
#   Rscript worker.R --lib=<arm library> --mode=sweep --workload=<id> --db=<sealed store> --out=<new dir>
#                    --workers=1|2 [--duck=1]
#
# The workloads are the registered portable ones: momentum (the H1 strategy
# without its private universe; LDG-3217's memory workload) at 500 x 1,260,
# 2,520 and 5,040 sessions, the fill-heavy 500 x 1,260 SMA crossover, the
# crossover 10 x 7,200 and the exception-heavy 200 x 500 of
# dev/lean_core/parity/loop_memory.R (LDG-3219's D3 record). Nothing here
# changes R/: the harness wraps namespace bindings to mark phases, as
# dev/bench/v0_2_3_cut12_prep_memory/memory.R does.

t_start <- as.numeric(Sys.time())
arg <- function(name, default = NULL) {
  hit <- grep(paste0("^--", name, "="), commandArgs(TRUE), value = TRUE)
  if (length(hit)) sub(paste0("^--", name, "="), "", hit[[1L]]) else default
}
need <- function(name) {
  v <- arg(name)
  if (is.null(v)) stop("Missing --", name, "=.", call. = FALSE)
  v
}
here <- dirname(normalizePath(sub("^--file=", "", grep("^--file=", commandArgs(FALSE), value = TRUE)[[1L]]), winslash = "/"))
repo <- normalizePath(file.path(here, "..", "..", "..", "..", "..", ".."), winslash = "/")
Sys.setenv(OMP_NUM_THREADS = "1", OPENBLAS_NUM_THREADS = "1", MKL_NUM_THREADS = "1")

# Neutral working directory (2026-11-29 finding): a ledgr source tree as the
# working directory makes sweep workers load_all() it instead of the arm.
if (file.exists(file.path(getwd(), "DESCRIPTION")) &&
    any(grepl("^Package: ledgr$", readLines(file.path(getwd(), "DESCRIPTION"), n = 5L, warn = FALSE)))) {
  stop("The working directory is a ledgr source tree; launch from a neutral directory.", call. = FALSE)
}

lib <- normalizePath(need("lib"), winslash = "/", mustWork = TRUE)
user <- "C:/Users/maxth/AppData/Local/R/win-library/4.6"
.libPaths(unique(c(lib, if (dir.exists(user)) user, .libPaths())))
Sys.setenv(R_LIBS = paste(.libPaths(), collapse = .Platform$path.sep))
suppressPackageStartupMessages(library(ledgr))
ns <- asNamespace("ledgr")
loaded_path <- normalizePath(find.package("ledgr"), winslash = "/")
if (!identical(loaded_path, normalizePath(file.path(lib, "ledgr"), winslash = "/"))) {
  stop("ledgr was not loaded from ", lib, call. = FALSE)
}
if (!is.null(get("ledgr_parallel_ledgr_source_path", envir = ns)())) {
  stop("ledgr_parallel_ledgr_source_path() is not NULL; workers would load_all() a source tree.", call. = FALSE)
}
marker <- file.path(lib, "LEDGR_INSTALLED_FROM_COMMIT")
lib_commit <- if (file.exists(marker)) readLines(marker, warn = FALSE)[[1L]] else NA_character_
rdb_md5 <- unname(tools::md5sum(file.path(lib, "ledgr", "R", "ledgr.rdb")))

source(file.path(repo, "dev/bench/v0_2_3_ws16_entry/workloads.R"))
source(file.path(repo, "dev/spikes/r_floor/fixture.R"))

workload <- need("workload")
mode <- match.arg(need("mode"), c("prepare", "run", "sweep"))

# --- workloads --------------------------------------------------------------
crossover_experiment <- function(snapshot) {
  strategy <- r_floor_transition
  environment(strategy) <- ns
  ledgr::ledgr_experiment(snapshot, strategy,
    features = ledgr::ledgr_feature_map(
      fast = ledgr::ledgr_ind_ttr("SMA", input = "close", id = "fast", n = 5L),
      slow = ledgr::ledgr_ind_ttr("SMA", input = "close", id = "slow", n = 10L)),
    opening = ledgr::ledgr_opening(cash = 1e7), cost_model = ledgr::ledgr_cost_zero(),
    risk_chain = ledgr::ledgr_risk_none(), asset_state = list(above = FALSE, usable = FALSE))
}
# Exception-heavy (loop_memory.R): every target differs from the position by
# less than the trade threshold, so every decision cell is an explicit row.
exception_experiment <- function(snapshot) {
  strategy <- function(ctx, params) {
    targets <- ctx$hold()
    targets[] <- targets + 1e-12
    targets
  }
  environment(strategy) <- ns
  ledgr::ledgr_experiment(snapshot, strategy, opening = ledgr::ledgr_opening(cash = 1e7),
    cost_model = ledgr::ledgr_cost_zero())
}
workloads <- list(
  momentum_500x1260 = list(build = function(db, id) ws16_momentum_snapshot(500L, 1260L, db, id),
                           exp = function(s) ws16_momentum_experiment(s, 252L), params = list(lookback = 252L, n = 20L)),
  momentum_500x2520 = list(build = function(db, id) ws16_momentum_snapshot(500L, 2520L, db, id),
                           exp = function(s) ws16_momentum_experiment(s, 252L), params = list(lookback = 252L, n = 20L)),
  momentum_500x5040 = list(build = function(db, id) ws16_momentum_snapshot(500L, 5040L, db, id),
                           exp = function(s) ws16_momentum_experiment(s, 252L), params = list(lookback = 252L, n = 20L)),
  fill_heavy_500x1260 = list(build = function(db, id) ledgr::ledgr_snapshot_from_df(ws16_fill_heavy_bars(), db_path = db,
                               snapshot_id = id, price_basis = "split_adjusted"),
                             exp = ws16_fill_heavy_experiment, params = list()),
  crossover_10x7200 = list(build = function(db, id) ledgr::ledgr_snapshot_from_df(r_floor_fixture(10L, 7200L)$bars, db_path = db,
                             snapshot_id = id, price_basis = "split_adjusted"),
                           exp = crossover_experiment, params = list()),
  exception_heavy_200x500 = list(build = function(db, id) ledgr::ledgr_snapshot_from_df(r_floor_fixture(200L, 500L)$bars, db_path = db,
                                   snapshot_id = id, price_basis = "split_adjusted"),
                                 exp = exception_experiment, params = list())
)
wl <- workloads[[workload]]
if (is.null(wl)) stop("Unknown workload ", workload, call. = FALSE)

if (identical(mode, "prepare")) {
  db <- need("db")
  if (file.exists(db)) stop("The store already exists.", call. = FALSE)
  snap <- wl$build(db, workload)
  info <- ledgr::ledgr_snapshot_info(snap)
  ledgr::ledgr_snapshot_close(snap)
  utils::write.csv(data.frame(workload = workload, lib = lib, lib_commit = lib_commit,
                              snapshot_hash = info$snapshot_hash[[1L]], store_mib = round(file.size(db) / 2^20, 1)),
                   paste0(db, ".csv"), row.names = FALSE)
  cat("PREPARED", workload, info$snapshot_hash[[1L]], "\n")
  quit(save = "no")
}

out <- normalizePath(need("out"), winslash = "/", mustWork = FALSE)
dir.create(out, recursive = TRUE, showWarnings = FALSE)
if (length(list.files(out))) stop("The output directory must be new and empty.", call. = FALSE)
duck <- identical(arg("duck", "0"), "1")

# --- phase marks ------------------------------------------------------------
me <- ps::ps_handle()
marks <- new.env()
marks$rows <- list()
mark <- function(phase) {
  m <- ps::ps_memory_info(me)
  marks$rows[[length(marks$rows) + 1L]] <- data.frame(
    t = as.numeric(Sys.time()), phase = phase, private_mib = m[["pagefile"]] / 2^20, wset_mib = m[["wset"]] / 2^20,
    peak_private_mib = m[["peak_pagefile"]] / 2^20, peak_wset_mib = m[["peak_wset"]] / 2^20)
  invisible(NULL)
}
wrap <- function(name, make) {
  orig <- get(name, envir = ns, inherits = FALSE)
  unlockBinding(name, ns)
  assign(name, make(orig), envir = ns)
  lockBinding(name, ns)
  invisible(orig)
}
mark_calls <- function(name) {
  wrap(name, function(orig) {
    force(orig)
    function(...) {
      mark(paste("enter", name))
      on.exit(mark(paste("exit", name)))
      orig(...)
    }
  })
}

capacity <- new.env()
capacity$rows <- NULL
capacity$batches <- list()
fetch <- new.env()
fetch$rows <- integer()
counts <- new.env()
counts$order_bad <- 0L

if (identical(mode, "run") && !duck) {
  for (fn in c("ledgr_history_substrate_for_experiment", "ledgr_run_finalize")) mark_calls(fn)
  wrap("ledgr_diagnostic_decision_order_bad", function(orig) {
    force(orig)
    function(con, run_ids) {
      counts$order_bad <- counts$order_bad + 1L
      mark(sprintf("enter order_bad %d", counts$order_bad))
      on.exit(mark(sprintf("exit order_bad %d", counts$order_bad)))
      orig(con, run_ids)
    }
  })
  wrap("ledgr_precompute_fetch_bars_frame", function(orig) {
    force(orig)
    function(snapshot, universe, start, end) {
      res <- orig(snapshot, universe, start, end)
      fetch$rows <- c(fetch$rows, nrow(res))
      res
    }
  })
  # Fold entry, the first strategy call (the end of preparation on both arms:
  # every preparation step, inside the envelope or before it, has run), the
  # evidence write and fold exit.
  wrap("ledgr_fold_envelope", function(orig) {
    force(orig)
    function(execution, output_handler) {
      mark("fold entry")
      fn <- execution$strategy_fn
      first <- TRUE
      # Same formals as the strategy, so its call signature is unchanged.
      wrapped <- function() NULL
      formals(wrapped) <- formals(fn)
      body(wrapped) <- bquote({
        if (first) {
          first <<- FALSE
          mark("first strategy call")
        }
        .(as.call(c(as.name("fn"), lapply(names(formals(fn)), as.name))))
      })
      execution$strategy_fn <- wrapped
      if (is.function(output_handler$write_run_evidence)) {
        evidence <- output_handler$write_run_evidence
        output_handler$write_run_evidence <- function(...) {
          mark("enter write_run_evidence")
          on.exit(mark("exit write_run_evidence"))
          evidence(...)
        }
      }
      res <- orig(execution, output_handler)
      mark("fold exit")
      res
    }
  })
  # D3 capacities: the candidate's terminal materialization starts when the
  # loop's publication creates its diagnostic writer; the fold's typed
  # records are read from the creating frame's enclosure. On the pin the
  # writer is created inside the loop and no such records exist.
  wrap("ledgr_fold_diagnostic_writer", function(orig) {
    force(orig)
    function(...) {
      caller <- parent.frame()
      fold <- parent.env(caller)
      if (exists("fl", envir = fold, inherits = FALSE) && exists("nf", envir = fold, inherits = FALSE) &&
          is.null(capacity$rows)) {
        mark("terminal start")
        g <- function(nm) get(nm, envir = fold, inherits = FALSE)
        len <- function(x) length(x[[1L]])
        bytes <- function(x) as.numeric(utils::object.size(x))
        hd <- c("hd_pre", "hd_intent", "hd_sizing", "hd_nrej", "hd_nfill", "hd_fill_start", "hd_all_explicit",
                "hd_recon", "hd_has_recon", "hd_stop_detail")
        capacity$rows <- data.frame(
          fills_used = g("nf"), fills_allocated = len(g("fl")),
          decisions_used = g("nd"), decisions_allocated = len(g("dr")),
          rejections_used = g("nrj"), rejections_allocated = len(g("rj")),
          sizing_used = g("nsz"), sizing_allocated = len(g("szr")),
          pulse_headers_used = g("n_done"), pulse_headers_allocated = length(g("hd_pre")),
          equity_used = g("n_eq"), equity_allocated = len(g("eq")),
          event_capacity = g("capacity"),
          batch_row_limit = if (exists("bound", envir = caller, inherits = FALSE)) get("bound", envir = caller) else NA_integer_,
          writer_chunk_rows = as.integer(list(...)$chunk_rows %||% NA_integer_),
          fills_mib = bytes(g("fl")) / 2^20, decisions_mib = bytes(g("dr")) / 2^20,
          rejections_mib = bytes(g("rj")) / 2^20, sizing_mib = bytes(g("szr")) / 2^20,
          headers_mib = sum(vapply(hd, function(h) bytes(g(h)), 0)) / 2^20, equity_mib = bytes(g("eq")) / 2^20,
          marks_state_mib = bytes(g("marks_state")) / 2^20, facts_state_mib = bytes(g("facts_state")) / 2^20)
        w <- orig(...)
        for (nm in intersect(c("append_block", "append_implicit"), names(w))) {
          local({
            f <- w[[nm]]
            kind <- nm
            w[[kind]] <<- function(block, ...) {
              capacity$batches[[length(capacity$batches) + 1L]] <- data.frame(
                kind = kind, rows = if (identical(kind, "append_implicit")) block$n else length(block[[1L]]),
                mib = bytes(block) / 2^20)
              f(block, ...)
            }
          })
        }
        return(w)
      }
      orig(...)
    }
  })
}

# --- DuckDB leftover census -------------------------------------------------
# Every DuckDB driver and connection this process creates is registered by a
# weak reference on its external pointer, with explicit disconnects and
# shutdowns recorded. census() counts, before and after gc(), the objects
# still in memory and whether they are still open; an object collected while
# open was closed by its finalizer (rapi_disconnect / rapi_shutdown).
duckreg <- new.env()
duckreg$conn <- list()
duckreg$drv <- list()
duckreg$conn_closed <- logical()
duckreg$drv_closed <- logical()
duckreg$census <- list()
if (duck) {
  dns <- asNamespace("duckdb")
  find_key <- function(list, key) {
    for (i in seq_along(list)) if (identical(rlang::wref_key(list[[i]]), key)) return(i)
    0L
  }
  .i8_new_conn <- function(conn) {
    duckreg$conn[[length(duckreg$conn) + 1L]] <- rlang::new_weakref(conn@conn_ref)
    duckreg$conn_closed <- c(duckreg$conn_closed, FALSE)
  }
  .i8_new_drv <- function(drv) {
    if (find_key(duckreg$drv, drv@database_ref) == 0L) {
      duckreg$drv[[length(duckreg$drv) + 1L]] <- rlang::new_weakref(drv@database_ref)
      duckreg$drv_closed <- c(duckreg$drv_closed, FALSE)
    }
  }
  .i8_close_conn <- function(conn) {
    i <- find_key(duckreg$conn, conn@conn_ref)
    if (i > 0L) duckreg$conn_closed[[i]] <- TRUE
  }
  .i8_close_drv <- function(drv) {
    i <- find_key(duckreg$drv, drv@database_ref)
    if (i > 0L) duckreg$drv_closed[[i]] <- TRUE
  }
  assign(".i8_new_conn", .i8_new_conn, globalenv())
  assign(".i8_new_drv", .i8_new_drv, globalenv())
  assign(".i8_close_conn", .i8_close_conn, globalenv())
  assign(".i8_close_drv", .i8_close_drv, globalenv())
  suppressMessages({
    trace("duckdb_connection", where = dns, print = FALSE,
          exit = quote(get(".i8_new_conn", globalenv())(returnValue())))
    trace("duckdb", where = dns, print = FALSE,
          exit = quote(get(".i8_new_drv", globalenv())(returnValue())))
    trace("duckdb_shutdown", where = dns, print = FALSE,
          tracer = quote(get(".i8_close_drv", globalenv())(drv)))
    trace("dbDisconnect", signature = "duckdb_connection", where = dns, print = FALSE,
          tracer = quote(get(".i8_close_conn", globalenv())(conn)))
  })
}
census <- function(at) {
  if (!duck) return(invisible(NULL))
  # `valid` cross-checks the recorded closes against DuckDB's own validity
  # of each object still in memory.
  side <- function(refs, closed, valid_fn) {
    alive <- vapply(refs, function(w) !is.null(rlang::wref_key(w)), TRUE)
    valid <- vapply(refs, function(w) {
      k <- rlang::wref_key(w)
      !is.null(k) && isTRUE(tryCatch(valid_fn(k), error = function(e) FALSE))
    }, TRUE)
    c(created = length(refs), alive = sum(alive), alive_open = sum(alive & !closed), alive_valid = sum(valid),
      collected = sum(!alive), collected_open = sum(!alive & !closed))
  }
  cv <- get("rapi_connection_valid", envir = asNamespace("duckdb"))
  dv <- get("rapi_database_valid", envir = asNamespace("duckdb"))
  before_c <- side(duckreg$conn, duckreg$conn_closed, cv)
  before_d <- side(duckreg$drv, duckreg$drv_closed, dv)
  invisible(gc())
  after_c <- side(duckreg$conn, duckreg$conn_closed, cv)
  after_d <- side(duckreg$drv, duckreg$drv_closed, dv)
  duckreg$census[[length(duckreg$census) + 1L]] <- data.frame(
    at = at,
    conn_created = before_c[["created"]], conn_explicitly_closed = sum(duckreg$conn_closed),
    conn_alive_before_gc = before_c[["alive"]], conn_open_alive_before_gc = before_c[["alive_open"]],
    conn_valid_alive_before_gc = before_c[["alive_valid"]],
    conn_collected_open_before_gc = before_c[["collected_open"]],
    conn_alive_after_gc = after_c[["alive"]], conn_open_alive_after_gc = after_c[["alive_open"]],
    conn_finalized_by_this_gc = after_c[["collected_open"]] - before_c[["collected_open"]],
    drv_created = before_d[["created"]], drv_explicitly_shutdown = sum(duckreg$drv_closed),
    drv_alive_before_gc = before_d[["alive"]], drv_open_alive_before_gc = before_d[["alive_open"]],
    drv_valid_alive_before_gc = before_d[["alive_valid"]],
    drv_collected_open_before_gc = before_d[["collected_open"]],
    drv_alive_after_gc = after_d[["alive"]], drv_open_alive_after_gc = after_d[["alive_open"]],
    drv_finalized_by_this_gc = after_d[["collected_open"]] - before_d[["collected_open"]])
  invisible(NULL)
}

# --- the measured work ------------------------------------------------------
mark("loaded")
db <- normalizePath(need("db"), winslash = "/", mustWork = TRUE)
work <- file.path(out, "work")
dir.create(work)
store <- file.path(work, "store.duckdb")
if (!file.copy(db, store)) stop("Could not copy the sealed store.", call. = FALSE)
census("start")
snapshot <- ledgr::ledgr_snapshot_open(store, workload, verify = TRUE)
mark("snapshot opened")
exp <- wl$exp(snapshot)
mark("experiment built")
info <- list(workload = workload, mode = mode, lib = lib, lib_commit = lib_commit, rdb_md5 = rdb_md5,
             loaded_path = loaded_path, pid = Sys.getpid(), wd = getwd(),
             snapshot_hash = ledgr::ledgr_snapshot_info(snapshot)$snapshot_hash[[1L]],
             duck = duck, ledgr_version = as.character(utils::packageVersion("ledgr")),
             debug = isTRUE(get0(".ledgr_debug", envir = ns, inherits = FALSE)))
digest_of <- function(x) substr(digest::digest(x, algo = "sha256"), 1L, 16L)

if (identical(mode, "run")) {
  mark("run start")
  t0 <- proc.time()[["elapsed"]]
  bt <- suppressWarnings(ledgr::ledgr_run(exp, params = wl$params, run_id = "i8-run", seed = 1L))
  info$run_s <- proc.time()[["elapsed"]] - t0
  mark("run returned")
  census("after ledgr_run")
  fills <- ledgr::ledgr_results(bt, "fills")
  mark("fills read")
  equity <- ledgr::ledgr_results(bt, "equity")
  mark("equity read")
  t1 <- proc.time()[["elapsed"]]
  diagnostics <- ledgr::ledgr_results(bt, "diagnostics")
  info$diagnostics_s <- proc.time()[["elapsed"]] - t1
  mark("diagnostics read")
  info$diagnostic_rows <- nrow(diagnostics)
  info$diagnostics_mib <- as.numeric(utils::object.size(diagnostics)) / 2^20
  dec <- which(diagnostics$stage == "decision" & nzchar(diagnostics$instrument_id))
  if (length(dec)) {
    id <- diagnostics$instrument_id[[dec[[1L]]]]
    ts <- diagnostics$ts_utc[[dec[[length(dec) %/% 2L + 1L]]]]
    rm(diagnostics)
    point <- tryCatch(ledgr::ledgr_run_explain(bt, id, ts), error = function(e) e)
    mark("explain point")
    history <- tryCatch(ledgr::ledgr_run_explain(bt, id), error = function(e) e)
    mark("explain history")
    info$explain_point <- if (inherits(point, "error")) paste("error:", conditionMessage(point)) else "ok"
    info$explain_history <- if (inherits(history, "error")) paste("error:", conditionMessage(history)) else "ok"
    rm(point, history)
  } else {
    rm(diagnostics)
    info$explain_point <- "no decision row"
    info$explain_history <- "no decision row"
  }
  info$n_fills <- nrow(fills)
  info$n_equity <- nrow(equity)
  info$final_equity <- sprintf("%.6f", equity$equity[[nrow(equity)]])
  info$equity_digest <- digest_of(as.data.frame(equity))
  keep <- setdiff(names(fills), grep("fee", names(fills), value = TRUE))
  info$fills_digest_without_fee <- digest_of(as.data.frame(fills)[keep])
  info$order_bad_calls <- counts$order_bad
  if (length(fetch$rows)) {
    info$fetch_calls <- length(fetch$rows)
    info$largest_fetch_rows <- max(fetch$rows)
    info$fetched_rows <- sum(fetch$rows)
  }
  close(bt)
  mark("run closed")
  census("after reads and close(bt)")
} else {
  workers <- as.integer(need("workers"))
  origin_dir <- file.path(out, "origin")
  dir.create(origin_dir)
  # Each daemon records its loaded ledgr when ledgr's own load expression has
  # run on it (appended to ledgr_parallel_ledgr_load_expr's expression).
  wrap("ledgr_parallel_ledgr_load_expr", function(orig) {
    force(orig)
    function(source_path) {
      e <- orig(source_path)
      call("{", e, substitute(writeLines(c(as.character(Sys.getpid()), normalizePath(find.package("ledgr"), winslash = "/"),
                                            as.character(getNamespaceInfo("ledgr", "path")),
                                            unname(tools::md5sum(file.path(find.package("ledgr"), "R", "ledgr.rdb"))),
                                            as.character(isTRUE(get0(".ledgr_debug", envir = asNamespace("ledgr"), inherits = FALSE))),
                                            as.character(SRC)),
                                          file.path(DIR, paste0("worker_", Sys.getpid(), ".txt"))),
                              list(DIR = origin_dir, SRC = source_path %||% "")))
    }
  })
  grid <- ledgr::ledgr_strategy_grid(lookback = 252L, n = c(20L, 40L))
  mark("sweep start")
  t0 <- proc.time()[["elapsed"]]
  sweep <- ledgr::ledgr_sweep(exp, grid, workers = workers, seed = 1L)
  info$sweep_s <- proc.time()[["elapsed"]] - t0
  mark("sweep returned")
  census("after ledgr_sweep")
  sw <- as.data.frame(sweep)
  info$workers <- workers
  info$candidates <- nrow(sw)
  info$candidates_done <- sum(sw$status == "DONE")
  info$candidate_final_equity <- paste(sprintf("%.6f", sw$final_equity), collapse = "|")
  info$candidate_n_trades <- paste(sw$n_trades, collapse = "|")
  info$staged_invariant_bytes <- as.character(attr(sweep, "staged_invariant_bytes") %||% NA)
  of <- list.files(origin_dir, full.names = TRUE)
  origins <- do.call(rbind, lapply(of, function(f) {
    l <- readLines(f, warn = FALSE)
    data.frame(worker_pid = l[[1L]], worker_ledgr_path = l[[2L]], worker_namespace_path = l[[3L]],
               worker_rdb_md5 = l[[4L]], worker_debug = l[[5L]], source_path_sent = if (length(l) >= 6L) l[[6L]] else "")
  }))
  if (is.null(origins)) origins <- data.frame(worker_pid = character(), worker_ledgr_path = character(),
                                              worker_namespace_path = character(), worker_rdb_md5 = character(),
                                              worker_debug = character(), source_path_sent = character())
  utils::write.csv(origins, file.path(out, "worker_origin.csv"), row.names = FALSE)
  info$daemon_origins <- nrow(origins)
  info$daemon_origin_ok <- if (workers > 1L) {
    nrow(origins) == workers && all(origins$worker_ledgr_path == loaded_path) &&
      all(origins$worker_rdb_md5 == rdb_md5) && all(origins$source_path_sent == "") &&
      all(origins$worker_debug == as.character(info$debug))
  } else NA
  rm(sweep, sw)
}
ledgr::ledgr_snapshot_close(snapshot)
mark("snapshot closed")
census("after snapshot close")

marks_df <- cbind(workload = workload, pid = Sys.getpid(), do.call(rbind, marks$rows))
utils::write.csv(marks_df, file.path(out, "marks.csv"), row.names = FALSE)
utils::write.csv(data.frame(key = names(info), value = vapply(info, function(v) as.character(v)[[1L]], "")),
                 file.path(out, "info.csv"), row.names = FALSE)
if (!is.null(capacity$rows)) {
  b <- do.call(rbind, capacity$batches)
  cap <- cbind(capacity$rows,
               terminal_batches = if (is.null(b)) 0L else nrow(b),
               terminal_batch_max_rows = if (is.null(b)) 0L else max(b$rows),
               terminal_batch_max_mib = if (is.null(b)) 0 else max(b$mib))
  utils::write.csv(cap, file.path(out, "capacity.csv"), row.names = FALSE)
}
if (duck) utils::write.csv(do.call(rbind, duckreg$census), file.path(out, "duckdb.csv"), row.names = FALSE)
unlink(work, recursive = TRUE)
cat("I8_WORKER_DONE", workload, mode, "\n")
