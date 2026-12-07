# Companion for Cut 33 protocol: fresh installed-arm processes for the
# three-size fact series and four-size physical-layout bar series. Never
# use this leg for the installed Sharadar or tiny adoption verdicts.
args <- commandArgs(trailingOnly = TRUE)
here <- dirname(sub("^--file=", "", grep("^--file=", commandArgs(FALSE), value = TRUE)[[1L]]))
worker <- "--worker" %in% args
if (worker) {
  get_arg <- function(k) sub(paste0("^--", k, "="), "",
    grep(paste0("^--", k, "="), args, value = TRUE))
  path <- normalizePath(get_arg("lib"), winslash = "/")
  .libPaths(c(path, .libPaths()))
  library(ledgr)
  stopifnot(identical(normalizePath(dirname(find.package("ledgr")), winslash = "/"), path))
  path <- normalizePath(file.path(here, "../timing/protocols/cut33-snapshot-1/workloads.R"))
  source(path)
  got <- cut33_snapshot(list(fixture = get_arg("cell"), threads = "1", growth = TRUE), tempdir())
  cat("CUT33_COLD=", sprintf("%.9f", got$seconds[["cold"]]), "\n", sep = "")
} else {
  stopifnot(length(args) == 3L, nzchar(Sys.getenv("CUT33_INPUTS")))
  libs <- stats::setNames(args[1:2], c("base", "candidate"))
  out <- args[[3L]]
  stopifnot(!file.exists(out), dir.create(out, recursive = TRUE))
  Sys.setenv(CUT33_OBSERVATIONS = normalizePath(out))
  bar_n <- c(500000L, 1000000L, 2000000L, 5000000L)
  fact_n <- c(100000L, 400000L, 800000L)
  fixtures <- c(paste0("instrument_", bar_n), paste0("date_", bar_n), "facts_100000", "facts_400000", "large_facts")
  series <- rep(c("instrument", "date", "facts"), c(4L, 4L, 3L))
  sizes <- c(bar_n, bar_n, fact_n)
  n <- 0L
  results <- vector("list", 6L * length(fixtures))
  for (i in seq_along(fixtures)) {
    for (j in seq_len(3L)) {
      for (arm in if (j == 2L) rev(names(libs)) else names(libs)) {
        n <- n + 1L
        ret <- processx::run(file.path(R.home("bin"), "Rscript"), c("--vanilla", file.path(here, "run-growth.R"),
          "--worker", paste0("--lib=", libs[[arm]]), paste0("--slot=", n), paste0("--arm=", arm),
          paste0("--cell=", fixtures[[i]])))
        line <- grep("^CUT33_COLD=", strsplit(ret$stdout, "\n", fixed = TRUE)[[1L]], value = TRUE)
        stopifnot(length(line) == 1L)
        row <- utils::read.csv(file.path(out, paste0(n, ".csv")))
        row$seconds <- as.numeric(sub("^CUT33_COLD=", "", line))
        stopifnot(row$threads == 1L, is.finite(row$seconds), row$seconds > 0)
        results[[n]] <- cbind(series = series[[i]], rows = sizes[[i]], repetition = j, row)
      }
    }
  }
  raw <- do.call(rbind, results)
  utils::write.csv(raw, file.path(out, "growth.csv"), row.names = FALSE)
  med <- aggregate(seconds ~ series + arm + rows, raw, median)
  exponents <- lapply(split(med, list(med$series, med$arm), drop = TRUE), function(run) {
    a <- which.min(run$rows)
    b <- which.max(run$rows)
    data.frame(series = run$series[[1L]], arm = run$arm[[1L]],
      exponent = log(run$seconds[b] / run$seconds[a]) / log(run$rows[b] / run$rows[a]))
  })
  ans <- do.call(rbind, exponents)
  utils::write.csv(ans, file.path(out, "growth-exponents.csv"), row.names = FALSE)
  print(ans, row.names = FALSE)
  if (any(ans$exponent[ans$arm == "candidate"] > 1.10)) quit(status = 1L)
}
