ledgr_db_path_key <- function(path) {
  if (is.null(path)) return(NULL)
  if (!is.character(path) || length(path) != 1 || is.na(path) || !nzchar(path)) {
    rlang::abort("Database paths must be non-empty character scalars.", class = "ledgr_invalid_args")
  }
  if (identical(path, ":memory:")) return(path)
  normalizePath(path, winslash = "/", mustWork = FALSE)
}

ledgr_same_db_path <- function(a, b) {
  identical(ledgr_db_path_key(a), ledgr_db_path_key(b))
}

# Find the connection's own database independently of USE, search_path and
# temporary objects. Only this fixed catalogue identity can live on an opened
# connection. Source selection belongs to a local copy for one operation.
ledgr_database <- function(con, alias = NULL) {
  db <- DBI::dbGetQuery(con, paste(
    "SELECT database_name, path FROM system.main.duckdb_databases()",
    "WHERE NOT internal"
  ))
  if (is.null(alias)) {
    path <- ledgr_store_path(con)
    own <- if (identical(path, ":memory:")) {
      is.na(db$path) | db$path == "" | db$path == ":memory:"
    } else {
      !is.na(db$path) & normalizePath(db$path, winslash = "/", mustWork = FALSE) == path
    }
  } else {
    own <- db$database_name == alias
  }
  if (sum(own) != 1L) {
    rlang::abort("Cannot identify a unique store catalogue.", class = "ledgr_invalid_store")
  }
  name <- db$database_name[own]
  list(name = name, key = ledgr_store_key(db$path[own]),
       prefix = paste0(DBI::dbQuoteIdentifier(con, name), '."main".'))
}

ledgr_run_database <- function(con) {
  attr(con, "ledgr_database", exact = TRUE) %||% ledgr_database(con)
}

ledgr_source_database <- function(con) {
  source <- attr(con, "ledgr_source_database", exact = TRUE)
  if (!is.null(source)) return(source)
  # An external record on a local reader is not authority to use local rows.
  record <- attr(con, "ledgr_source_record", exact = TRUE)
  if (identical(record$kind, "external")) ledgr_snapshot_mismatch()
  ledgr_run_database(con)
}

# Expand only package SQL literals, before binding or interpolating any value.
# A catalogue name may itself contain '%' or a token, so expand once only.
ledgr_sql <- function(con, sql, format = FALSE) {
  tokens <- gregexpr("\\{(run|source)\\}", sql, perl = TRUE)
  keys <- regmatches(sql, tokens)[[1L]]
  prefix <- ledgr_run_database(con)$prefix
  values <- rep(prefix, length(keys))
  source <- keys == "{source}"
  if (any(source)) values[source] <- ledgr_source_database(con)$prefix
  if (format) values <- gsub("%", "%%", values, fixed = TRUE)
  regmatches(sql, tokens) <- list(values)
  sql
}

ledgr_snapshot_mismatch <- function() {
  rlang::abort("The run's snapshot identity does not match its source or config.",
               class = "ledgr_run_snapshot_mismatch")
}

ledgr_binding_text <- function(x) {
  is.character(x) && length(x) == 1L && !is.na(x) && nzchar(trimws(x))
}

ledgr_external_path <- function(x) {
  ledgr_binding_text(x) && if (.Platform$OS.type == "windows") {
    grepl("^([A-Za-z]:/|//[^/]+/[^/]+)", chartr("\\", "/", x))
  } else {
    startsWith(x, "/")
  }
}

# A missing leaf can prevent Windows from expanding a short directory
# name. Resolve only the existing parent and keep the literal filename.
# Registration still compares this locator exactly before attachment.
ledgr_external_locator <- function(path) {
  key <- ledgr_db_path_key(path)
  if (.Platform$OS.type != "windows" || file.exists(path) ||
      !ledgr_external_path(key) || endsWith(key, "/")) return(key)
  parent <- dirname(key)
  if (!dir.exists(parent)) return(key)
  resolved <- tryCatch(normalizePath(parent, winslash = "/", mustWork = TRUE),
                       error = function(e) NULL)
  if (is.null(resolved) || identical(parent, resolved)) return(key)
  file.path(resolved, basename(key))
}

ledgr_declared_source <- function(cfg, external) {
  if (!ledgr_binding_text(cfg$data$snapshot_id) || !ledgr_binding_text(cfg$data$snapshot_hash)) {
    rlang::abort("Snapshot ID and root must be nonblank.", class = "ledgr_invalid_config")
  }
  path <- cfg$data$snapshot_db_path
  if (is.null(external)) {
    locator <- NA_character_
    agrees <- is.null(path) || ledgr_same_db_path(path, cfg$db_path)
  } else {
    if (!ledgr_binding_text(external) || identical(external, ":memory:") ||
        dir.exists(external) || ledgr_same_db_path(external, cfg$db_path)) {
      rlang::abort("A split run requires a distinct snapshot file.", class = "ledgr_invalid_config")
    }
    locator <- ledgr_external_locator(external)
    agrees <- ledgr_external_path(locator) &&
      (is.null(path) || identical(path, external) || identical(ledgr_external_locator(path), locator))
  }
  if (!agrees) {
    rlang::abort("Ambiguous snapshot source declaration.", class = "ledgr_invalid_config")
  }
  list(id = cfg$data$snapshot_id, root = cfg$data$snapshot_hash,
       kind = if (is.null(external)) "embedded" else "external", locator = locator)
}

