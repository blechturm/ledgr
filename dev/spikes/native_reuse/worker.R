args <- commandArgs(TRUE)
here <- dirname(normalizePath(sub("^--file=", "", grep("^--file=", commandArgs(), value = TRUE))))
source(file.path(here, "../native_persistence/probe.R"))
source(file.path(here, "../parameter_identity/observe.R"))
source(file.path(here, "projection.R"))
execute <- function(ex, x, id, seed) {
  seen$input <- NULL
  bt <- ledgr_run(ex, params = x$strategy, feature_params = x$feature, run_id = id, seed = seed)
  on.exit(close(bt))
  stopifnot(same(seen$input, x$strategy), same(bt$config$feature_params, x$feature))
  list(fills = ledgr_results(bt, "fills"), equity = ledgr_results(bt, "equity"))
}
# Values come from real sweep picks except for the refused value-only input.
cases <- function() {
  f <- factor("long", levels = c("short", "long", "unused"))
  alt <- f
  attributes(alt) <- rev(attributes(f))
  limits <- list(as.Date("2024-01-01"), as.POSIXct("2024-01-01", tz = "UTC"),
                 side = f, text = c("caf\u00e9", NA_character_), missing = NA_integer_,
                 flags = c(TRUE, NA), absent = NULL, none = list(),
                 unnamed = numeric(), named = setNames(numeric(), character()),
                 risk = list(max = 3L, band = c(0.1, high = 0.3)))
  limits$integer_day <- structure(19000L, class = "Date")
  other <- limits
  attributes(other[[2]]) <- rev(attributes(other[[2]]))
  other$side <- alt
  list(front = list(weights = c(front = 1, back = 2)),
       back = list(weights = c(back = 2, front = 1)),
       vector = list(weights = c(1, 2)), pair = list(weights = list(1, 2)),
       plus = list(weights = as.numeric("0")), minus = list(weights = -as.numeric("0")),
       built = list(weights = 1:2, limits = limits),
       alternate = list(limits = other, weights = c(1L, 2L)),
       changed = list(weights = 1:2, limits = within_limits(limits)),
       missing = list(weights = NA_real_))
}
within_limits <- function(x) {
  x$risk$max <- 4L
  x
}
make_ex <- function(s) {
  ledgr_experiment(s, function(ctx, params) {
    t <- ctx$flat()
    w <- params$weights
    if (!is.na(ctx$average[["A"]])) {
      t[] <- if (!is.null(params$limits)) params$limits$risk$max else
        if (is.list(w)) 2 else if (w[[1]] == 0) {
          if (1 / w[[1]] < 0) 5 else 1
        } else w[[1]]
    }
    t
  }, features = ledgr_feature_map(average = ledgr_ind_sma(ledgr_param("n"))),
  opening = ledgr_opening(1000), cost_model = ledgr_cost_zero())
}
gather <- function(ex) {
  inputs <- cases()
  spec <- lapply(inputs, function(v) list(strategy = v, feature = list(n = 2L)))
  # Exercise equivalent configurations in separate sweeps.
  collect <- function(group) {
    grid <- do.call(ledgr_grid_named, group)
    sw <- ledgr_sweep(ex, grid, seed = 12L, stop_on_error = TRUE)
    lapply(names(group), function(k) {
      pick <- ledgr_candidate(sw, which = k)
      raw <- list(strategy = pick$params, feature = pick$feature_params)
      stopifnot(same(raw, group[[k]]))
      list(id = k, raw = raw, x = normalize(raw), seed = pick$execution_seed, pick = pick)
    })
  }
  out <- c(collect(spec[setdiff(names(spec), c("alternate", "missing"))]), collect(spec["alternate"]))
  x <- normalize(spec$missing)
  refusal <- tryCatch({execute(ex, x, "missing", 12L); "ran"}, error = function(e) class(e)[1])
  stopifnot(refusal == "ledgr_invalid_strategy_params")
  c(out, list(list(id = "missing", raw = spec$missing, x = x, seed = NA_integer_, refusal = refusal)))
}
study <- function() {
  s <- snapshot()
  on.exit(ledgr_snapshot_close(s))
  ex <- make_ex(s)
  picks <- gather(ex)
  ver <- as.character(getRversion())
  dest <- args[3]
  if (args[1] == "send") {
    rows <- lapply(picks, function(p) {
      if (!is.null(p$pick)) {
        ref <- promoted(ex, p$pick, paste0("live-", p$id))
        direct <- execute(ex, p$x, paste0("normalized-", p$id), p$seed)
        if (!same(ref, direct)) stop("changed economics after normalization: ", p$id)
      }
      flatten(p$id, p$x, p$seed)
    })
    write_rows(args[2], do.call(rbind, rows))
    return(invisible(NULL))
  }
  hashes <- vapply(picks, function(p) fingerprint(p$x), "")
  pairs <- combn(seq_along(picks), 2)
  comparison <- lapply(seq_len(ncol(pairs)), function(k) {
    ij <- pairs[, k]
    a <- picks[[ij[1]]]
    b <- picks[[ij[2]]]
    data.frame(receiver = ver, a = a$id, b = b$id, equal = same(a$x, b$x),
               hash_equal = same(hashes[ij[1]], hashes[ij[2]]))
  })
  write.csv(do.call(rbind, comparison), paste0(dest, "-pairs.csv"), row.names = FALSE)
  env <- data.frame(R = ver, platform = R.version$platform, locale = Sys.getlocale("LC_CTYPE"),
                    debug = Sys.getenv("LEDGR_INTERNAL_DEBUG"))
  for (pkg in c("ledgr", "duckdb", "DBI", "digest")) env[[pkg]] <- as.character(packageVersion(pkg))
  write.csv(env, paste0(dest, "-environment.csv"), row.names = FALSE)
  result <- list()
  for (p in picks) {
    ref <- if (!is.null(p$pick)) execute(ex, p$x, paste0("reference-", p$id), p$seed)
    for (from in args[4:5]) {
      rows <- read_rows(file.path(args[2], paste0(from, ".copy")), p$id)
      y <- inflate(rows, gut = "gut" %in% args)
      hash <- rows$hash[1]
      z <- if (!is.null(ref)) execute(ex, y, paste0("read-", p$id, "-", from), rows$seed[1])
      result[[length(result) + 1L]] <- data.frame(
        sender = from, receiver = ver, candidate = p$id, nodes = nrow(rows),
        admission = if (is.null(ref)) p$refusal else "live", execution_seed = rows$seed[1],
        seed_equal = same(p$seed, rows$seed[1]), fingerprint = hash,
        rebuild_hash = same(fingerprint(p$x), hash), restored_hash = same(fingerprint(y), hash),
        value = same(p$x, y), fills = if (is.null(ref)) NA else same(ref$fills, z$fills),
        equity = if (is.null(ref)) NA else same(ref$equity, z$equity),
        original_final = if (is.null(ref)) NA else tail(ref$equity$equity, 1),
        recovered_final = if (is.null(ref)) NA else tail(z$equity$equity, 1))
    }
  }
  write.csv(do.call(rbind, result), paste0(dest, "-exchange.csv"), row.names = FALSE)
}
study()
