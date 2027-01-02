# Operator tests 1 to 4 of release update 139 follow-up (2027-01-02) on the
# private first look: is the ledger difference only the posting order inside
# a pulse (owner A), and do cash, equity, running maximum and drawdown follow
# from it? Prints counts and booleans only: no value, instrument, date or
# identifier.
#   Rscript --vanilla attribution_tests.R <reference_root> <candidate_root> <definitions.R> <state.json>
a <- commandArgs(TRUE)
source(a[[3L]])
state <- jsonlite::read_json(a[[4L]], simplifyVector = TRUE)
cols <- c(typed_ledger_common, typed_ledger_accounting)
outcome <- setdiff(cols, c("event_id", "run_id", "source_fact_id", "event_seq"))

# The candidate's posting key, from its own ORDER BY (R/corporate-action-settlement.R
# at ebc9cb24a), as a rank per fact of the candidate's store. Read-only.
con <- DBI::dbConnect(duckdb::duckdb(), state$snapshot_path, read_only = TRUE)
rank <- DBI::dbGetQuery(con, paste(
  "SELECT fact_id, row_number() OVER (ORDER BY entitlement_time ASC NULLS LAST,",
  "encode(parent_instrument_id) ASC NULLS LAST, encode(subtype) ASC NULLS LAST,",
  "effective_time ASC NULLS LAST, knowledge_time ASC NULLS LAST, payment_time ASC NULLS LAST,",
  "gross_cash_per_parent_unit ASC NULLS LAST, signbit(gross_cash_per_parent_unit) DESC NULLS LAST,",
  "encode(recipient_instrument_id) ASC NULLS LAST, recipient_quantity_per_parent_unit ASC NULLS LAST,",
  "signbit(recipient_quantity_per_parent_unit) DESC NULLS LAST, complete ASC NULLS LAST,",
  "gross_cash_validated ASC NULLS LAST, recipient_identity_validated ASC NULLS LAST,",
  "recipient_quantity_validated ASC NULLS LAST, encode(refusal_reason) ASC NULLS LAST,",
  "encode(fact_id) ASC NULLS LAST) AS key_rank",
  "FROM snapshot_equity_corporate_actions WHERE snapshot_id = ?"), params = list(state$snapshot_id))
DBI::dbDisconnect(con, shutdown = TRUE)
cat("KEY facts ranked", nrow(rank), "| fact ids unique", !anyDuplicated(rank$fact_id), "\n")

