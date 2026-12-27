# Local copies of installed closures. No namespace mutation. Both sides
# run the same planner, predicates, byte encoder and block checks.
variant <- function(mode, capture = FALSE, gut = FALSE) {
  ns <- asNamespace("ledgr")
  env <- new.env(parent = ns)
  for (name in c("ledgr_snapshot_hash", "ledgr_r5_counts", "ledgr_r5_sections",
                 "ledgr_r5_batched_section")) {
    fn <- get(name, ns)
    environment(fn) <- env
    env[[name]] <- fn
  }
  env$blocks <- list()
  env$changed <- 0L
  env$fuse <- FALSE
  env$ledgr_snapshot_invalid_sql <- function(fields, bars) {
    bad <- ns$ledgr_snapshot_invalid_sql(fields, bars)
    if (env$fuse && bars) bad[2] <- "FALSE"
    bad
  }
  env$ledgr_r5_block_sql <- function(table, row, order, from, offset = 0) {
    sql <- ns$ledgr_r5_block_sql(table, row, order, from, offset)
    if (env$fuse && table == "snapshot_bars") {
      # Same predicate as the counts scan, now reduced per logical block.
      bad <- ns$ledgr_snapshot_invalid_sql(ns$ledgr_r5_layout[[table]], TRUE)[2]
      term <- substr(bad, nchar("coalesce(system.main.bool_or(") + 1L, nchar(bad) - nchar("), FALSE)"))
      sql <- sub(" AS content FROM ", paste0(" AS content, ", term, " AS bad FROM "), sql, fixed = TRUE)
      sql <- sub(" AS digest FROM numbered", paste0(" AS digest, ",
        if (gut) "FALSE" else "coalesce(system.main.bool_or(bad), FALSE)",
        " AS invalid_price FROM numbered"), sql, fixed = TRUE)
      stopifnot(grepl(" AS invalid_price FROM", sql, fixed = TRUE))
      env$changed <- env$changed + 1L
    }
    if (mode == "late" && table == "snapshot_lifetime") {
      # Repeat the identical bounded selection. No unfiltered payload join.
      parts <- strsplit(sql, paste0(", ", row, " AS content FROM ", from, ") SELECT "), fixed = TRUE)[[1]]
      stopifnot(length(parts) == 2L)
      env$changed <- env$changed + 1L
      rank <- sub("WITH numbered AS (", "WITH ranks AS (", parts[1], fixed = TRUE)
      sql <- paste0(rank, ", system.main.encode(fact_id) AS k FROM ", from,
        "), numbered AS (SELECT ranks.rn, ", row, " AS content FROM ", from,
        " JOIN ranks ON system.main.encode(fact_id) = ranks.k) SELECT ", parts[2])
    }
    sql
  }
  env$ledgr_r5_query <- function(con, sql, params = NULL) {
    if (startsWith(sql, "WITH ranks AS (")) params <- rep(params, 2L)
    got <- ns$ledgr_r5_query(con, sql, params)
    if ("invalid_price" %in% names(got) && !all(!got$invalid_price)) {
      rlang::abort("Non-finite numeric encountered while hashing snapshot.",
                   class = c("ledgr_snapshot_hash_encoding_invalid", "ledgr_invalid_state"))
    }
    if (capture && "block_no" %in% names(got)) {
      block <- got[order(got$block_no), c("block_no", "n", "digest")]
      rownames(block) <- NULL
      env$blocks[[length(env$blocks) + 1L]] <- block
      if (is.null(env$sql)) {
        env$sql <- sql
        env$params <- params
      }
    }
    got
  }
  # Only fuse on a proven large bar section. If a number can conflict
  # with a key error, retain the original validator and refusal order.
  counts <- env$ledgr_r5_counts
  env$ledgr_r5_counts <- function(con, source, id, key_proven) {
    env$fuse <- mode == "fused" && all(key_proven)
    result <- counts(con, source, id, key_proven)
    if (env$fuse && result$n[["snapshot_bars"]] <= env$limit) {
      env$fuse <- FALSE
      result <- counts(con, source, id, key_proven)
    }
    result
  }
  env$limit <- 400000L
  env
}
