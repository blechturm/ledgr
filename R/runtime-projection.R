ledgr_runtime_projection <- function(feature_values,
                                     universe,
                                     pulses_posix,
                                     feature_engine_version = ledgr_feature_engine_version(),
                                     alias_index = NULL,
                                     feature_planes = NULL) {
  universe <- as.character(universe)
  pulses_posix <- as.POSIXct(pulses_posix, tz = "UTC")
  feature_values <- feature_values %||% list()
  if (!is.list(feature_values) || is.null(names(feature_values)) && length(feature_values) > 0L) {
    rlang::abort("`feature_values` must be a named list of feature matrices.", class = "ledgr_invalid_runtime_projection")
  }

  feature_ids <- names(feature_values)
  if (length(feature_ids) > 0L) {
    if (anyNA(feature_ids) || any(!nzchar(feature_ids))) {
      rlang::abort("`feature_values` names must be non-empty feature IDs.", class = "ledgr_invalid_runtime_projection")
    }
    ledgr_abort_duplicate_feature_ids(feature_ids)
  }

  n_inst <- length(universe)
  n_pulse <- length(pulses_posix)
  # One formatted axis serves the matrix dimnames, pulse_index and pulses_iso.
  pulse_names <- ledgr_projection_pulse_names(pulses_posix)
  feature_values <- lapply(feature_values, function(value) {
    if (!is.matrix(value)) {
      rlang::abort("Each runtime projection feature value must be a matrix.", class = "ledgr_invalid_runtime_projection")
    }
    if (!identical(dim(value), c(n_inst, n_pulse))) {
      rlang::abort(
        "Each runtime projection matrix must have dimensions instruments x pulses.",
        class = "ledgr_invalid_runtime_projection"
      )
    }
    storage.mode(value) <- "double"
    dimnames(value) <- list(universe, pulse_names)
    value
  })

  instrument_index <- stats::setNames(seq_along(universe), universe)
  pulse_index <- stats::setNames(seq_along(pulses_posix), pulse_names)

  structure(
    list(
      feature_values = feature_values,
      instrument_index = instrument_index,
      pulse_index = pulse_index,
      pulses_posix = pulses_posix,
      pulses_iso = pulse_names,
      feature_engine_version = feature_engine_version,
      alias_index = alias_index,
      feature_planes = feature_planes
    ),
    class = c("ledgr_runtime_projection", "list")
  )
}

# Index availability-aware feature evidence planes (see
# ledgr_feature_plane_records()) into this projection's instrument x pulse
# cells. Every set is keyed row-major, `(row - 1) * n_pulse + column`, and
# sorted, so a read locates its cells by binary search: point sets by
# equality, segment and reason runs by their start and end keys.
ledgr_projection_index_planes <- function(record, universe, n_pulse) {
  if (is.null(record)) return(NULL)
  universe <- as.character(universe)
  mapped <- function(row) match(record$instrument_ids[row], universe)
  keyed <- function(row, col) as.numeric(mapped(row) - 1L) * n_pulse + col
  sorted <- function(key, ...) {
    keep <- !is.na(key)
    order_idx <- order(key[keep], method = "radix")
    c(list(key = key[keep][order_idx]), lapply(list(...), function(x) x[keep][order_idx]))
  }
  input <- sorted(keyed(record$input_row, record$input_col))
  output <- sorted(
    keyed(record$output_row, record$output_col),
    record$output_source_ts, record$output_age
  )
  segment <- sorted(
    keyed(record$segment_row, record$segment_start),
    keyed(record$segment_row, record$segment_end),
    record$segment_ready
  )
  reason <- sorted(
    keyed(record$reason_row, record$reason_start),
    keyed(record$reason_row, record$reason_end),
    record$reason_code
  )
  list(
    n_pulse = as.integer(n_pulse),
    calc_from = record$calc_from,
    calc_to = record$calc_to,
    input_carried = input$key,
    output_carried = output$key,
    output_source_ts = output[[2L]],
    output_age = output[[3L]],
    segment_start = segment$key,
    segment_end = segment[[2L]],
    segment_ready = segment[[3L]],
    reason_start = reason$key,
    reason_end = reason[[2L]],
    reason_code = reason[[3L]]
  )
}

