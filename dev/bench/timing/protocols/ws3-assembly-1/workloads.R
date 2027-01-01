# Frozen reference travels in protocol.md, one of the harness's four files.
assembly_source <- tail(Filter(function(e) exists("file", e, inherits = FALSE) &&
  exists("envir", e, inherits = FALSE), sys.frames()), 1L)[[1L]]$file
assembly_reference <- local({
  lines <- readLines(file.path(dirname(assembly_source), "protocol.md"), warn = FALSE)
  text <- paste(lines[seq.int(match("<!-- base-sweep.csv -->", lines) + 1L,
    match("<!-- /base-sweep.csv -->", lines) - 1L)], collapse = "\n")
  stopifnot(identical(digest::digest(text, algo = "sha256", serialize = FALSE),
    "da03bf6cb3b86a9de1171ccc731859c0651178b1df63298160f7e6ecf4a91b80"))
  ref <- utils::read.csv(text = text, stringsAsFactors = FALSE)
  ref$final_equity <- as.numeric(ref$final_equity)
  ref
})
assembly_build <- function() {
  lib <- dirname(getNamespaceInfo(asNamespace("ledgr"), "path"))
  paths <- file.path(lib, c("timing_arm.txt", "SOURCE_COMMIT.txt"))
  stamps <- unique(vapply(paths[file.exists(paths)], function(p) trimws(readLines(p, warn = FALSE)[[1L]]), ""))
  stopifnot(length(stamps) == 1L)
  stamps[[1L]]
}
assembly_expectation <- function(build) {
  map <- c(ed259ed09d3a11afc1d09ec6399ad7e741a5df32 = "historical",
    "ebc9cb24af6697e3e1bf00c7e744aa56fefc07c6" = "replacement")
  if (!build %in% names(map)) stop("no expectation for build")
  unname(map[[build]])
}