num <- function(v) suppressWarnings(as.numeric(v))
when <- function(v) as.numeric(as.POSIXct(sub("Z$", "", v), format = "%Y-%m-%dT%H:%M:%OS", tz = "UTC"))
blocks_of <- function(d) {
  # Maximal runs of consecutive CASHFLOW rows inside one timestamp.
  is_cash <- d$event_type == "CASHFLOW"
  start <- is_cash & c(TRUE, !(is_cash[-nrow(d)] & d$ts_utc[-nrow(d)] == d$ts_utc[-1L]))
  ifelse(is_cash, cumsum(start), 0L)
}
for (w in c("w2_article", "w2_minvar", "w3_changing", "w3_full")) {
  x <- normalize_ledger(read_canonical(file.path(a[[1L]], w, "r1", "ledger.csv")), json = TRUE)
  y <- normalize_ledger(read_canonical(file.path(a[[2L]], w, "r1", "ledger.csv")), json = FALSE)
  stopifnot(identical(x$event_seq, y$event_seq))
  kx <- do.call(paste, c(x[outcome], sep = "\r")); ky <- do.call(paste, c(y[outcome], sep = "\r"))
  cat("WORKLOAD", w, "\n")

  # Test 1. Give every reference posting the candidate fact of its twin (equal
  # content in the same pulse; equal twins in their order), sort each reference
  # block by the candidate's key, keep the block's sequence numbers, compare.
  occ <- function(k) stats::ave(seq_along(k), k, FUN = seq_along)
  twin <- match(paste(kx, occ(kx)), paste(ky, occ(ky)))
  bx <- blocks_of(x); by <- blocks_of(y)
  key <- rank$key_rank[match(y$source_fact_id[twin], rank$fact_id)]
  cashrow <- x$event_type == "CASHFLOW"
  cat("  test 1: postings without a twin", sum(cashrow & is.na(twin)), "| without a key rank", sum(cashrow & is.na(key)),
      "| blocks equal on both sides", identical(bx, by), "\n")
  new <- x
  idx <- which(cashrow)
  ord <- idx[order(bx[idx], key[idx], method = "radix")]
  new[idx, ] <- x[ord, ]
  new$event_seq <- x$event_seq
  compared <- c("event_seq", outcome)
  differing <- rowSums(new[compared] != y[compared]) > 0L
  cat("  test 1: rows differing after the reference is re-sequenced by the candidate's key:", sum(differing),
      "of", nrow(y), "| before:", sum(kx != ky), "\n")
  ykey <- rank$key_rank[match(y$source_fact_id, rank$fact_id)]
  asc <- tapply(ykey[idx], by[idx], function(v) !is.unsorted(v, strictly = TRUE))
  cat("  test 1: candidate blocks in strictly ascending key order:", sum(asc), "of", length(asc), "\n")

  # Test 2.
  moved <- kx != ky
  size <- table(bx[idx])
  moved_blocks <- unique(bx[moved])
  cat("  test 2: moved rows", sum(moved), "| not a corporate-action cash posting",
      sum(moved & !(x$event_type == "CASHFLOW" & x$source == "corporate_action_cash")),
      "| moved blocks", length(moved_blocks), "| with fewer than two postings",
      sum(size[as.character(moved_blocks)] < 2L), "| moved rows outside any block", sum(moved & bx == 0L), "\n")

  # Test 3. Cash by each build's own ledger, one addition per row in ledger
  # order (both builds' replays do that), against that build's stored cash.
  replay <- function(d, eq, per_pulse = FALSE) {
    delta <- num(d$cash_delta)
    fill <- is.na(delta)
    if (any(fill)) {
      dir <- c(1, -1)[match(d$side[fill], c("BUY", "SELL"))]
      delta[fill] <- -dir * num(d$qty[fill]) * num(d$price[fill]) - num(d$fee[fill])
    }
    if (per_pulse) {
      # Variant: the postings of one block added as one sum.
      b <- blocks_of(d); grp <- ifelse(b > 0L, paste0("b", b), paste0("r", seq_len(nrow(d))))
      first <- !duplicated(grp)
      sums <- tapply(delta, factor(grp, levels = unique(grp)), sum)
      delta <- ifelse(first, sums[grp], 0)
    }
    cash <- 1e6; after <- numeric(nrow(d))
    for (i in seq_len(nrow(d))) { cash <- cash + delta[[i]]; after[[i]] <- cash }
    last <- findInterval(when(eq$ts_utc), when(d$ts_utc))
    out <- rep(1e6, nrow(eq)); out[last > 0L] <- after[last[last > 0L]]
    out
  }
  read_eq <- function(root) { e <- read_canonical(file.path(root, w, "r1", "equity.csv")); e[order(e$ts_utc, method = "radix"), ] }
  ex <- read_eq(a[[1L]]); ey <- read_eq(a[[2L]])
  stopifnot(!is.unsorted(x$ts_utc), !is.unsorted(y$ts_utc), identical(ex$ts_utc, ey$ts_utc))
  cx <- replay(x, ex); cy <- replay(y, ey)
  cat("  test 3: cash_delta missing on fills: reference", sum(is.na(num(x$cash_delta)) & x$event_type == "FILL"),
      "candidate", sum(is.na(num(y$cash_delta)) & y$event_type == "FILL"), "\n")
  cat("  test 3: stored cash differing from the row-by-row replay: reference", sum(cx != num(ex$cash)),
      "| candidate", sum(cy != num(ey$cash)), "of", nrow(ex), "\n")
  cat("  test 3: variant, one sum per block: reference", sum(replay(x, ex, TRUE) != num(ex$cash)),
      "| candidate", sum(replay(y, ey, TRUE) != num(ey$cash)), "\n")
  cat("  test 3: the candidate's rows in the reference's order, one sum per block, against the reference's stored cash:",
      sum(replay(y[twin, ], ex, TRUE) != num(ex$cash)), "differing | the reference's rows in the candidate's order, row by row, against the candidate's stored cash:",
      sum(replay(new, ey) != num(ey$cash)), "differing\n")
  cat("  test 3: order alone (candidate's order, one sum per block) against the reference's stored cash:",
      sum(replay(y, ex, TRUE) != num(ex$cash)), "differing | rule alone (reference's order, row by row) against the reference's stored cash:",
      sum(cx != num(ex$cash)), "differing\n")
  cx <- replay(x, ex, TRUE)  # the reference's own rule for test 4
  two <- names(size)[size >= 2L]
  first_two <- min(x$ts_utc[bx %in% as.integer(two)])
  first_diff <- ex$ts_utc[which(ex$equity != ey$equity | ex$cash != ey$cash)[1L]]
  cat("  test 3: first differing equity or cash row at or after the first pulse with two or more postings:", first_diff >= first_two, "\n")

  # Test 4.
  pvx <- num(ex$positions_value); pvy <- num(ey$positions_value)
  cat("  test 4: positions_value cells differing between the builds:", sum(ex$positions_value != ey$positions_value), "\n")
  derived <- function(cash, pv, e) {
    eq <- cash + pv; rm <- cummax(eq)
    c(equity = sum(eq != num(e$equity)), running_max = sum(rm != num(e$running_max)),
      drawdown_a = sum((eq / rm - 1) != num(e$drawdown)), drawdown_b = sum(((eq - rm) / rm) != num(e$drawdown)),
      drawdown_c = sum((1 - eq / rm) != num(e$drawdown)), drawdown_d = sum(((rm - eq) / rm) != num(e$drawdown)))
  }
  dx <- derived(cx, pvx, ex); dy <- derived(cy, pvy, ey)
  cat("  test 4: cells differing from the recomputation, reference:", paste(names(dx), dx, collapse = ", "), "\n")
  cat("  test 4: cells differing from the recomputation, candidate:", paste(names(dy), dy, collapse = ", "), "\n")
}
