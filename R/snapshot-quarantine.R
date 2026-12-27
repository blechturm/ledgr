#' Read quarantined snapshot observations
#'
#' Returns observations excluded while building a snapshot with
#' `invalid_observations = "quarantine"`, and, under reason
#' `off_session_bar`, valid bars that were sealed on no declared open-session
#' close and therefore never become a pulse of an availability-aware run. The
#' rows and reasons are read
#' from sealed snapshot evidence without adding a new interpretation.
#' Off-session records are derived from the hashed bars and sessions and are
#' not themselves part of the snapshot hash.
#'
#' @param snapshot A sealed `ledgr_snapshot` object.
#' @return A tibble with quarantine identifiers, supplied identifiers and
#'   timestamps, reasons, `source`, `original_row` (a list-column of named
#'   records preserving the submitted values, types and column order), and
#'   `disposition` (`"excluded"` for a quarantined row, `"sealed_not_a_pulse"`
#'   for an off-session bar). A snapshot
#'   with no quarantined observations returns a zero-row tibble with the same
#'   columns.
#' @export
ledgr_snapshot_quarantine <- function(snapshot) {
  if (!inherits(snapshot, "ledgr_snapshot")) {
    rlang::abort(
      "`snapshot` must be a ledgr_snapshot object.",
      class = "ledgr_invalid_snapshot"
    )
  }
  opened <- ledgr_snapshot_connection(snapshot)
  if (isTRUE(opened$opened_new)) {
    on.exit(ledgr_snapshot_close(snapshot), add = TRUE)
  }
  info <- ledgr_snapshot_info(opened$con, snapshot$snapshot_id)
  if (!identical(info$status[[1L]], "SEALED")) {
    rlang::abort(
      "Quarantined observations can be read only from a sealed snapshot.",
      class = "LEDGR_SNAPSHOT_NOT_SEALED"
    )
  }
  ledgr_snapshot_ensure_verified(
    opened$con,
    snapshot$snapshot_id
  )

  data <- ledgr_observation_read(opened$con, ledgr_r5_store(opened$con, NULL), snapshot$snapshot_id)
  rows <- data$rows
  fields <- data$fields
  # Only the public reader materializes one named list per requested original.
  columns <- lapply(split(seq_len(nrow(fields)), fields$ordinal), function(at) {
    col <- fields[at, , drop = FALSE]
    kind <- col$kind[1L]
    value <- switch(kind, character = col$text, integer = col$integer_value, logical = col$flag,
      double = {
        x <- col$number
        x[col$state == "nan"] <- NaN
        x[col$state == "pos_inf"] <- Inf
        x[col$state == "neg_inf"] <- -Inf
        x
      },
      ordered = , factor = {
        levels <- data$levels$label[data$levels$field_name == col$field_name[1L]]
        structure(col$integer_value, levels = levels, class = c(if (kind == "ordered") "ordered", "factor"))
      },
      Date = , POSIXct = {
        x <- col$number
        if (col$backing[1L] == "integer") storage.mode(x) <- "integer"
        if (kind == "Date") structure(x, class = "Date") else
          structure(x, class = c("POSIXct", "POSIXt"), tzone = if (!is.na(col$zone[1L])) col$zone[1L])
      })
    value[match(rows$quarantine_id, col$quarantine_id)]
  })
  names(columns) <- unique(fields$field_name)
  rows$original_row <- lapply(seq_len(nrow(rows)), function(i) lapply(columns, `[`, i))
  tibble::as_tibble(rows)
}