ledgr_snapshot_config_agrees <- function(cfg, id, root) {
  data <- if (is.list(cfg)) cfg[["data"]]
  ledgr_binding_text(id) && ledgr_binding_text(root) && is.list(data) &&
    identical(data[["source"]], "snapshot") && identical(data[["snapshot_id"]], id) &&
    identical(data[["snapshot_hash"]], root)
}

# Metadata agreement only. A DONE handle can read durable results even
# when the content hash rule is unsupported.
ledgr_check_embedded_header <- function(con, record) {
  if (record$kind == "external") return(invisible(NULL))
  header <- DBI::dbGetQuery(con, ledgr_sql(con, paste(
    "SELECT status, snapshot_hash FROM {run}snapshots WHERE snapshot_id = ?"
  )), params = list(record$id))
  if (nrow(header) != 1L || !identical(header$status[[1L]], "SEALED") ||
      !identical(header$snapshot_hash[[1L]], record$root)) {
    ledgr_snapshot_verified_remove(ledgr_run_database(con)$key, record$id)
    ledgr_snapshot_mismatch()
  }
  invisible(NULL)
}

ledgr_recorded_source <- function(row, cfg, handle = NULL) {
  record <- list(id = row$snapshot_id[[1L]], root = row$snapshot_hash[[1L]],
                 kind = row$snapshot_source[[1L]], locator = row$snapshot_locator[[1L]])
  if (!ledgr_snapshot_config_agrees(cfg, record$id, record$root) ||
      !ledgr_snapshot_config_agrees(ledgr_run_header_source(row), record$id, record$root) ||
      (!is.null(handle) && !ledgr_snapshot_config_agrees(handle, record$id, record$root)) ||
      !(identical(record$kind, "embedded") && is.na(record$locator) ||
        identical(record$kind, "external") && ledgr_external_path(record$locator))) {
    ledgr_snapshot_mismatch()
  }
  record
}

ledgr_run_source_row <- function(con, run_id) {
  DBI::dbGetQuery(con, ledgr_sql(con, paste(
    "SELECT snapshot_id, snapshot_hash, snapshot_source, snapshot_locator,",
    "config_snapshot_id, config_snapshot_hash, config_binding, config_hash, status FROM {run}runs WHERE run_id = ?"
  )), params = list(run_id))
}

ledgr_attachment_failure <- function(e, path) {
  # DuckDB can return the same IO error for a missing file, junk and a lock.
  # A readable negative signature proves a non-store, never a valid store.
  if (identical(e$error_type, "IO") && utils::file_test("-f", path)) {
    bytes <- tryCatch(suppressWarnings(readBin(path, "raw", n = 12L)),
                      error = function(e) NULL)
    if (!is.null(bytes) && (length(bytes) < 12L || !identical(bytes[9:12], charToRaw("DUCK")))) {
      ledgr_store_rebuild_abort("invalid_marker", path)
    }
  }
  absent <- !file.exists(path) && file.access(dirname(path), 4L) == 0L
  rlang::abort(if (absent) "The external snapshot file is missing." else
                 "The external snapshot file is inaccessible or locked.",
               class = "ledgr_snapshot_source_unavailable", parent = e)
}

ledgr_bind_source <- function(con, record) {
  run <- ledgr_run_database(con)
  ledgr_store_assert_current(con, catalog = run$name)
  attr(con, "ledgr_database") <- run
  release <- function() invisible(FALSE)
  source <- run
  if (!record$kind %in% c("embedded", "external")) ledgr_snapshot_mismatch()
  if (identical(record$kind, "external")) {
    path <- record$locator
    if (!ledgr_external_path(path) || identical(ledgr_store_key(path), run$key)) {
      ledgr_snapshot_mismatch()
    }
    aliases <- DBI::dbGetQuery(con, "SELECT database_name FROM system.main.duckdb_databases()")$database_name
    repeat {
      alias <- basename(tempfile("ledgr_source_"))
      if (!tolower(alias) %in% tolower(aliases)) break
    }
    name <- DBI::dbQuoteIdentifier(con, alias)
    attached <- FALSE
    release <- function() {
      if (attached) {
        DBI::dbExecute(con, paste("DETACH", name))
        attached <<- FALSE
      }
    }
    ok <- FALSE
    on.exit(if (!ok) release(), add = TRUE)
    suspendInterrupts({
      tryCatch(DBI::dbExecute(con, paste("ATTACH", DBI::dbQuoteString(con, path),
                                         "AS", name, "(READ_ONLY)")),
               error = function(e) ledgr_attachment_failure(e, path))
      attached <- TRUE
    })
    ledgr_store_assert_current(con, path, catalog = alias)
    source <- ledgr_database(con, alias)
    if (!identical(source$key, ledgr_store_key(path))) ledgr_snapshot_mismatch()
  }
  attr(con, "ledgr_source_database") <- source
  attr(con, "ledgr_source_record") <- record
  ok <- TRUE
  list(con = con, release = release)
}

ledgr_prove_source <- function(con, force = FALSE) {
  record <- attr(con, "ledgr_source_record", exact = TRUE)
  if (is.null(record)) ledgr_snapshot_mismatch()
  ledgr_snapshot_ensure_verified(con, record$id, expected_root = record$root, force = force)
}

ledgr_relation <- function(con, tables) {
  db <- if (all(startsWith(tables, "snapshot_"))) ledgr_source_database(con) else ledgr_run_database(con)
  paste0(db$prefix, DBI::dbQuoteIdentifier(con, unname(tables)))
}
