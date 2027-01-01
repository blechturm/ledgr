# Common-content rules are specified in protocol.md. Never called inside a slot clock.
verified_open_content <- function(path, id, root = NULL, fixture = NULL) {
  con <- DBI::dbConnect(duckdb::duckdb(shared_home = FALSE), path, read_only = TRUE)
  on.exit(DBI::dbDisconnect(con, shutdown = TRUE))
  header <- DBI::dbGetQuery(con, "SELECT status, snapshot_hash FROM snapshots WHERE snapshot_id = ?", params = list(id))
  stopifnot(nrow(header) == 1L, header$status == "SEALED")
  if (!is.null(root)) stopifnot(identical(header$snapshot_hash, root))
  fields <- c(
    bars = "instrument_id,ts_utc,open,high,low,close,volume",
    instruments = "instrument_id,symbol,currency,asset_class,multiplier,tick_size",
    fact_families = "family,scope_id",
    lifetime = "fact_id,instrument_id,effective_from,effective_to,knowledge_time,assertion,terminal_event",
    membership = "fact_id,instrument_id,universe_id,set_id,effective_from,effective_to,knowledge_time,member",
    membership_sets = "universe_id,set_id,effective_from,knowledge_time,complete",
    trading_status = "fact_id,instrument_id,effective_from,effective_to,knowledge_time,status,source,precedence,revision_id,supersedes_fact_id",
    sessions = "venue_id,session_date,effective_from,effective_to,knowledge_time,status,session_open,session_close",
    observation_quarantine = "quarantine_id,supplied_instrument_id,supplied_ts_utc,reason",
    equity_corporate_actions = paste0("fact_id,subtype,parent_instrument_id,entitlement_time,effective_time,knowledge_time,payment_time,complete,refusal_reason,provenance_tier,upstream_build_id,bar_vintage_id,",
      "gross_cash_per_parent_unit,gross_cash_validated,recipient_instrument_id,recipient_identity_validated,recipient_quantity_per_parent_unit,recipient_quantity_validated"))
  v2 <- identical(fixture, "sharadar")
  membership_source <- "snapshot_membership"
  if (v2) {
    set_fields <- c("universe_id", "effective_from", "knowledge_time", "complete")
    invalid <- DBI::dbGetQuery(con, paste0(
      "WITH sets AS (SELECT * FROM snapshot_membership_sets WHERE snapshot_id = ?), ",
      "members AS (SELECT set_id FROM snapshot_membership WHERE snapshot_id = ?), ",
      "set_ids AS (SELECT set_id, count(*) n FROM sets GROUP BY set_id) ",
      "SELECT CASE ",
      "WHEN EXISTS (SELECT 1 FROM members WHERE set_id IS NULL) THEN 'NULL membership set_id' ",
      "WHEN EXISTS (SELECT 1 FROM members m LEFT JOIN set_ids s USING (set_id) WHERE s.n IS NULL) ",
      "THEN 'missing membership set_id' ",
      "WHEN EXISTS (SELECT 1 FROM members m JOIN set_ids s USING (set_id) WHERE s.n > 1) ",
      "THEN 'ambiguous membership set_id' ",
      "WHEN EXISTS (SELECT 1 FROM sets GROUP BY ", paste(set_fields, collapse = ", "),
      " HAVING count(*) > 1) THEN 'duplicate membership set content' END AS reason"),
      params = list(id, id))$reason[[1L]]
    if (!is.na(invalid)) stop("Verified-open common content v2: ", invalid)

    omit_fact_id <- c("lifetime", "membership", "equity_corporate_actions")
    fields[omit_fact_id] <- sub("^fact_id,", "", fields[omit_fact_id])
    fields[["membership_sets"]] <- paste(set_fields, collapse = ",")
    member_fields <- strsplit(sub(",set_id,", ",", fields[["membership"]]), ",", fixed = TRUE)[[1L]]
    set_columns <- paste0("set_", set_fields)
    fields[["membership"]] <- paste(c(member_fields, set_columns), collapse = ",")
    membership_source <- paste0("(SELECT m.snapshot_id, ", paste0("m.", member_fields, collapse = ", "),
      ", ", paste0("s.", set_fields, " AS ", set_columns, collapse = ", "),
      " FROM snapshot_membership m JOIN snapshot_membership_sets s",
      " ON m.snapshot_id = s.snapshot_id AND m.set_id = s.set_id) AS membership")
  }
  sections <- vapply(sort(names(fields), method = "radix"), function(name) {
    table <- paste0("snapshot_", name)
    if (name == "membership") table <- membership_source
    columns <- sort(strsplit(fields[[name]], ",", fixed = TRUE)[[1L]], method = "radix")
    info <- DBI::dbGetQuery(con, paste("DESCRIBE SELECT * FROM", table))
    types <- info$column_type[match(columns, info$column_name)]
    stopifnot(!anyNA(types))
    encoded <- vapply(seq_along(columns), function(i) {
      q <- as.character(DBI::dbQuoteIdentifier(con, columns[i]))
      value <- if (types[i] == "TIMESTAMP") paste0("CAST(epoch_us(", q, ") AS VARCHAR)") else
        if (types[i] == "DOUBLE") paste0("printf('%.17g', CASE WHEN ", q, " = 0 THEN 0 ELSE ", q, " END)") else paste0("CAST(", q, " AS VARCHAR)")
      h <- paste0("hex(encode(", value, "))")
      paste0("CASE WHEN ", q, " IS NULL THEN 'N;' ELSE concat('V', length(", h, "), ':', ", h, ", ';') END")
    }, "")
    sql <- paste0("SELECT count(*) n, sha256(coalesce(string_agg(h, '' ORDER BY h), '')) h FROM (SELECT sha256(concat(",
      paste(encoded, collapse = ","), ")) h FROM ", table, " WHERE snapshot_id = ?) t")
    row <- DBI::dbGetQuery(con, sql, params = list(id))
    paste(name, paste(paste(columns, types, sep = ":"), collapse = ","), sprintf("%.0f", row$n), row$h, sep = "|")
  }, "")
  prefix <- if (v2) "ledgr-common-content-v2" else "ledgr-common-content-v1"
  digest::digest(paste0(prefix, "\n", paste(sections, collapse = "\n"), "\n"), algo = "sha256", serialize = FALSE)
}

