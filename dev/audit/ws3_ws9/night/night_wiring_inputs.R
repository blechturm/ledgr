# Prepare launch evidence and manifests for the night sheet's existing drivers.
args <- commandArgs(TRUE)
night <- "dev/audit/ws3_ws9/night"
rscript <- file.path(R.home("bin"), "Rscript.exe")
mode <- args[[1L]]
args <- args[-1L]

if (mode == "booked-grid") {
  # The outer night runner guards the process tree for this booked slot.
  stopifnot(length(args) == 7L)
  result <- args[[6L]]
  launch <- paste0(result, ".launch.csv")
  stopifnot(!file.exists(result), !file.exists(launch))
  started <- as.numeric(Sys.time())
  worker <- processx::run(rscript, c("--vanilla", file.path(night, "measure/grids.R"),
    "run", args, "booked"), stdout = "", stderr = "", error_on_status = FALSE)
  wall <- as.numeric(Sys.time()) - started
  write.csv(data.frame(file = basename(result), status = worker$status, wall_seconds = wall),
    launch, row.names = FALSE)
  quit(save = "no", status = worker$status)
}

if (mode == "short-manifest") {
  # The shared checker has already accepted these slots. The four reset
  # commands precede this step in the same fail-fast chain.
  stopifnot(length(args) == 4L, !file.exists(args[[2L]]))
  raw <- read.csv(args[[1L]], stringsAsFactors = FALSE)
  stopifnot(nrow(raw) == 16L, all(raw$outcome == "ok"), !anyNA(raw$pid),
    !anyDuplicated(raw$pid), all(raw$arm %in% c("base", "candidate")),
    sum(raw$arm == "base") == 8L)
  arm_build <- setNames(args[3:4], c("base", "candidate"))
  paired <- data.frame(cell = raw$arm, repetition = raw$pair, file = paste0("slot_", raw$pid, ".rds"),
    mode = "clock", build = unname(arm_build[raw$arm]), reset = FALSE)
  arms <- rep(names(arm_build), each = 2L)
  reps <- rep(1:2, times = 2L)
  resets <- data.frame(cell = paste0("reset-", arms), repetition = reps,
    file = paste0("reset-", arms, "-", reps, ".rds"), mode = "reset",
    build = unname(arm_build[arms]), reset = TRUE)
  write.csv(transform(rbind(paired, resets), n = 100L, flat = FALSE, exit_status = 0L),
    args[[2L]], row.names = FALSE)
  quit(save = "no")
}

stopifnot(mode == "cut56-declare", length(args) == 6L)
deps <- args[[1L]]
out <- args[[2L]]
protocol <- args[[3L]]
base <- args[[4L]]
candidate <- args[[5L]]
label <- args[[6L]]
dir.create(out, recursive = TRUE, showWarnings = FALSE)
registry <- file.path(out, "reference-registry.csv")
stopifnot(!file.exists(registry))
reference <- normalizePath(file.path(night, "cut56_fields/base-sweep.csv"), winslash = "/", mustWork = TRUE)
write.csv(data.frame(path = reference), registry, row.names = FALSE)
paired <- file.path(out, label)
runner <- c("dev/bench/timing/runner.R", paste0("--protocol=", protocol),
  paste0("--base=", base), paste0("--candidate=", candidate), paste0("--label=", label), paste0("--out=", paired))
command <- paste(shQuote(c(rscript, runner)), collapse = " ")
declaration <- processx::run(rscript, c("--vanilla", file.path(night, "declare.R"),
  deps, registry, ".", base, candidate, file.path(out, "archive-precheck.csv"),
  "8c5e7fda-e8bf-4a96-9a85-a6e23a8c635c", "0xFFFF", label, paired, "precheck"),
  env = c("current", LEDGR_DECLARE_COMMAND = command), stdout = "", stderr = "", error_on_status = FALSE)
quit(save = "no", status = declaration$status)
