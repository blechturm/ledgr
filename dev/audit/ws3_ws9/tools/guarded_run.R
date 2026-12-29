# Run one R script in a fresh process with its temporary files in a given
# directory, and stop it if it passes a memory or time limit or if the
# machine runs short of free memory.
#
# Usage: Rscript dev/audit/ws3_ws9/tools/guarded_run.R <temp dir> <max GiB> <max minutes> <min free GiB> <script> [args...]
#
# The child is `Rscript --vanilla <script> [args...]` with TMPDIR, TMP and
# TEMP set to <temp dir>, which is created if missing. Its output is passed
# through. The last line reports the child's peak working set as this
# wrapper saw it (sampled once a second), the lowest free memory, the elapsed
# time and the exit status. The wrapper exits with the child's status, or 9
# when it stopped the child.

a <- commandArgs(trailingOnly = TRUE)
stopifnot(length(a) >= 5L)
temp <- a[[1L]]
limit_gib <- as.numeric(a[[2L]])
limit_min <- as.numeric(a[[3L]])
floor_gib <- as.numeric(a[[4L]])
dir.create(temp, recursive = TRUE, showWarnings = FALSE)
stopifnot(dir.exists(temp))
temp <- normalizePath(temp, winslash = "/")
child <- processx::process$new(
  file.path(R.home("bin"), "Rscript"), c("--vanilla", a[-(1:4)]),
  env = c("current", TMPDIR = temp, TMP = temp, TEMP = temp),
  stdout = "", stderr = "2>&1"
)
started <- Sys.time()
peak <- 0
lowest <- Inf
stopped <- ""
while (child$is_alive()) {
  Sys.sleep(1)
  used <- tryCatch(as.numeric(ps::ps_memory_info(child$as_ps_handle())[["rss"]]) / 2^30, error = function(e) NA_real_)
  free <- as.numeric(ps::ps_system_memory()[["avail"]]) / 2^30
  minutes <- as.numeric(difftime(Sys.time(), started, units = "mins"))
  if (!is.na(used)) peak <- max(peak, used)
  lowest <- min(lowest, free)
  if (!is.na(used) && used > limit_gib) stopped <- sprintf("memory %.1f GiB over the %.1f GiB limit", used, limit_gib)
  if (minutes > limit_min) stopped <- sprintf("%.1f minutes over the %.1f minute limit", minutes, limit_min)
  if (free < floor_gib) stopped <- sprintf("free memory %.1f GiB under the %.1f GiB floor", free, floor_gib)
  if (nzchar(stopped)) {
    child$kill()
    break
  }
}
status <- if (nzchar(stopped)) 9L else child$get_exit_status()
cat(sprintf("GUARD peak %.2f GiB | lowest free %.1f GiB | %.1f min | %s\n", peak, lowest,
            as.numeric(difftime(Sys.time(), started, units = "mins")),
            if (nzchar(stopped)) paste("STOPPED:", stopped) else paste("exit", status)))
quit(status = status)