verified_open_check_inputs <- function(inputs, recompute = FALSE) {
  stopifnot(all(c("schema", "fixture", "path", "id", "root", "content_digest") %in% names(inputs)),
    nrow(inputs) > 0L, !anyDuplicated(inputs[c("schema", "fixture")]),
    all(inputs$schema %in% c(134L, 137L)),
    all(grepl("^[0-9a-f]{64}$", inputs$content_digest)))
  for (fixture in unique(inputs$fixture)) {
    rows <- inputs[inputs$fixture == fixture, ]
    if (!setequal(rows$schema, c(134L, 137L)) || length(unique(rows$content_digest)) != 1L)
      stop("Verified-open common content differs across arms: ", fixture)
  }
  if (recompute) for (i in seq_len(nrow(inputs))) {
    actual <- verified_open_content(inputs$path[i], inputs$id[i], inputs$root[i], fixture = inputs$fixture[i])
    if (!identical(actual, inputs$content_digest[i])) stop("Verified-open content digest is stale: ", inputs$fixture[i])
  }
  invisible(TRUE)
}

verified_open_protocol_digests <- function(protocol) {
  files <- c("matrix.csv", "thresholds.csv", "protocol.md", "workloads.R")
  stats::setNames(vapply(file.path(protocol, files), function(p) digest::digest(file = p, algo = "sha256"), ""), files)
}

verified_open_is_absolute <- function(path) {
  is.character(path) && length(path) == 1L && !is.na(path) &&
    grepl("^(?:[A-Za-z]:[/\\\\]|/|\\\\\\\\)", path, perl = TRUE)
}

