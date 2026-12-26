#' Create a snapshot (v0.1.1)
#'
#' Creates a row in `snapshots` with status `CREATED`. Does not import any data.
#'
#' Snapshot mutability rule: snapshots are mutable only while their status is
#' `CREATED` (imports/seal will fail for `SEALED` and `FAILED` snapshots).
#'
#' If `snapshot_id` is `NULL`, generates an id of the form
#' `snapshot_{YYYYmmdd_HHMMSS}_{4-hex}` (v0.1.1 spec, appendix A section 3.1).
#'
#' Timestamps are stored in UTC and normalized to ISO8601 `...Z` form.
#'
#' @param con A DBI connection to DuckDB.
#' @param snapshot_id Optional snapshot identifier.
#' @param meta Optional named list of descriptive notes, outside the content
#'   hash. Supply plain vectors, factors, Date, UTC POSIXct or lists.
#'   Use a named list of columns for a data frame or matrix, integer values
#'   for bytes and an ordinary factor with explicit levels for ordered data.
#'   Bounds are 16 nested lists below the root, 65,536 nodes, 16,777,216
#'   leaf elements and as many factor levels. Counts accept whole numbers,
#'   times require UTC instants and `price_basis` requires a supported label.
#'   A missing reserved value stays typed until seal fills defaults.
#'   See [ledgr_snapshot_info()] for actual counts.
#' @return The snapshot_id (character(1)).
#' @details
#' Errors:
#' - `ledgr_snapshot_exists` if `snapshot_id` already exists.
#'
#' @section Articles:
#' Durable experiment stores:
#' `vignette("experiment-store", package = "ledgr")`
#' `system.file("doc", "experiment-store.html", package = "ledgr")`
#'
#' @examples
#' db_path <- tempfile(fileext = ".duckdb")
#' con <- ledgr_db_init(db_path)
#' snapshot_id <- ledgr_snapshot_create(
#'   con,
#'   snapshot_id = "snapshot_20200101_000000_abcd"
#' )
#' snapshot_id
#' DBI::dbDisconnect(con, shutdown = TRUE)
#' @export
ledgr_snapshot_create <- function(con, snapshot_id = NULL, meta = NULL) {
  if (!DBI::dbIsValid(con)) {
    rlang::abort("`con` must be a valid DBI connection.", class = "ledgr_invalid_con")
  }
  ledgr_store_assert_current(con)

  if (!is.null(snapshot_id)) {
    if (!is.character(snapshot_id) || length(snapshot_id) != 1 || is.na(snapshot_id) || !nzchar(snapshot_id)) {
      rlang::abort("`snapshot_id` must be NULL or a non-empty character scalar.", class = "ledgr_invalid_args")
    }
  }

  if (is.null(meta)) meta <- list()
  envelope <- ledgr_metadata_pack(meta)

  created_at_iso <- format(as.POSIXct(Sys.time(), tz = "UTC"), "%Y-%m-%dT%H:%M:%SZ", tz = "UTC")
  created_at_ts <- as.POSIXct(created_at_iso, tz = "UTC", format = "%Y-%m-%dT%H:%M:%SZ")

  if (is.null(snapshot_id)) {
    snapshot_id <- ledgr_snapshot_id_generate(created_at_iso)
  }

  exists <- DBI::dbGetQuery(
    con,
    ledgr_sql(con, "SELECT COUNT(*) AS n FROM {source}snapshots WHERE system.main.encode(snapshot_id) = system.main.encode(?::VARCHAR)"),
    params = list(snapshot_id)
  )$n[[1]] > 0
  if (isTRUE(exists)) {
    rlang::abort(
      sprintf("snapshot_id already exists: %s", snapshot_id),
      class = "ledgr_snapshot_exists"
    )
  }

  publish <- function() {
    row <- envelope$row
    statement <- paste0("INSERT INTO {source}snapshots (snapshot_id, status, created_at_utc, ",
      "hash_rule_version, ", paste(names(row), collapse = ", "), ") VALUES (?, 'CREATED', ?, ?, ",
      paste(rep("?", length(row)), collapse = ", "), ")")
    DBI::dbExecute(con, ledgr_sql(con, statement), params = c(
      list(snapshot_id, created_at_ts, ledgr_snapshot_content_hash_rule_version), unname(as.list(row))))
    ledgr_parameter_write(con, "snapshot", snapshot_id, 0L, "metadata", row$user_fingerprint, list(envelope$user))
  }
  if (ledgr_diagnostic_explicit_transaction(con)) publish() else ledgr_store_transaction(con, publish)

  snapshot_id
}

ledgr_snapshot_id_generate <- function(created_at_iso) {
  if (!is.character(created_at_iso) || length(created_at_iso) != 1 || is.na(created_at_iso) || !nzchar(created_at_iso)) {
    rlang::abort("Internal error: created_at_iso must be a non-empty character scalar.", class = "ledgr_internal_error")
  }

  ts <- gsub(
    "[-:]",
    "",
    sub(
      "^([0-9]{4})-([0-9]{2})-([0-9]{2})T([0-9]{2}):([0-9]{2}):([0-9]{2})Z$",
      "\\1\\2\\3_\\4\\5\\6",
      created_at_iso
    )
  )

  env <- ledgr_snapshot_id_state_env()
  env$counter <- env$counter + 1L

  suffix <- substr(
    digest::digest(paste0(created_at_iso, ":", Sys.getpid(), ":", env$counter), algo = "sha256"),
    1,
    4
  )

  paste0("snapshot_", ts, "_", suffix)
}

ledgr_snapshot_id_state_env <- local({
  e <- new.env(parent = emptyenv())
  e$counter <- 0L
  function() e
})