assembly_hash <- function(x) digest::digest(x, algo = "sha256", serializeVersion = 2L)
assembly_block <- function(name) {
  lines <- readLines(file.path(dirname(assembly_source), "protocol.md"))
  paste(lines[seq.int(match(paste0("<!-- ", name, " -->"), lines) + 1L,
    match(paste0("<!-- /", name, " -->"), lines) - 1L)], collapse = "\n")
}
assembly_manifest <- function(lib) {
  package <- file.path(lib, "ledgr")
  files <- sort(list.files(package, recursive = TRUE, all.files = TRUE), method = "radix")
  files <- files[!dir.exists(file.path(package, files))]
  files <- setdiff(files, c("help/ledgr.rdb", "help/ledgr.rdx", "help/paths.rds",
    "libs/x64/ledgr.dll", "Meta/package.rds", "R/ledgr.rdb", "R/ledgr.rdx"))
  hashes <- vapply(files, function(f) {
    path <- file.path(package, f)
    if (f == "DESCRIPTION") {
      text <- readLines(path)
      stopifnot(sum(grepl("^Built: ", text)) == 1L)
      text <- sub("^(Built: [^;]+;[^;]+;)[^;]+(;.*)$", "\\1 <build-time>\\2", text)
      digest::digest(paste(text, collapse = "\n"), algo = "sha256", serialize = FALSE)
    } else digest::digest(path, algo = "sha256", file = TRUE)
  }, "")
  data.frame(file = files, sha256 = unname(hashes))
}
assembly_proof <- function(build) {
  pins <- list(
    "ed259ed09d3a11afc1d09ec6399ad7e741a5df32" = c(R = "4ab644da1e0b5939006b7d677095693a50b70ad1", src = "b8e90af3c4a5592f4e411e01c2cc7ccfc0699a1a", DESCRIPTION = "db7a7f894f15ce83835f670e936bd209159e77c9", NAMESPACE = "0c8515ba3fb88f2c4871244178546f0c39910e95"),
    "ebc9cb24af6697e3e1bf00c7e744aa56fefc07c6" = c(R = "28d82df93b5a7b1f2fc76834abf0e473b807ed1f", src = "b8e90af3c4a5592f4e411e01c2cc7ccfc0699a1a", DESCRIPTION = "371dbe2c426e4a798392a2f671c109978dac2d89", NAMESPACE = "479086294008efabc2214420bfc2889c7eef940a")
  )
  pins[[build]]
}
assembly_preflight <- function(build) {
  lib <- dirname(getNamespaceInfo(asNamespace("ledgr"), "path"))
  refs <- utils::read.csv(text = assembly_block("install-roots"), stringsAsFactors = FALSE)
  stopifnot(all(c("format", "R", "src", "DESCRIPTION", "NAMESPACE") %in% names(refs)))
  proof <- refs[refs$build == build, , drop = FALSE]
  stopifnot(nrow(proof) == 1L, proof$format == "cut56-provision-v1",
    all(grepl("^[0-9a-f]{40}$", unlist(proof[c("R", "src", "DESCRIPTION", "NAMESPACE")]))))
  stopifnot(identical(unname(unlist(proof[c("R", "src", "DESCRIPTION", "NAMESPACE")])),
    unname(assembly_proof(build))))
  root <- assembly_hash(unname(as.list(assembly_manifest(lib))))
  stopifnot(identical(root, refs$root[refs$build == build]))
  assembly_labels(build)
  root
}
assembly_labels <- function(build) {
  grid <- ledgr_strategy_grid(n = 1:3)
  labels <- grid$labels
  pattern <- if (assembly_expectation(build) == "historical") "^strategy_[0-9a-f]{12}$" else "^c[0-9a-f]{7}$"
  stopifnot(length(labels) == 3L, all(grepl(pattern, labels)))
  invisible(labels)
}
assembly_inputs <- function(kind) {
  list(kind = kind, seed = if (kind == "sweep") 12L else 42L,
    strategy = if (kind == "sweep") data.frame(n = 1:1000) else data.frame(k = 1:500),
    features = if (kind == "walk") data.frame(n = 3:2) else NULL,
    windows = if (kind == "walk") c("2020-01-01", "2020-01-12T23:59:59Z", "4 days", "4 days") else NULL,
    opening = 1000, costs = "zero", quantity = if (kind == "sweep") "n modulo 3" else "one above SMA")
}
assembly_fingerprint <- function(s, inputs) {
  con <- DBI::dbConnect(duckdb::duckdb(), dbdir = s$db_path)
  on.exit(DBI::dbDisconnect(con, shutdown = TRUE))
  instruments <- DBI::dbGetQuery(con, "SELECT * FROM snapshot_instruments ORDER BY instrument_id")
  old <- c("snapshot_id", "instrument_id", "symbol", "currency", "asset_class", "multiplier", "tick_size", "meta_json")
  added <- c("provider", "exchange_short_name", "instrument_id_policy", "source_priority", "source_text")
  expected <- if (assembly_expectation(assembly_build()) == "historical") old else c(old[old != "meta_json"], added)
  stopifnot(identical(names(instruments), expected))
  for (field in setdiff(c(old, added), names(instruments))) instruments[[field]] <- NA_character_
  instruments <- instruments[c(old, added)]
  assembly_hash(list(inputs, attr(s, "assembly_bars"), instruments))
}
assembly_normal <- function(v, build) {
  historical <- assembly_expectation(build) == "historical"
  root <- if (historical) "0aa84b16e92067f423ab72243da59d5b97eb7d04006eae1ec381a70a8689a5bc" else
    "a3b0345713cb0730cb3850bd3dc31b31ee2d7dbdd3f8ebce0f9c292496b631c4"
  engine <- if (historical) "b0d3b4d750cb9df76a6000770d101638973ac49edce7438bfdc005de02c4b122" else
    "26290fb945f8b745d297d6751c660a6fd8cd13d97c52c0020bbfeb406a3c23b2"
  stopifnot(identical(attr(v, "snapshot_hash"), root), identical(attr(v, "feature_engine_version"), engine),
    all(vapply(v$provenance, function(p) identical(p$snapshot_hash, root) &&
      identical(p$provenance_version, "ledgr_provenance_v5"), logical(1))))
  attrs <- attributes(v)
  stopifnot(is.character(attrs$sweep_id), length(attrs$sweep_id) == 1L,
    !is.na(attrs$sweep_id), grepl("^sweep_[0-9a-f]{16}$", attrs$sweep_id))
  stopifnot(identical(attrs$candidate_features$candidate_label, v$candidate_id))
  attrs$candidate_features$candidate_label <- assembly_reference$candidate_id
  attrs$snapshot_hash <- "snapshot-rule-5-or-6"; attrs$feature_engine_version <- "bound-feature-code"
  attrs$sweep_id <- NULL # Generated from PID, counter and wall time; not deterministic.
  cols <- as.list(v)
  schema <- lapply(cols, function(x) list(typeof(x), class(x), attributes(x)))
  cols$candidate_id <- assembly_reference$candidate_id
  cols$provenance <- lapply(cols$provenance, function(p) { p$snapshot_hash <- "snapshot-rule-5-or-6"; p })
  cols[c("t_engine", "t_results", "t_fills_extract")] <- NULL
  c(lapply(cols, assembly_hash), list(schema = assembly_hash(schema), attributes = assembly_hash(attrs)))
}
assembly_whole <- function(v, build) {
  expected <- utils::read.csv(text = assembly_block("whole-sweep"), stringsAsFactors = FALSE)
  actual <- unlist(assembly_normal(v, build))
  stopifnot(identical(names(actual), expected$field), identical(unname(actual), expected$sha256))
}