ledgr_projection_pulse_names <- function(pulses_posix) {
  format(as.POSIXct(pulses_posix, tz = "UTC"), "%Y-%m-%dT%H:%M:%SZ", tz = "UTC")
}

ledgr_projection_from_feature_matrix <- function(feature_matrix,
                                                 universe,
                                                 pulses_posix,
                                                 feature_engine_version = ledgr_feature_engine_version(),
                                                 alias_index = NULL,
                                                 definitions = NULL) {
  feature_matrix <- feature_matrix %||% list()
  records <- attr(feature_matrix, "ledgr_feature_planes")
  if (!is.null(definitions)) {
    # Sweep definitions are deduplicated by fingerprint, while a projection
    # is addressed by concrete ID. Two definitions with one ID still refuse.
    if (length(definitions) == 0L) {
      feature_matrix <- list()
      records <- NULL
    } else {
      ids <- vapply(definitions, function(def) def$id, character(1), USE.NAMES = FALSE)
      duplicate <- anyDuplicated(ids)
      if (duplicate) {
        rlang::abort(
          sprintf("Runtime projection cannot represent duplicate concrete feature ID `%s`.",
                  ids[[duplicate]]),
          class = "ledgr_invalid_runtime_projection"
        )
      }
      names(feature_matrix) <- ids
    }
  }
  feature_planes <- if (is.null(records)) {
    NULL
  } else {
    stats::setNames(
      lapply(records, ledgr_projection_index_planes, universe = universe, n_pulse = length(pulses_posix)),
      names(feature_matrix)
    )
  }
  attr(feature_matrix, "ledgr_feature_planes") <- NULL
  ledgr_runtime_projection(
    feature_values = feature_matrix,
    universe = universe,
    pulses_posix = pulses_posix,
    feature_engine_version = feature_engine_version,
    alias_index = alias_index,
    feature_planes = feature_planes
  )
}

ledgr_projection_slice <- function(projection, pulses_posix) {
  if (!inherits(projection, "ledgr_runtime_projection")) {
    rlang::abort("`projection` must be a ledgr_runtime_projection object.", class = "ledgr_invalid_runtime_projection")
  }
  pulses_posix <- as.POSIXct(pulses_posix, tz = "UTC")
  pulse_names <- ledgr_projection_pulse_names(pulses_posix)
  missing <- setdiff(pulse_names, names(projection$pulse_index))
  if (length(missing) > 0L) {
    rlang::abort(
      sprintf("Runtime projection does not cover requested pulse timestamp(s): %s.", paste(missing, collapse = ", ")),
      class = "ledgr_invalid_runtime_projection"
    )
  }
  idx <- unname(projection$pulse_index[pulse_names])
  feature_values <- lapply(projection$feature_values, function(mat) {
    mat[, idx, drop = FALSE]
  })
  # Feature evidence planes are keyed to the prepared pulse axis. Production
  # slices an availability projection only onto its own validated axis (the
  # identity), so the planes are kept there and dropped otherwise; a frame
  # read on a projection without planes refuses rather than guessing.
  feature_planes <- projection$feature_planes
  if (!is.null(feature_planes) && !identical(idx, seq_along(projection$pulses_posix))) {
    feature_planes <- NULL
  }
  ledgr_runtime_projection(
    feature_values = feature_values,
    universe = names(projection$instrument_index),
    pulses_posix = pulses_posix,
    feature_engine_version = projection$feature_engine_version,
    alias_index = projection$alias_index,
    feature_planes = feature_planes
  )
}

