# Controls for the observation points (a) and (b) (oracle_points.R; LDG-3292
# O1): each scenario runs oracle_candidate.R in a child process on one or two
# workloads, with or without a --points-control, and requires the runner's
# exit status, the point check's reason and the effect on the workload's
# tables against the pin's record. The records are only read.
#
#   LEDGR_INTERNAL_DEBUG=0|1 Rscript oracle_points_controls.R --lib=<library>
#     --records=<pin outcomes> --scratch=<empty dir> --out=<csv>
#
# Scenarios:
# - positive: witness_capacity and witness_prefix_reads under the points: exit
#   0, both OK, their point-dependent tables identical to the record;
# - k_mismatch: point (a) lowers witness_capacity to 3, not its declared 2:
#   the point check fails ("declared capacity") and run_diagnostics differs;
# - no_capacity_point: the (a) replacements are not installed: the point check
#   fails (no effective capacity) and run_diagnostics differs from the record;
# - reader_count_off: the reader's count is one too high: prefix_reads differs;
# - recon_refusal: a test-only refusal right after commitment on pulse 2: the
#   pulse-2 strategy read is the last read; there is no pulse-2 reconciliation read.
local({
  argv <- commandArgs(TRUE)
  arg <- function(n) sub(paste0("^--", n, "="), "", grep(paste0("^--", n, "="), argv, value = TRUE)[[1L]])
  here <- dirname(normalizePath(sub("^--file=", "", grep("^--file=", commandArgs(FALSE), value = TRUE)[[1L]]), winslash = "/"))
  assign("pc", list(here = here, lib = arg("lib"), records = arg("records"), scratch = arg("scratch"), out = arg("out")), globalenv())
})
rscript <- file.path(R.home("bin"), "Rscript.exe")
dir.create(pc$scratch, recursive = TRUE, showWarnings = FALSE)
debug <- Sys.getenv("LEDGR_INTERNAL_DEBUG", "0")
results <- list()
run <- function(tag, workloads, control = "") {
  out <- file.path(pc$scratch, tag)
  log <- suppressWarnings(system2(rscript, c(file.path(pc$here, "oracle_candidate.R"), paste0("--lib=", pc$lib),
    paste0("--out=", out), paste0("--workloads=", paste(workloads, collapse = ",")),
    if (nzchar(control)) paste0("--points-control=", control)), stdout = TRUE, stderr = TRUE))
  pts <- file.path(out, sprintf("points_debug%s.csv", debug))
  list(status = attr(log, "status") %||% 0L, points = if (file.exists(pts)) utils::read.csv(pts, stringsAsFactors = FALSE),
       table = function(id, path, t) readRDS(file.path(out, "gate", paste0(id, "_lean.rds")))[[path]][[t]],
       record = function(id, path, t) readRDS(file.path(pc$records, "gate", paste0(id, ".rds")))[[path]][[t]])
}
`%||%` <- function(a, b) if (is.null(a)) b else a
record <- function(tag, ok, detail) {
  results[[length(results) + 1L]] <<- data.frame(scenario = tag, debug = debug, verdict = if (isTRUE(ok)) "OK" else "CONTROL FAILED",
    detail = detail, stringsAsFactors = FALSE)
  cat(sprintf("%-20s %s  %s\n", tag, if (isTRUE(ok)) "OK" else "CONTROL FAILED", detail))
}
same <- function(r, id, path, t) identical(r$table(id, path, t), r$record(id, path, t))

r <- run("positive", c("witness_capacity", "witness_prefix_reads"))
record("positive", r$status == 0L && all(r$points$verdict == "OK") && same(r, "witness_capacity", "run", "run_diagnostics") &&
  same(r, "witness_prefix_reads", "run", "prefix_reads"), sprintf("exit %s; points %s", r$status, paste(r$points$verdict, collapse = "/")))
r <- run("k_mismatch", "witness_capacity", "k_mismatch")
record("k_mismatch", r$status == 1L && grepl("declared capacity", r$points$problems[[1L]], fixed = TRUE) &&
  !same(r, "witness_capacity", "run", "run_diagnostics"), r$points$problems[[1L]])
r <- run("no_capacity_point", "witness_capacity", "no_capacity_point")
record("no_capacity_point", r$status == 1L && grepl("effective envelope capacity", r$points$problems[[1L]], fixed = TRUE) &&
  !same(r, "witness_capacity", "run", "run_diagnostics"), r$points$problems[[1L]])
r <- run("reader_count_off", "witness_prefix_reads", "reader_count_off")
record("reader_count_off", !same(r, "witness_prefix_reads", "run", "prefix_reads"), sprintf("exit %s; prefix_reads differs from the record", r$status))
r <- run("recon_refusal", "witness_prefix_reads", "recon_refusal")
p <- r$table("witness_prefix_reads", "run", "prefix_reads")
rc <- r$table("witness_prefix_reads", "run", "run_conditions")
strategy_days <- p$ts_utc[p$ts_utc != "reconciliation"]
ok <- NROW(p) >= 2L && p$ts_utc[[NROW(p)]] != "reconciliation" && length(strategy_days) == 2L &&
  sum(p$ts_utc == "reconciliation") == 1L && any(grepl("o1_control_refusal", rc$class, fixed = TRUE))
record("recon_refusal", ok, sprintf("reads: %s; condition: %s", paste(p$ts_utc, collapse = ", "), paste(rc$class, collapse = " | ")))
res <- do.call(rbind, results)
utils::write.csv(res, pc$out, row.names = FALSE)
cat(if (all(res$verdict == "OK")) "POINT CONTROLS PASS\n" else "POINT CONTROLS FAIL\n")
quit(save = "no", status = if (all(res$verdict == "OK")) 0L else 1L)