# Same two public workflows for timing and the separate installed checks.
assembly_snapshot <- function(kind, path) {
  walk <- kind == "walk"
  id <- if (walk) "A001" else "A"
  x <- if (walk) c(10:13, rep(14, 4), 15, 14.75, 16, 17) else c(10,11,12,13,14)
  day <- if (walk) "2020-01-01" else "2025-01-01"
  bars <- data.frame(instrument_id = id, ts_utc = as.POSIXct(day, tz = "UTC") +
    16 * 3600 + 86400 * (seq_along(x) - 1L), open = x, high = x, low = x, close = x, volume = 100)
  s <- ledgr_snapshot_from_df(bars, data.frame(instrument_id = id),
    snapshot_id = if (walk) "case" else "shape", db_path = path, price_basis = "split_adjusted")
  ledgr_snapshot_close(s)
  s <- ledgr_snapshot_open(path, verify = TRUE)
  attr(s, "assembly_bars") <- bars
  s
}

assembly_run <- function(s, kind) {
  inputs <- assembly_inputs(kind)
  if (kind == "sweep") {
    ex <- ledgr_experiment(s, function(ctx, params) {
      t <- ctx$flat()
      t[] <- params$n %% 3
      t
    }, opening = ledgr_opening(1000), cost_model = ledgr_cost_zero())
    return(ledgr_sweep(ex, ledgr_strategy_grid(n = inputs$strategy$n), seed = inputs$seed))
  }
  ex <- ledgr_experiment(s, function(ctx, params) {
    t <- ctx$flat()
    if (isTRUE(ctx$close[["A001"]] > ctx$average[["A001"]])) t[] <- 1
    t
  }, features = ledgr_feature_map(average = ledgr_ind_sma(ledgr_param("n"))),
  opening = ledgr_opening(1000), cost_model = ledgr_cost_zero())
  g <- ledgr_grid_cross(strategy = inputs$strategy, features = ledgr_feature_grid(n = inputs$features$n))
  f <- ledgr_folds_rolling(inputs$windows[1], inputs$windows[2],
    train_window = inputs$windows[3], test_window = inputs$windows[4])
  wf <- ledgr_walk_forward(ex, g, f, ledgr_rule_argmax("sharpe_ratio"), seed = inputs$seed)
  invisible(lapply(Filter(function(x) inherits(x, "ledgr_backtest"), wf$test_runs), close))
  wf
}

