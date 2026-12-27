# Closures in disposable environments. Keep admission, lineage and
# conflict semantics from the installed package.
ns <- asNamespace("ledgr")
catalogue <- function(mode, capture = NULL) {
  env <- new.env(parent = ns)
  f <- ns$ledgr_r5_catalogue
  environment(f) <- env
  if (!is.null(capture)) env$ledgr_r5_query <- function(...) capture
  if (mode == "installed") return(f)
  stopifnot(mode %in% c("base","collapse"))
  grouped <- function(meta) {
    ix <- seq_len(nrow(meta))
    if (mode == "collapse") collapse::gsplit(ix, meta$table_name, sort = FALSE, use.g.names = TRUE)
    else split(ix, meta$table_name)
  }
  env$grouped <- grouped
  # Keep the original SQL, type check and PK test. Use indices instead of row frames.
  code <- deparse(body(f), width.cutoff = 500L)
  at <- grep("vapply(names(ledgr_snapshot_layout)", code, fixed = TRUE)
  stopifnot(length(at)==1L)
  code <- append(code, "ix <- grouped(meta)", after = at - 1L)
  replace <- function(pattern, new) {
    i <- grep(pattern, code, fixed = TRUE)
    stopifnot(length(i) == 1L)
    code[i] <<- new
  }
  replace("section <- meta[", "at <- ix[[table]]")
  replace("actual <- section$data_type", paste0("actual <- meta$data_type[at[",
    if (mode == "collapse") "collapse::fmatch" else "match", "(names(fields),meta$column_name[at])]]"))
  code <- sub("vapply(section$pk,", "vapply(meta$pk[at],", code, fixed = TRUE)
  body(f) <- parse(text = code)[[1]]
  compiler::cmpfun(f)
}
single <- function() {
  f <- ns$ledgr_instrument_section
  env <- new.env(parent = ns)
  environment(f) <- env
  env$ledgr_r5_block_sql <- function(table, row, order, from, offset) {
    stopifnot(offset == 0)
    ns$ledgr_r5_single_block_sql(table, row, order, from)
  }
  f
}
status <- function(mode, gut = FALSE) {
  f <- ns$ledgr_status_runtime_conflicts
  if (mode == "installed") return(f)
  env <- new.env(parent = ns)
  environment(f) <- env
  env$groups <- function(ids, usable) {
    at <- which(usable)
    if (gut) return(list())
    if (mode == "collapse") {
      g <- collapse::group(ids[at], group.sizes = TRUE)
      keep <- attr(g, "group.sizes")[g] > 1L
      if (!any(keep)) return(list())
      collapse::gsplit(at[keep], as.integer(g[keep]), sort = FALSE)
    } else {
      key <- ids[at]
      g <- match(key, unique(key))
      keep <- tabulate(g)[g] > 1L
      if (!any(keep)) return(list())
      split(at[keep], g[keep])
    }
  }
  code <- body(f)
  stopifnot(identical(code[[11]][[1]], as.name("for")),
            identical(code[[11]][[4]][[2]], quote(candidates <- which(usable & rows$instrument_id == instrument_id))))
  code[[11]][[2]] <- as.name("candidates")
  code[[11]][[3]] <- quote(groups(rows$instrument_id, usable))
  code[[11]][[4]][[2]] <- quote(if (length(unique(rows$status[candidates])) == 1L) next)
  body(f) <- code
  compiler::cmpfun(f)
}

capture_catalogue <- function() {
  local <- new.env(parent = ns)
  f <- ns$ledgr_r5_catalogue
  environment(f) <- local
  local$ledgr_r5_query <- function(...) {
    local$meta <- ns$ledgr_r5_query(...)
    local$meta
  }
  stopifnot(identical(f(con, src), ns$ledgr_r5_catalogue(con, src)))
  local$meta
}
