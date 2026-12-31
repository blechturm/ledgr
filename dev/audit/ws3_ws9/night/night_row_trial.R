# Owner's trial of one night-sheet row as a plain script, shared mode.
# Rscript row_trial.R <package-root> <plan.csv> <step> <report-dir> [name=value ...]
# Runs the row's chained commands one after the other from the package root
# with the environment the sheet runner gives a step. No power plan, no
# affinity, no guard. Untimed: wall seconds are planning figures only.
a <- commandArgs(TRUE)
stopifnot(length(a) >= 4L)
root <- a[[1L]]; plan <- read.csv(a[[2L]], check.names = FALSE, stringsAsFactors = FALSE)
step <- a[[3L]]; report <- a[[4L]]
settings <- list(report = report)
for (s in a[-(1:4)]) { p <- regexpr("=", s, fixed = TRUE); settings[[substr(s, 1L, p - 1L)]] <- substring(s, p + 1L) }
row <- plan[plan$step == step, , drop = FALSE]
stopifnot(nrow(row) == 1L, !startsWith(row$command, "PENDING:"), !dir.exists(file.path(report, step)))
cmd <- row$command
for (name in names(settings)) cmd <- gsub(paste0("<", name, ">"), settings[[name]], cmd, fixed = TRUE)
stopifnot(!grepl("<[A-Za-z0-9_-]+>", cmd))
tokens_of <- function(s) {  # the sheet runner's own tokenizer (night.R, night_tokens)
  if (length(strsplit(paste0(s, "x"), '"', fixed = TRUE)[[1L]]) %% 2L != 1L) stop("Unbalanced command quoting")
  gsub('"', "", regmatches(s, gregexpr('(?:[^[:space:]"]|"[^"\r\n]*")+', s, perl = TRUE))[[1L]], fixed = TRUE)
}
parts <- strsplit(cmd, " && ", fixed = TRUE)[[1L]]
dir <- file.path(report, step); scratch <- file.path(dir, "temp"); obs <- file.path(dir, "observations")
dir.create(scratch, recursive = TRUE); dir.create(obs, recursive = TRUE)
env <- c("current", TMPDIR = scratch, TMP = scratch, TEMP = scratch,
  CUT33_OBSERVATIONS = obs, CUT43_OBSERVATIONS = obs, WS3_SIDECAR = obs)
if (row$library == "duckdb-2.0.0") {
  lib <- settings[["duckdb-2.0.0-lib"]]; stopifnot(!is.null(lib), dir.exists(lib))
  env[["R_LIBS"]] <- lib
}
out <- file.path(report, paste0(step, "-trial.csv"))
cat("index,script,mode,status,seconds\n", file = out)
started <- Sys.time()
for (i in seq_along(parts)) {
  t <- tokens_of(parts[[i]])
  stopifnot(file.exists(file.path(root, t[[2L]])))
  t0 <- Sys.time()
  r <- processx::run(t[[1L]], t[-1L], env = env, wd = root, error_on_status = FALSE,
    stdout = file.path(dir, sprintf("command-%03d.log", i)), stderr = "2>&1")
  secs <- as.numeric(difftime(Sys.time(), t0, units = "secs"))
  cat(sprintf("%d,%s,%s,%d,%.1f\n", i, basename(t[[2L]]), paste(t[c(3L, 5L)], collapse = " "), r$status, secs),
    file = out, append = TRUE)
  if (r$status != 0L) { cat("TRIAL_FAILED at command", i, "of", length(parts), "\n"); quit(save = "no", status = 2L) }
}
cat(sprintf("TRIAL_COMPLETED %d commands in %.1f minutes\n", length(parts),
  as.numeric(difftime(Sys.time(), started, units = "mins"))))