assembly_check <- function(v, kind, build) {
  expectation <- assembly_expectation(build)
  if (kind == "sweep") {
    stopifnot(nrow(v) == 1000L, ncol(v) == 46L, all(v$status == "DONE"),
      identical(v$candidate_row, 1:1000),
      identical(v$final_equity, 1000 + (1:1000 %% 3) * 3))
    assembly_whole(v, build)
    facts <- list(v$candidate_id, v$execution_seed, v$final_equity, v$n_trades)
    observed <- data.frame(position = seq_len(nrow(v)), candidate_row = v$candidate_row,
      strategy_n = vapply(v$params, function(p) p$n, integer(1L)), candidate_id = v$candidate_id,
      execution_seed = v$execution_seed, final_equity = v$final_equity, n_trades = v$n_trades)
    fields <- setdiff(names(observed), "candidate_id")
    stopifnot(identical(observed[fields], assembly_reference[fields], num.eq = FALSE))
    if (expectation == "replacement") stopifnot(all(observed$candidate_id != assembly_reference$candidate_id))
  } else {
    z <- v$scores
    train <- z$window == "train"
    test <- z$window == "test"
    score <- z[train & z$metric_name == "sharpe_ratio", ]
    first <- score[score$fold_seq == 1L, ]
    top <- first$candidate_key[which(first$metric_value == max(first$metric_value, na.rm = TRUE))]
    keys <- v$folds$selected_candidate_key
    selected <- score[score$candidate_key == keys[score$fold_seq], ]
    stopifnot(sum(train) == 18000L, sum(test) == 18L, all(z$status == "DONE"),
      length(top) == 500L, identical(keys[1], sort(top, method = "radix")[1]),
      identical(v$folds$selection_source, c("train","previous")),
      identical(selected$fold_seq, 1:2), all(is.na(score$metric_value[score$fold_seq == 2L])),
      length(unique(selected$params_hash)) == 1L, length(unique(selected$feature_params_hash)) == 1L,
      all(z$params_hash[test] == selected$params_hash[1]),
      all(z$feature_params_hash[test] == selected$feature_params_hash[1]))
    facts <- list(keys, z$candidate_key, z$metric_name, z$metric_value, z$execution_seed)
  }
  stopifnot(!anyNA(if (kind == "sweep") v$execution_seed else v$scores$execution_seed))
  expected <- c(sweep = "af3bd24887356cae6af8c5e603588c314ab7d560af38f0b1dbce83ad93621db7",
                walk = "4d0359b96a84bce9044081a5068d05c0f31c1168bff196d6819eb1a5b319491f")
  if (expectation == "replacement") expected[["sweep"]] <-
    "89d2633de1e196487f10fc82dd6e367e58fc502a4f128307d4dd870e08048927"
  hash <- digest::digest(facts, algo = "sha256", serializeVersion = 2L)
  stopifnot(identical(hash,expected[[kind]]))
  common <- if (kind == "sweep") list(v$execution_seed, v$final_equity, v$n_trades, v$candidate_row) else facts
  work <- paste("ws3-assembly-1", kind, 1000L, digest::digest(common, algo = "sha256", serializeVersion = 2L))
  list(work = work, actual_digest = hash, expected_digest = expected[[kind]], expectation = expectation)
}

assembly <- function(args, work_dir) {
  kind <- args$kind; build <- assembly_build(); assembly_expectation(build)
  manifest <- assembly_preflight(build)
  stopifnot(kind %in% c("sweep", "walk"), Sys.getenv("LEDGR_INTERNAL_DEBUG") != "1")
  s <- assembly_snapshot(kind, file.path(work_dir, "book.duckdb"))
  on.exit(ledgr_snapshot_close(s))
  fingerprint <- assembly_fingerprint(s, assembly_inputs(kind))
  input_refs <- utils::read.csv(text = assembly_block("input-roots"), stringsAsFactors = FALSE)
  stopifnot(identical(fingerprint, input_refs$root[input_refs$kind == kind]))
  start <- as.numeric(Sys.time())
  v <- assembly_run(s, kind)
  elapsed <- as.numeric(Sys.time()) - start
  checked <- assembly_check(v, kind, build)
  checked$work <- paste(checked$work, fingerprint)
  sidecar <- Sys.getenv("WS3_SIDECAR")
  if (!nzchar(sidecar) || !dir.exists(sidecar)) stop("WS3_SIDECAR must name an existing evidence directory")
  slot <- sub("^--slot=", "", grep("^--slot=[0-9]+$", commandArgs(TRUE), value = TRUE))
  if (length(slot) != 1L) slot <- as.character(Sys.getpid())
  path <- file.path(sidecar, sprintf("slot_%s.csv", slot))
  if (file.exists(path)) stop("ws3-assembly-1: sidecar already exists: ", basename(path))
  row <- data.frame(pid = Sys.getpid(), slot = slot, kind = kind, build = build, warm = elapsed,
    actual_digest = checked$actual_digest, expected_digest = checked$expected_digest,
    expectation = checked$expectation, manifest = manifest, inputs = fingerprint, work = checked$work,
    verdict = "PASS (workload checks only)", limitation = "Record explicitly that this fixture primarily qualifies the assembly workload and provides limited independent economic assurance because none of its candidates closes a trade.")
  utils::write.csv(row, path, row.names = FALSE)
  list(seconds = c(warm = elapsed), work = checked$work)
}
