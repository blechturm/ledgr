# Isolated strategy-parameter projection. No changes to the ledgr store.
# This fork admits nonempty numeric vectors and flat lists of numeric scalars.
flatten <- function(p) {
  stopifnot(is.list(p), length(p) > 0L, !is.null(names(p)))
  fields <- lapply(seq_along(p), function(i) {
    x <- p[[i]]
    stopifnot(length(x) > 0L, !length(setdiff(names(attributes(x)), "names")))
    parts <- if (is.list(x)) x else as.list(x)
    kind <- vapply(parts, typeof, "")
    stopifnot(all(kind %in% c("double", "integer")), all(lengths(parts) == 1L),
              all(vapply(parts, function(v) is.null(attributes(v)) && is.finite(v), TRUE)))
    data.frame(field_no = i, field = names(p)[i], container = typeof(x),
      item_no = seq_along(x), label = if (is.null(names(x))) NA_character_ else names(x),
      kind = unname(kind),
      int_value = vapply(parts, function(v) if (is.integer(v)) v else NA_integer_, 0L),
      dbl_value = vapply(parts, function(v) if (is.double(v)) v else NA_real_, 0.0),
      row.names = NULL)
  })
  do.call(rbind, fields)
}
inflate <- function(rows) {
  fields <- split(rows, factor(rows$field_no, levels = unique(rows$field_no)))
  names(fields) <- vapply(fields, function(z) z$field[1L], "")
  lapply(fields, function(z) {
    x <- switch(z$container[1L], integer = z$int_value, double = z$dbl_value,
      list = lapply(seq_len(nrow(z)), function(i) {
        if (z$kind[i] == "integer") z$int_value[i] else z$dbl_value[i]
      }), stop("unsupported container"))
    if (!all(is.na(z$label))) names(x) <- z$label
    x
  })
}
project <- function(input, arm) {
  if (arm == "json") {
    return(data.frame(sweep_id = input$sweep, candidate_id = input$id,
      params_json = vapply(input$value, ledgr:::ledgr_sweep_storage_json, "")))
  }
  do.call(rbind, lapply(seq_along(input$value), function(i) {
    data.frame(sweep_id = input$sweep[i], candidate_id = input$id[i], flatten(input$value[[i]]))
  }))
}
store <- function(path, rows) {
  db <- DBI::dbConnect(duckdb::duckdb(), path)
  on.exit(DBI::dbDisconnect(db, shutdown = TRUE))
  DBI::dbWriteTable(db, "parameters", rows)
  DBI::dbExecute(db, "CHECKPOINT")
  invisible(NULL)
}
fetch <- function(db, arm, sweep, id = NULL, gut = FALSE) {
  query <- "SELECT * FROM parameters WHERE sweep_id = ?"
  if (!is.null(id)) query <- paste(query, "AND candidate_id = ?")
  query <- paste(query, "ORDER BY candidate_id")
  if (arm == "typed") query <- paste0(query, ", field_no, item_no", if (gut) " DESC")
  rows <- DBI::dbGetQuery(db, query, params = as.list(c(sweep, id)))
  if (!nrow(rows)) return(list(values = list(), rows = 0L))
  if (arm == "json") {
    x <- setNames(lapply(rows$params_json, ledgr:::ledgr_json_read_nested), rows$candidate_id)
  } else {
    x <- lapply(split(rows, rows$candidate_id), inflate)
  }
  list(values = x, rows = nrow(rows))
}
