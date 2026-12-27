# Only the batched bar section is intercepted. Use installed query,
# range predicate, validation, row packing, block checks and section root.
variant <- function(mode, bytes = FALSE, gut = FALSE) {
  ns <- asNamespace("ledgr")
  stopifnot(mode %in% c("current", "slice", "boundary"))
  env <- new.env(parent = ns)
  for (name in c("ledgr_snapshot_hash", "ledgr_r5_sections", "ledgr_r5_batched_section")) {
    fn <- get(name, ns)
    environment(fn) <- env
    env[[name]] <- fn
  }
  env$blocks <- list()
  env$changed <- 0L
  env$active <- FALSE
  env$planning <- 0
  block <- ns$ledgr_snapshot_hash_block_rows
  batched <- env$ledgr_r5_batched_section
  env$ledgr_r5_batched_section <- function(con, table, from, id, fields, keys, n, batch_rows) {
    env$active <- table == "snapshot_bars"
    on.exit(env$active <- FALSE)
    batched(con, table, from, id, fields, keys, n, batch_rows)
  }
  env$ledgr_r5_batch_ranges <- function(con, from, id, keys, fields, order, n, batch_rows) {
    start <- proc.time()[3]
    fine <- env$active && mode == "boundary"
    plan <- ns$ledgr_r5_batch_ranges(con, from, id, keys, fields, order, n, if (fine) block else batch_rows)
    if (fine) {
      env$plan <- plan
      env$stride <- batch_rows / block
      plan <- plan[seq.int(1L, nrow(plan), by = env$stride), , drop = FALSE]
    }
    env$planning <- env$planning + unname(proc.time()[3] - start)
    plan
  }
  # Balanced scalar comparisons. The first key has binary text order.
  # The second uses the same exact decimal microseconds as the planner.
  classify <- function(lo, hi) {
    if (lo == hi) return(paste0(lo, "::BIGINT"))
    mid <- (lo + hi + 1) %/% 2
    k <- env$plan[mid + 1L, ]
    env$extra <- c(env$extra, list(k$instrument_id, k$instrument_id, k$ts_utc))
    paste0("CASE WHEN system.main.encode(instrument_id) < system.main.encode(?::VARCHAR) OR ",
      "(system.main.encode(instrument_id) = system.main.encode(?::VARCHAR) AND ",
      "ts_utc < system.main.make_timestamp(?::BIGINT)) THEN ",
      classify(lo, mid - 1), " ELSE ", classify(mid, hi), " END")
  }
  env$ledgr_r5_block_sql <- function(table, row, order, from, offset = 0) {
    if (!env$active) return(ns$ledgr_r5_block_sql(table, row, order, from, offset))
    env$extra <- list()
    first <- offset / block
    if (mode == "current") {
      sql <- ns$ledgr_r5_block_sql(table, row, order, from, offset)
      payload <- ns$ledgr_r5_bytes()
    } else {
      env$changed <- env$changed + 1L
      if (gut) order <- sub("ASC NULLS LAST", "DESC NULLS LAST", order, fixed = TRUE)
      if (mode == "slice") {
        # Transform the list in place in the SQL expression before UNNEST.
        # A join to block numbers could duplicate the entire list per block.
        prefix <- paste0("WITH packed AS (SELECT system.main.list(", row, " ORDER BY ", order,
          ") AS items, system.main.count(*) AS sz FROM ", from, "), chunks AS (SELECT ",
          "unnest(system.main.list_transform(system.main.range(0,sz,", block, "), lambda j: ",
          "struct_pack(idx := j // ", block, " + ", first, ", vals := system.main.list_slice(items,",
          "j+1,j+", block, ")))) AS part FROM packed) ")
        select <- "part.idx AS block_no, system.main.length(part.vals) AS n"
        payload <- "system.main.create_sort_key(part.vals, 'ASC NULLS LAST')"
        tail <- " FROM chunks"
      } else {
        index <- classify(first, min(first + env$stride, nrow(env$plan)) - 1)
        prefix <- paste0("WITH assigned AS (SELECT ", index, " AS idx, * FROM ", from, ") ")
        select <- "idx AS block_no, system.main.count(*) AS n"
        payload <- ns$ledgr_r5_bytes(order, row)
        tail <- " FROM assigned GROUP BY idx"
      }
      sql <- paste0(prefix, "SELECT ", select, ', system.main.sha256(system.main."||"(',
        "system.main.encode(system.main.concat('", ns$ledgr_snapshot_domain(table),
        "BLOCK:", table, ":', block_no, ':', n, ':')), ", payload, ")) AS digest", tail)
    }
    if (bytes) sql <- sub(" AS digest FROM ", paste0(" AS digest, ", payload, " AS payload FROM "), sql, fixed = TRUE)
    sql
  }
  env$ledgr_r5_query <- function(con, sql, params = NULL) {
    force(sql) # Construct the decision tree and its bindings before reading them.
    if (env$active && length(env$extra)) params <- c(env$extra, params)
    env$extra <- list()
    got <- ns$ledgr_r5_query(con, sql, params)
    if (env$active && "block_no" %in% names(got)) {
      x <- got[order(got$block_no), , drop = FALSE]
      rownames(x) <- NULL
      env$blocks[[length(env$blocks) + 1L]] <- x
      if (is.null(env$sql)) {
        env$sql <- sql
        env$params <- params
      }
    }
    got
  }
  env
}
