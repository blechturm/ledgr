# LDG-3292 item 8: runs the resource-gate cells on both arms, alternating,
# and samples every measured process. Launch it from a neutral working
# directory (never a ledgr source tree) through PowerShell with P-core
# affinity 0xFFFF, so every worker and daemon inherits the mask:
#
#   Rscript driver.R --pin=<pin lib> --cand=<candidate lib> --work=<new dir> --plan=smoke|record
#
# Each cell starts one or two worker.R processes at once (two = LDG-3217's
# "two workers": two harness processes, no product transport) or one sweep
# worker whose ledgr_sweep() starts its own daemons. This process samples
# the private commit and working set of every worker and sweep daemon about
# every 20 ms into <cell>/samples.csv; the
# worker's timestamped marks cut the samples into phase windows
# (summarize.R). Arms alternate within every repetition.

arg <- function(name, default = NULL) {
  hit <- grep(paste0("^--", name, "="), commandArgs(TRUE), value = TRUE)
  if (length(hit)) sub(paste0("^--", name, "="), "", hit[[1L]]) else default
}
need <- function(name) arg(name) %||% stop("Missing --", name, "=.", call. = FALSE)
here <- dirname(normalizePath(sub("^--file=", "", grep("^--file=", commandArgs(FALSE), value = TRUE)[[1L]]), winslash = "/"))
if (file.exists(file.path(getwd(), "DESCRIPTION"))) stop("Launch from a neutral working directory.", call. = FALSE)
user <- "C:/Users/maxth/AppData/Local/R/win-library/4.6"
.libPaths(unique(c(if (dir.exists(user)) user, .libPaths())))
arms <- c(pin = normalizePath(need("pin"), winslash = "/"), cand = normalizePath(need("cand"), winslash = "/"))
work <- normalizePath(need("work"), winslash = "/", mustWork = FALSE)
plan <- need("plan")
dir.create(work, recursive = TRUE, showWarnings = FALSE)
rscript <- file.path(R.home("bin"), "Rscript.exe")
worker <- file.path(here, "worker.R")
logf <- file.path(work, "driver_log.csv")
say <- function(...) {
  line <- paste0(format(Sys.time(), "%Y-%m-%d %H:%M:%S"), " ", paste0(...))
  cat(line, "\n")
  cat(line, "\n", file = file.path(work, "driver.log"), append = TRUE)
}
me <- ps::ps_handle()
power <- paste(system2("powercfg", "/getactivescheme", stdout = TRUE), collapse = " ")
affinity <- tryCatch(paste(range(ps::ps_get_cpu_affinity(me)), collapse = "-"), error = function(e) NA_character_)
say("driver pid ", Sys.getpid(), "; wd ", getwd(), "; plan ", plan, "; power ", power, "; affinity cpus ", affinity)
foreign_r <- function() {
  mine <- c(Sys.getpid(), vapply(tryCatch(ps::ps_children(me, recursive = TRUE), error = function(e) list()), ps::ps_pid, 0))
  procs <- ps::ps()
  r <- procs[tolower(procs$name) %in% c("rscript.exe", "rterm.exe", "r.exe", "rsession.exe", "ark.exe") & !procs$pid %in% mine, ]
  paste(sprintf("%s:%d", r$name, r$pid), collapse = ";")
}

# Prepares one sealed store per arm and workload (unsampled).
prepare <- function(workloads) {
  for (wl in workloads) for (a in names(arms)) {
    db <- file.path(work, "stores", a, paste0(wl, ".duckdb"))
    if (file.exists(db)) next
    dir.create(dirname(db), recursive = TRUE, showWarnings = FALSE)
    log <- file.path(work, "stores", a, paste0(wl, ".log"))
    st <- system2(rscript, c(shQuote(worker), paste0("--lib=", arms[[a]]), "--mode=prepare",
                             paste0("--workload=", wl), shQuote(paste0("--db=", db))), stdout = log, stderr = log)
    say("prepared ", a, " ", wl, " status ", st)
    if (!identical(st, 0L)) stop("prepare failed: ", a, " ", wl, call. = FALSE)
  }
}

