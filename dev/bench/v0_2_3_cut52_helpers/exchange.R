# Companion to dev/bench/timing/check.R. Never accepts an invalid record.
# Rscript --vanilla exchange.R --window=aa --record=<attempt>
# Rscript --vanilla exchange.R --window=86 --record=<attempt> --aa-record=<attempt> --candidate=<full sha>
cut52_swaps <- function(b, c) {
  stopifnot(length(b) == 12L, length(c) == 12L, all(is.finite(c(b,c))), all(c(b,c) > 0))
  flags <- outer(0:4095, 2^(0:11), function(i, j) bitwAnd(i, j) != 0L)
  apply(flags, 1L, function(f) stats::median(ifelse(f, b, c)) / stats::median(ifelse(f, c, b)))
}

cut52_verdict <- function(ratio, limit) {
  ifelse(ratio > pmin(1.02, limit), "FAIL", ifelse(ratio > 1, "INVESTIGATE", "TARGET"))
}

cut52_digest <- function(paths) {
  digest::digest(lapply(paths, timing_file_text), algo = "sha256", serializeVersion = 2L)
}

cut52_windows <- function(protocol) {
  rows <- grep("^WS[0-9]+ ", readLines(file.path(protocol$dir, "protocol.md")), value = TRUE)
  windows <- strsplit(rows, " ", fixed = TRUE)
  names(windows) <- substring(vapply(windows, `[[`, "", 1), 3L)
  stopifnot(identical(names(windows), as.character(86:90)))
  out <- lapply(windows, function(row) {
    cells <- strsplit(row[3], ",", fixed = TRUE)[[1]]
    stopifnot(length(cells) == as.integer(row[2]), !anyDuplicated(cells),
              identical(cells, intersect(protocol$cells$cell, cells)))
    cells
  })
  stopifnot(identical(out[["89"]], protocol$cells$cell), identical(out[["90"]], out[["89"]]))
  out
}

cut52_inputs <- function(dir, path, repo, protocol, window, cells, candidate) {
  aa <- window == "aa"
  checked <- timing_check(protocol$dir, path, aa, repo)
  if (!checked$ok) stop(paste(checked$failures$detail, collapse = "\n"))
  s <- timing_read_kv(file.path(path, "session.csv"))
  stopifnot(identical(s$base_commit, "19c05266c99693b8524e58fd34af0d61e86d17bb"),
            identical(s$candidate_commit, if (aa) s$base_commit else candidate),
            identical(s$overlay, "none"), identical(checked$cells$cell, cells))
  files <- file.path(dir, c("exchange.R", "work.txt", if (!aa) "limits.csv"))
  sources <- vapply(files, timing_repo_path, "", repo = repo)
  stopifnot(identical(timing_verify_inputs(repo, s$harness_commit, files, sources), "verified"))
  raw <- timing_read_csv(file.path(path, "raw.csv"))
  expected <- trimws(readLines(file.path(dir, "work.txt")))
  if (!all(raw$work == expected[match(raw$cell, protocol$cells$cell)])) stop("Wrong baseline work")
  list(ratio = checked$cells$ratio, raw = raw,
       hash = cut52_digest(c(files, file.path(protocol$dir, timing_protocol_files),
                             file.path(path, c("session.csv", "raw.csv", "plan.csv", "host.csv")))))
}

cut52_limits <- function(aa, windows) {
  swaps <- lapply(split(aa$raw, aa$raw$cell), function(x) {
    times <- function(a) {
      rows <- x[x$arm == a, ]
      stopifnot(identical(sort(as.integer(rows$pair)), 1:12))
      as.numeric(rows$seconds[order(as.integer(rows$pair))])
    }
    cut52_swaps(times("base"), times("candidate"))
  })
  do.call(rbind, lapply(names(windows), function(w) {
    cells <- windows[[w]]
    limits <- vapply(swaps[cells], stats::quantile, 0, probs = 1 - 0.05/length(cells), type = 7, names = FALSE)
    data.frame(window = w, cell = cells, k = length(cells), aa_hash = aa$hash,
               bound = sprintf("%.17g", pmin(1.02, limits)), row.names = NULL)
  }))
}

cut52_record <- function(df, file) {
  if (file.exists(file)) {
    prior <- timing_read_csv(file)
    if (!identical(prior, data.frame(lapply(df, as.character), stringsAsFactors = FALSE)))
      stop("Frozen file differs: ", file)
  } else utils::write.csv(df, file, row.names = FALSE)
}

cut52_main <- function(dir) {
  repo <- normalizePath(file.path(dir, "../../.."), winslash = "/")
  harness <- file.path(repo, "dev/bench/timing")
  for (f in c("host.R","protocol.R","check.R")) source(file.path(harness, f))
  opt <- timing_args()
  protocol <- timing_read_protocol(file.path(harness, "protocols/cut52-helpers-1"))
  stopifnot(!length(protocol$problems), protocol$pairs == 12L)
  windows <- cut52_windows(protocol)
  window <- opt("window")
  if (identical(window, "selftest")) {
    stopifnot(all(cut52_swaps(rep(1,12),rep(1,12)) == 1),
              identical(cut52_verdict(c(1, 1.001, 1.005001, 1.020001), c(1,1.005,1.005,1.1)),
                        c("TARGET","INVESTIGATE","FAIL","FAIL")))
    z <- cut52_swaps(1:12, 2*(1:12))
    stopifnot(length(z)==4096, z[1]==2, z[4096]==0.5, max(abs(z*rev(z)-1)) < 1e-14)
    cat("SELFTEST PASS\n")
    return(invisible(NULL))
  }
  path <- opt("record")
  aa <- cut52_inputs(dir, if (window=="aa") path else opt("aa-record"), repo, protocol,
                     "aa", protocol$cells$cell, NULL)
  frozen <- file.path(dir, "limits.csv")
  limits <- cut52_limits(aa, windows)
  if (window != "aa") stopifnot(file.exists(frozen), window %in% names(windows))
  cut52_record(limits, frozen)
  if (window=="aa") {
    cat("CALIBRATED", aa$hash, "\n")
    return(invisible(NULL))
  }
  cur <- cut52_inputs(dir, path, repo, protocol, window, windows[[window]], opt("candidate"))
  v <- limits[limits$window == window, , drop = FALSE]
  v$attempt_hash <- cur$hash
  v$ratio <- sprintf("%.17g", cur$ratio)
  v$result <- cut52_verdict(cur$ratio, as.numeric(v$bound))
  cut52_record(v, file.path(path, "verdicts.csv"))
  print(v[c("cell","ratio","bound","result")], row.names = FALSE)
  if (any(v$result=="FAIL")) stop("Cell above bound")
  if (any(v$result=="INVESTIGATE")) message("Attribution required before close")
}

if (sys.nframe() == 0L) {
  script <- sub("^--file=", "", grep("^--file=", commandArgs(FALSE), value = TRUE)[[1L]])
  cut52_main(dirname(normalizePath(script, winslash = "/")))
}