verified_open_absolute <- function(path) {
  stopifnot(verified_open_is_absolute(path))
  normalizePath(path, winslash = "/", mustWork = TRUE)
}

verified_open_store_files <- function(inputs) {
  paths <- vapply(inputs$path, verified_open_absolute, "", USE.NAMES = FALSE)
  info <- file.info(paths)
  stopifnot(all(!is.na(info$isdir) & !info$isdir), all(is.finite(info$size)),
    all(is.finite(as.numeric(info$mtime))))
  data.frame(path = paths, size = info$size, mtime = as.numeric(info$mtime))
}

verified_open_registry <- function(path) {
  size <- file.size(path)
  bytes <- readBin(path, "raw", n = size)
  stopifnot(length(bytes) == size)
  list(inputs = read.csv(text = rawToChar(bytes), colClasses = c(universe = "character")),
    hash = digest::digest(bytes, algo = "sha256", serialize = FALSE))
}

verified_open_issue_receipt <- function(registry, protocol, label, out, repo) {
  registry <- verified_open_absolute(registry)
  protocol <- verified_open_absolute(protocol)
  repo <- verified_open_absolute(repo)
  stopifnot(label %in% c("calibration", "comparison"))
  stopifnot(verified_open_is_absolute(out))
  dir.create(out, recursive = TRUE, showWarnings = FALSE)
  out <- verified_open_absolute(out)
  stopifnot(identical(basename(out), label))
  read <- verified_open_registry(registry)
  files <- verified_open_store_files(read$inputs)
  verified_open_check_inputs(read$inputs, recompute = TRUE)
  stopifnot(identical(files, verified_open_store_files(read$inputs)),
    identical(read$hash, digest::digest(file = registry, algo = "sha256")))
  receipt <- list(version = 4L, out = out, label = label, repo = repo, registry = registry,
    registry_digest = read$hash, protocol = protocol,
    protocol_digests = verified_open_protocol_digests(protocol),
    stores = cbind(files, content_digest = read$inputs$content_digest))
  # Publish a complete receipt at a fresh absolute path selected by the operator.
  path <- tempfile("verified-open-", tmpdir = out, fileext = ".rds")
  tmp <- paste0(path, ".tmp")
  on.exit(unlink(tmp))
  saveRDS(receipt, tmp, version = 3L)
  stopifnot(file.rename(tmp, path))
  path
}

verified_open_require_receipt <- function(registry, protocol, receipt_path) {
  refuse <- function(reason) stop(structure(list(message = paste0(reason, ": check verified-open preflight and launch arguments"),
    call = NULL), class = c(reason, "error", "condition")))
  if (!verified_open_is_absolute(receipt_path) || !file.exists(receipt_path)) refuse("verified_open_preflight_missing")
  receipt <- tryCatch(readRDS(verified_open_absolute(receipt_path)), error = function(e) NULL)
  if (!is.list(receipt) || !identical(receipt$version, 4L)) refuse("verified_open_preflight_invalid")
  protocol <- tryCatch(verified_open_absolute(protocol), error = function(e) NULL)
  if (is.null(protocol) || basename(protocol) != "protocol") refuse("verified_open_preflight_attempt_mismatch")
  attempt <- dirname(protocol)
  session <- read.csv(file.path(attempt, "session.csv"), colClasses = "character")
  get <- function(key) session$value[session$key == key]
  label <- get("label")
  if (!identical(dirname(attempt), receipt$out) || !identical(label, receipt$label) ||
      !identical(label, basename(dirname(attempt))) || !identical(get("status"), "running"))
    refuse("verified_open_preflight_attempt_mismatch")
  source <- get("protocol_source")
  # The runner records a repository-relative source, even with absolute CLI arguments.
  source <- tryCatch(verified_open_absolute(file.path(receipt$repo, source)), error = function(e) NULL)
  hashes <- tryCatch(verified_open_protocol_digests(protocol), error = function(e) NULL)
  if (!identical(source, receipt$protocol) || !identical(hashes, receipt$protocol_digests))
    refuse("verified_open_preflight_protocol_mismatch")
  registry <- tryCatch(verified_open_absolute(registry), error = function(e) NULL)
  if (!identical(receipt$registry, registry)) refuse("verified_open_preflight_registry_mismatch")
  read <- tryCatch(verified_open_registry(registry), error = function(e) NULL)
  if (is.null(read) || !identical(read$hash, receipt$registry_digest))
    refuse("verified_open_preflight_registry_mismatch")
  stores <- tryCatch(cbind(verified_open_store_files(read$inputs), content_digest = read$inputs$content_digest),
    error = function(e) NULL)
  if (!identical(stores, receipt$stores)) refuse("verified_open_preflight_store_mismatch")
  list(path = attempt, label = label, ordinal = get("attempt"), inputs = read$inputs)
}

