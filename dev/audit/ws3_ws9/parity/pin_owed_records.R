# Usage: Rscript --vanilla pin_owed_records.R <current-lib> <checkout> <prep6-capture> <pin-captures> <fresh-out>
# Standalone old/new seed formula evaluation; public current grid admission.
a <- commandArgs(TRUE)
stopifnot(length(a) == 5L, !dir.exists(a[[5L]]), startsWith(a[[5L]], "E:/ledgr-tmp/pin-port-all/"))
.libPaths(c(normalizePath(a[[1L]], winslash = "/"), .libPaths()))
suppressPackageStartupMessages(library(ledgr))
dir.create(a[[5L]], recursive = TRUE); out <- a[[5L]]
for (expr in parse(file.path(a[[2L]], "dev/bench/v0_2_3_output_freeze/lib.R")))
  if (is.call(expr) && identical(expr[[1L]], as.name("<-")) &&
      as.character(expr[[2L]]) %in% c("a0_fmt_atomic", "a0_str", "a0_flat")) eval(expr)
# Inverse of the recorded prefix-free codec. Preserve scalar storage types,
# vector names, list order and NULL entries. Refuse unneeded object classes.
unflat <- function(text) {
  i <- 1L
  char <- function() substr(text, i, i)
  string <- function() {
    if (char() == "~") { i <<- i + 1L; return(NA_character_) }
    j <- i
    while (substr(text, j, j) != ":") j <- j + 1L
    n <- as.integer(substr(text, i, j - 1L)); i <<- j + n + 1L
    if (!n) "" else substr(text, j + 1L, j + n)
  }
  value <- function() {
    tag <- char(); i <<- i + 1L
    if (tag == "N") return(NULL)
    stopifnot(tag %in% c("L", "A"))
    cls <- string(); stopifnot(char() == "["); i <<- i + 1L
    j <- i
    while (substr(text, j, j) != "]") j <- j + 1L
    n <- as.integer(substr(text, i, j - 1L)); i <<- j + 2L
    x <- vector("list", n); keys <- rep(NA_character_, n)
    for (k in seq_len(n)) {
      if (char() == "@") { i <<- i + 1L; keys[[k]] <- string() }
      else if (char() == "#") i <<- i + 1L
      x[k] <- list(if (tag == "L") value() else string())
    }
    stopifnot(char() == ")"); i <<- i + 1L
    if (tag == "A") {
      x <- unlist(x, use.names = FALSE)
      if (!length(x)) x <- character()
      x <- switch(cls, numeric = as.numeric(x), integer = as.integer(x), logical = as.logical(x),
        character = x, POSIXct = as.POSIXct(x, format = "%Y-%m-%dT%H:%M:%SZ", tz = "UTC"),
        Date = as.Date(x), stop("Unsupported atomic class: ", cls))
      if (cls == "character") {
        # Candidate text here has no escaped control characters or slashes.
        stopifnot(!any(grepl("\\", x, fixed = TRUE), na.rm = TRUE))
      }
    } else stopifnot(cls == "list")
    if (any(!is.na(keys))) { stopifnot(!anyNA(keys)); names(x) <- keys }
    x
  }
  x <- value(); stopifnot(i == nchar(text) + 1L)
  x
}
canonical <- function(x) {
  if (is.null(x)) return(NULL)
  if (is.atomic(x) && !is.null(names(x)) && length(x)) x <- as.list(x)
  if (is.list(x)) {
    if (!is.null(names(x))) x <- x[order(names(x), method = "radix")]
    x <- lapply(x, canonical)
  }
  x
}
old_seed <- function(seed, label, params, features) {
  if (is.null(seed)) return(NA_integer_)
  raw <- list(feature_params = features, strategy_params = params)
  payload <- yyjsonr::write_json_str(canonical(list(base_seed = seed,
    salt = list(run_id = label, params = raw))), opts = yyjsonr::opts_write_json(
      pretty = FALSE, auto_unbox = TRUE, digits = -1L, null = "null", num_specials = "null"))
  h <- digest::digest(payload, algo = "sha256", serialize = FALSE)
  starts <- seq.int(1L, 31L, by = 6L)
  as.integer(sum(as.numeric(vapply(substring(h, starts, starts + 5L), strtoi, 0L, base = 16L)) *
    c(1, 17, 257, 4099, 65537, 104729)) %% 2147483647 + 1)
}
hash_body <- function(x) digest::digest(x, algo = "sha256", serialize = TRUE,
  serializeVersion = 2L, skip = "auto", raw = TRUE)
