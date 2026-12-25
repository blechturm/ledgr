# Current product only. Observe the input to the existing config encoder.
here <- dirname(normalizePath(sub("^--file=", "", grep("^--file=", commandArgs(), value = TRUE))))
source(file.path(here, "../native_persistence/probe.R"))
observe <- function(s, ex, id, weights) {
  bt <- ledgr_run(ex, params = list(weights = weights), feature_params = list(n = 2L),
                  seed = 12L, run_id = id)
  on.exit(close(bt))
  info <- ledgr_run_info(s, id)
  p <- ledgr:::config_hash_payload(bt$config)
  json <- ledgr:::canonical_json(p)
  raw <- charToRaw(enc2utf8(json))
  cat(id, "keeps strategy input", identical(p$strategy_params$weights, weights, num.eq = FALSE),
      "keeps feature input", identical(p$feature_params, list(n = 2L)),
      "same hash as run", identical(ledgr:::config_hash(bt$config), info$config_hash),
      "digest default", identical(digest::digest(json, algo = "sha256"), info$config_hash),
      "direct bytes", identical(digest::digest(raw, algo = "sha256", serialize = FALSE), info$config_hash),
      "same as stored JSON", identical(charToRaw(info$config_json), raw),
      "quantity", ledgr_results(bt, "fills")$qty,
      "final", tail(ledgr_results(bt, "equity")$equity, 1L), "\n")
  list(payload = p, raw = raw, hash = info$config_hash)
}
probe_config <- function() {
  s <- make_book(tempfile(fileext = ".duckdb"))
  on.exit(ledgr_snapshot_close(s))
  ex <- ledgr_experiment(s, function(ctx, params) {
    target <- ctx$flat()
    if (!is.na(ctx$average[["A"]])) target[] <- params$weights[[1L]]
    target
  }, features = ledgr_feature_map(average = ledgr_ind_sma(ledgr_param("n"))),
  opening = ledgr_opening(1000), cost_model = ledgr_cost_zero())
  a <- observe(s, ex, "front", list(front = 1, back = 2))
  b <- observe(s, ex, "back", list(back = 2, front = 1))
  cat("different top-level fields", names(a$payload)[!vapply(names(a$payload),
    function(k) identical(a$payload[[k]], b$payload[[k]]), logical(1))],
    "same encoded bytes", identical(a$raw, b$raw), "same config hash", identical(a$hash, b$hash), "\n")
  fields <- function(x, path = "") {
    if (!is.list(x) || !length(x)) return(NULL)
    unlist(lapply(seq_along(x), function(i) {
      key <- if (is.null(names(x))) as.character(i) else names(x)[i]
      label <- paste0(path, key)
      c(if (grepl("_json$", key)) label, fields(x[[i]], paste0(label, ".")))
    }), use.names = FALSE)
  }
  cat("JSON-labelled fields in projection", fields(a$payload), "\n")
}
probe_config()