ledgr_projection_feature_ids <- function(projection, feature_ids = NULL) {
  if (is.null(feature_ids)) {
    return(names(projection$feature_values))
  }
  feature_ids <- as.character(feature_ids)
  feature_ids[!is.na(feature_ids) & nzchar(feature_ids)]
}

ledgr_projection_feature_vector_accessor <- function(projection,
                                                      pulse_idx,
                                                      feature_ids = NULL,
                                                      active_alias_map = NULL,
                                                      prepared = NULL) {
  force(projection)
  force(pulse_idx)
  pulse_idx <- as.integer(pulse_idx)
  if (is.null(prepared)) {
    prepared <- ledgr_projection_feature_lookup_state(
      projection,
      feature_ids = feature_ids,
      active_alias_map = active_alias_map
    )
  }
  feature_values <- projection$feature_values

  function(feature_name, default = NA_real_) {
    feature_name <- ledgr_resolve_feature_name(feature_name, prepared$name_lookup)
    mat <- feature_values[[feature_name]]
    if (is.null(mat)) {
      return(rep(as.numeric(default), length(projection$instrument_index)))
    }
    as.numeric(mat[, pulse_idx])
  }
}

ledgr_projection_feature_name_state <- function(projection,
                                                feature_ids = NULL,
                                                active_alias_map = NULL) {
  available_features <- ledgr_projection_feature_ids(projection, feature_ids)
  active_lookup <- if (is.null(active_alias_map)) {
    list(valid = FALSE, value = NULL)
  } else {
    list(
      valid = TRUE,
      value = ledgr_feature_lookup_map(
        NULL,
        active_alias_map = active_alias_map
      )
    )
  }
  name_lookup <- ledgr_feature_name_lookup_state(
    available_features,
    active_alias_map = if (isTRUE(active_lookup$valid)) {
      active_lookup$value
    } else {
      NULL
    },
    normalized = TRUE
  )
  # A concrete ID remains readable even when an alias maps to it, so every ID
  # must be reserved against flat context fields.
  public_names <- c(name_lookup$aliases, name_lookup$feature_ids)
  collision <- intersect(public_names, ledgr_pulse_context_reserved_fields())
  if (length(collision) > 0L) {
    rlang::abort(
      sprintf("Feature `%s` collides with a reserved pulse context field.", collision[[1L]]),
      class = c("ledgr_invalid_feature_map", "ledgr_invalid_args")
    )
  }
  list(
    available_features = available_features,
    available_message = ledgr_feature_names_message(sort(
      available_features,
      method = "radix"
    )),
    known_features = name_lookup$feature_env,
    active_lookup = active_lookup,
    name_lookup = name_lookup,
    readable_names = name_lookup$readable_names,
    readable_columns = name_lookup$readable_columns,
    readable_env = name_lookup$readable_env
  )
}

ledgr_projection_feature_lookup_state <- function(projection,
                                                  feature_ids = NULL,
                                                  universe = NULL,
                                                  active_alias_map = NULL,
                                                  feature_name_state = NULL) {
  if (is.null(feature_name_state)) {
    feature_name_state <- ledgr_projection_feature_name_state(
      projection,
      feature_ids = feature_ids,
      active_alias_map = active_alias_map
    )
  }
  available_features <- feature_name_state$available_features
  known_features <- feature_name_state$known_features
  universe <- if (is.null(universe)) NULL else as.character(universe)
  active_lookup <- feature_name_state$active_lookup
  name_lookup <- feature_name_state$name_lookup

  list(
    available_features = available_features,
    available_message = feature_name_state$available_message,
    known_features = known_features,
    feature_values = projection$feature_values,
    universe = universe,
    active_lookup = active_lookup,
    name_lookup = name_lookup,
    readable_names = feature_name_state$readable_names,
    readable_columns = feature_name_state$readable_columns,
    readable_env = feature_name_state$readable_env
  )
}