new_seed <- function(seed, params, features) {
  # Exported constructor performs the current typed parameter admission and
  # root ordering; no internal parameter or candidate function is called.
  grid <- ledgr_grid_named(check = list(strategy = params, feature = features))
  p <- grid$params[[1L]]
  sh <- hash_body(list("ledgr.parameter", 1L, "strategy", p$strategy_params))
  fh <- hash_body(list("ledgr.parameter", 1L, "feature", p$feature_params))
  if (is.null(seed)) return(NA_integer_)
  h <- hash_body(list("ledgr.candidate_seed", 1L, "sweep", seed, NULL, NULL, sh, fh))
  as.integer(sum(as.integer(h[1:4]) * c(16777216, 65536, 256, 1)) %% 2147483647 + 1)
}
same <- function(x, y) identical(x, y) || (length(x) == 1L && length(y) == 1L && is.na(x) && is.na(y))
kinds <- read.csv(file.path(a[[2L]], "dev/audit/ws3_ws9/parity/pin_port_all_40343f75_kinds.csv"))
paths <- strsplit(kinds$which[[77L]], "; ", fixed = TRUE)[[1L]]
stopifnot(length(paths) == 44L)
captures <- readRDS(file.path(a[[4L]], "original_captures.rds"))
gate <- read.csv(file.path(a[[4L]], "table_digests.csv"))
stopifnot(nrow(gate) == 60L, all(gate$equal), length(captures) == 6L)
seed_rows <- capture_rows <- list()
for (path in paths) {
  w <- sub("/.*", "", path); p <- substring(path, nchar(w) + 2L)
  d <- readRDS(file.path(a[[3L]], paste0(w, "_tables.rds")))
  for (arm in c("oracle", "now")) {
    sw <- d[[arm]][[p]]$sweep
    for (j in seq_len(nrow(sw))) {
      sp <- unflat(sw$params[[j]]); fp <- unflat(sw$feature_params[[j]])
      stopifnot(identical(a0_flat(sp), sw$params[[j]]), identical(a0_flat(fp), sw$feature_params[[j]]))
      provenance <- unflat(sw$provenance[[j]])
      seed <- provenance$master_seed
      if (length(seed) && is.na(seed)) seed <- NULL
      v0 <- old_seed(seed, sw$candidate_id[[j]], sp, fp); v1 <- new_seed(seed, sp, fp)
      expected <- as.integer(sw$execution_seed[[j]])
      seed_rows[[length(seed_rows) + 1L]] <- data.frame(workload = w, path = p, arm = arm,
        candidate_row = sw$candidate_row[[j]], candidate_id = sw$candidate_id[[j]],
        params = sw$params[[j]], feature_params = sw$feature_params[[j]], master_seed = seed,
        recorded_seed = expected, old_formula = v0, new_formula = v1,
        own_rule_equal = same(expected, if (arm == "oracle") v0 else v1),
        port_capture = ".pin_port" %in% names(sp))
      if (arm == "now" && w %in% names(captures)) {
        cap <- captures[[w]]$captures
        stopifnot(identical(names(cap$values), names(sp$.pin_port)))
        for (key in names(cap$values)) capture_rows[[length(capture_rows) + 1L]] <- data.frame(
          workload = w, path = p, candidate_row = sw$candidate_row[[j]], key = key,
          closure_path = cap$paths[[key]], captured = a0_flat(cap$values[[key]]),
          ported = a0_flat(sp$.pin_port[[key]]), equal = identical(cap$values[[key]], sp$.pin_port[[key]]))
      }
    }
  }
}
write.csv(do.call(rbind, seed_rows), file.path(out, "seed_checks.csv"), row.names = FALSE)
write.csv(do.call(rbind, capture_rows), file.path(out, "capture_checks.csv"), row.names = FALSE)
cat("Seed records:", length(seed_rows), "own-rule matches:", sum(vapply(seed_rows, function(r) r$own_rule_equal, TRUE)), "\n")
cat("Capture values:", length(capture_rows), "matches:", sum(vapply(capture_rows, function(r) r$equal, TRUE)), "\n")