# One sampled cell.
cell <- function(id, a, wl, mode, procs = 1L, workers = 1L, duck = FALSE) {
  dir <- file.path(work, "cells", id)
  if (dir.exists(dir)) stop("cell exists: ", id, call. = FALSE)
  dir.create(dir, recursive = TRUE)
  db <- file.path(work, "stores", a, paste0(wl, ".duckdb"))
  foreign <- foreign_r()
  t0 <- as.numeric(Sys.time())
  handles <- list()
  parent <- new.env()
  keep <- list()
  for (i in seq_len(procs)) {
    log <- file.path(dir, sprintf("worker_%d.log", i))
    args <- c(worker, paste0("--lib=", arms[[a]]), paste0("--mode=", mode), paste0("--workload=", wl),
              paste0("--db=", db), paste0("--out=", file.path(dir, sprintf("worker_%d", i))),
              if (identical(mode, "sweep")) paste0("--workers=", workers), if (duck) "--duck=1")
    # Held in `keep` for the whole cell: processx kills a collected process.
    p <- processx::process$new(rscript, args, stdout = log, stderr = "2>&1", wd = getwd())
    keep[[i]] <- p
    key <- as.character(p$get_pid())
    handles[[key]] <- p$as_ps_handle()
    parent[[key]] <- Sys.getpid()
  }
  samples <- vector("list", 200000L)
  ns <- 0L
  last_scan <- -Inf
  repeat {
    now <- as.numeric(Sys.time())
    # No process-table walk while sampling (ps_children() lists every process
    # on Windows and stretched the first record's interval to about 4 s):
    # the workers are known from processx, and sweep daemons are added from
    # the pid each one writes into its worker's origin directory when ledgr
    # loads on it (worker.R).
    if (now - last_scan >= 0.25) {
      for (f in list.files(file.path(dir, sprintf("worker_%d", seq_len(procs)), "origin"), full.names = TRUE)) {
        key <- sub("^worker_([0-9]+)[.]txt$", "\\1", basename(f))
        if (is.null(handles[[key]])) {
          h <- tryCatch(ps::ps_handle(as.integer(key)), error = function(e) NULL)
          if (!is.null(h)) {
            handles[[key]] <- h
            parent[[key]] <- tryCatch(ps::ps_ppid(h), error = function(e) NA_integer_)
          }
        }
      }
      last_scan <- now
      if (!any(vapply(keep, function(p) p$is_alive(), TRUE))) break
      if (now - t0 > 3600) stop("cell exceeded an hour: ", id, call. = FALSE)
    }
    for (key in names(handles)) {
      m <- tryCatch(ps::ps_memory_info(handles[[key]]), error = function(e) NULL)
      if (is.null(m)) next
      ns <- ns + 1L
      if (ns > length(samples)) length(samples) <- 2L * length(samples)
      samples[[ns]] <- c(now, as.numeric(key), m[["pagefile"]] / 2^20, m[["wset"]] / 2^20)
    }
    Sys.sleep(0.02)
  }
  s <- do.call(rbind, samples[seq_len(ns)])
  s <- data.frame(t = s[, 1L], pid = s[, 2L], private_mib = s[, 3L], wset_mib = s[, 4L])
  s$ppid <- vapply(as.character(s$pid), function(k) as.numeric(parent[[k]]), 0)
  utils::write.csv(s, file.path(dir, "samples.csv"), row.names = FALSE)
  done <- vapply(seq_len(procs), function(i) file.exists(file.path(dir, sprintf("worker_%d", i), "info.csv")), TRUE)
  meta <- data.frame(cell = id, arm = a, lib = arms[[a]], workload = wl, mode = mode, procs = procs, workers = workers,
                     duck = duck, started = t0, seconds = round(as.numeric(Sys.time()) - t0, 1), completed = sum(done),
                     processes_seen = length(handles), samples = ns,
                     mean_interval_s = round((max(s$t) - min(s$t)) / max(1, length(unique(s$t)) - 1), 3),
                     power_plan = if (grepl("High performance", power)) "High performance" else power,
                     driver_affinity_cpus = affinity, foreign_r = foreign)
  utils::write.csv(meta, file.path(dir, "cell.csv"), row.names = FALSE)
  say("cell ", id, " ", a, " ", wl, " ", mode, " procs=", procs, " workers=", workers, " duck=", duck,
      " completed ", sum(done), "/", procs, " in ", meta$seconds, " s")
  if (!all(done)) stop("cell failed: ", id, call. = FALSE)
}

alt <- function(rep) if (rep %% 2L == 1L) c("pin", "cand") else c("cand", "pin")
all_workloads <- c("momentum_500x1260", "momentum_500x2520", "momentum_500x5040", "fill_heavy_500x1260",
                   "crossover_10x7200", "exception_heavy_200x500")
if (identical(plan, "smoke")) {
  prepare("exception_heavy_200x500")
  for (a in alt(1L)) cell(paste0("smoke_run_", a), a, "exception_heavy_200x500", "run")
  for (a in alt(1L)) cell(paste0("smoke_duck_", a), a, "exception_heavy_200x500", "run", duck = TRUE)
  for (a in alt(1L)) cell(paste0("smoke_sweep_", a), a, "exception_heavy_200x500", "sweep", workers = 2L, duck = TRUE)
} else if (identical(plan, "record")) {
  prepare(all_workloads)
  for (rep in 1:2) {
    for (wl in all_workloads) for (a in alt(rep)) cell(sprintf("run_%s_%s_p1_r%d", wl, a, rep), a, wl, "run")
    for (wl in all_workloads[1:3]) for (a in alt(rep)) cell(sprintf("run_%s_%s_p2_r%d", wl, a, rep), a, wl, "run", procs = 2L)
    for (w in c(2L, 1L)) for (a in alt(rep)) {
      cell(sprintf("sweep_momentum_500x2520_%s_w%d_r%d", a, w, rep), a, "momentum_500x2520", "sweep", workers = w)
    }
  }
  for (a in alt(1L)) {
    cell(sprintf("duck_run_momentum_500x1260_%s", a), a, "momentum_500x1260", "run", duck = TRUE)
    cell(sprintf("duck_run_exception_heavy_200x500_%s", a), a, "exception_heavy_200x500", "run", duck = TRUE)
    cell(sprintf("duck_sweep_momentum_500x1260_%s", a), a, "momentum_500x1260", "sweep", workers = 2L, duck = TRUE)
  }
}
say("DRIVER_DONE ", plan)