cut33_momentum <- function(ctx, params) {
  score <- ledgr::ledgr_signal_return(ctx, 252L)
  selected <- ledgr::ledgr_select_top(score, n = params$n, within = ctx$buyable)
  weights <- ledgr::ledgr_weight_equal(selected)
  target <- ledgr::ledgr_target_rebalance(ctx, weights = weights, invest_fraction = 0.95,
    index_leavers = "keep", capital_base = "remaining_equity")
  list(targets = target)
}

cut33_snapshot <- function(args, work_dir) {
  if (!requireNamespace("ps", quietly = TRUE)) stop("Cut 33 requires the declared peak sampler")
  ns <- asNamespace("ledgr")
  schema <- get("ledgr_experiment_store_schema_version", envir = ns)
  protocol <- sub("^--protocol=", "", grep("^--protocol=", commandArgs(TRUE), value = TRUE))
  attempt <- verified_open_require_receipt(Sys.getenv("CUT33_INPUTS"), protocol, Sys.getenv("CUT33_RECEIPT"))
  inputs <- attempt$inputs
  dir.create(file.path(attempt$path, "observations"), showWarnings = FALSE)
  verified_open_check_inputs(inputs)
  input <- inputs[inputs$schema == schema & inputs$fixture == args$fixture, , drop = FALSE]
  if (nrow(input) != 1L || !file.exists(input$path) ||
      !grepl("^[a-zA-Z0-9_-]+$", input$source)) stop("Cut 33 input not registered")
  path <- input$path
  if (identical(args$cycle, "run")) {
    path <- file.path(work_dir, "working.duckdb")
    if (!file.copy(input$path, path)) stop("Cut 33 working store not copied")
  }
  options(ledgr.debug = FALSE)
  clock <- function() as.numeric(Sys.time())
  obs <- new.env(parent = emptyenv())
  obs$requested <- args$threads
  obs$threads <- obs$peak <- NULL
  obs$planner <- if (isTRUE(args$growth) && exists("ledgr_r5_batch_ranges", envir = ns)) 0 else NA_real_
  obs$spill <- NA_real_
  obs$growth <- isTRUE(args$growth)
  assign(".cut33_observation", obs, envir = .GlobalEnv)
  on.exit(rm(".cut33_observation", envir = .GlobalEnv), add = TRUE)
  suppressMessages(trace("ledgr_open_duckdb_with_retry", where = ns, print = FALSE,
    exit = quote({
      obs <- get(".cut33_observation", envir = .GlobalEnv)
      conn <- returnValue()$con
      if (!identical(obs$requested, "default")) {
        stopifnot(obs$requested %in% c("1", "4"))
        DBI::dbExecute(conn, paste0("SET threads = ", obs$requested))
      }
      obs$threads <- DBI::dbGetQuery(conn, "SELECT current_setting('threads') n")$n[[1L]]
    })))
  suppressMessages(trace("ledgr_run_store_close", where = ns, print = FALSE,
    tracer = quote({
      obs <- get(".cut33_observation", envir = .GlobalEnv)
      obs$peak <- unname(ps::ps_memory_info()[["peak_wset"]])
      if (obs$growth) obs$spill <- as.numeric(DBI::dbGetQuery(opened$con,
        "SELECT COALESCE(sum(size), 0) n FROM duckdb_temporary_files()")$n[[1L]])
    })))
  observe_plan <- !is.na(obs$planner)
  if (observe_plan) suppressMessages(trace("ledgr_r5_batch_ranges", where = ns, print = FALSE,
    tracer = quote(.r5_plan_start <- as.numeric(Sys.time())), exit = quote({
      obs <- get(".cut33_observation", envir = .GlobalEnv)
      obs$planner <- obs$planner + as.numeric(Sys.time()) - .r5_plan_start
    })))
  clear_traces <- function() {
    suppressMessages(untrace("ledgr_open_duckdb_with_retry", where = ns))
    suppressMessages(untrace("ledgr_run_store_close", where = ns))
    if (observe_plan) suppressMessages(untrace("ledgr_r5_batch_ranges", where = ns))
  }
  snapshot <- NULL
  tryCatch({
    t0 <- clock()
    snapshot <- ledgr::ledgr_snapshot_open(path, input$id, verify = TRUE)
    cold <- clock() - t0
  }, error = function(e) stop("Cut 33 forced-open slot failed"), finally = clear_traces())
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  if (length(obs$peak) != 1L || !is.finite(obs$peak) || obs$peak <= 0 ||
      length(obs$threads) != 1L ||
      (!identical(args$threads, "default") && obs$threads != as.integer(args$threads))) {
    stop("Cut 33 did not observe the selected connection and peak")
  }
  if (!identical(get("ledgr_snapshot_stored_hash", envir = ns)(snapshot), input$root)) {
    stop("Cut 33 snapshot identity does not match the declared input")
  }
  seconds <- c(cold = cold)
  if (!is.null(args$cycle)) {
    real <- identical(args$fixture, "sharadar")
    exp <- ledgr::ledgr_experiment(
      snapshot, cut33_momentum, features = list(ledgr::ledgr_ind_returns(252L)),
      opening = ledgr::ledgr_opening(1e6, date = if (real) as.Date("2024-01-02") else NULL),
      schedule = if (real) ledgr::ledgr_schedule_month_start() else NULL,
      universe = if (real) ledgr::ledgr_universe_members(input$universe) else NULL,
      valuation_policy = if (real) ledgr::ledgr_valuation_stale(5L) else NULL,
      cost_model = ledgr::ledgr_cost_zero()
    )
    t0 <- clock()
    if (identical(args$cycle, "run")) {
      invisible(ledgr::ledgr_run(exp, params = list(n = 10L), seed = 420L))
    } else {
      invisible(ledgr::ledgr_sweep(exp, data.frame(n = c(8L, 10L, 12L)),
                                   workers = 1L, stop_on_error = TRUE, seed = 420L))
    }
    seconds[[args$cycle]] <- clock() - t0
    obs$peak <- unname(ps::ps_memory_info()[["peak_wset"]])
  }
  opt <- function(name) sub(paste0("^--", name, "="), "",
    grep(paste0("^--", name, "="), commandArgs(TRUE), value = TRUE))
  dir <- file.path(attempt$path, "observations")
  if (!dir.exists(dir)) stop("Cut 33 sidecar folder not set")
  slot <- opt("slot")
  out <- file.path(dir, paste0(slot, ".csv"))
  if (file.exists(out)) stop("Cut 33 sidecar already exists")
  utils::write.csv(data.frame(slot = slot, cell = opt("cell"), arm = opt("arm"),
                              attempt = attempt$path, label = attempt$label, attempt_ordinal = attempt$ordinal,
                              threads = obs$threads, peak_bytes = obs$peak,
                              planner_s = obs$planner, end_spill_bytes = obs$spill),
                   out, row.names = FALSE)
  list(seconds = seconds, work = paste(args$fixture, input$source, input$content_digest, sep = ":"))
}
