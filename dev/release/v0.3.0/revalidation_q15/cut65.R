source("audit-common.R")
load_fixtures("return-panels-and-retained-evidence")
load_fixtures("diagnostic-input-gates")
load_fixtures("validation-diagnostics")
ownership <- "a subset can drop proved observations only and stored histories cannot lose an endpoint"
mixed_prefix <- "a stopped sweep retains its valued prefix and closed trades while withholding rates"
diagnostics <- "only completed candidates enter return panels trial counts and DSR"

check("65.56", fixture(ownership, "for (key in", quote({
  eq(ledgr:::ledgr_experiment_store_version(ledgr:::get_connection(s)), 137L)
  stopifnot(all(x$time_in_market > 0))
  bad <- x
  child <- attr(x, "sweep_returns")
  eq(child$candidate_id[5], x$candidate_id[2])
  attr(bad, "sweep_returns")$candidate_id[5] <- "unknown"
  eq(which(child$candidate_id != attr(bad, "sweep_returns")$candidate_id), 5L)
  if (arm == "red65") {
    # This is the existing before-discard expectation. The red must discard
    # the damaged owner and still return the requested owner's complete cells.
    result <- bad[1, ]
    eq(result$candidate_id, x$candidate_id[1])
    expected <- ledgr_sweep_returns(x[1, ])
    nonempty(expected)
    eq(ledgr_sweep_returns(result), expected)
    red <- tryCatch(expect_error(bad[1, ], class = "ledgr_invalid_args"), error = identity)
    stopifnot(inherits(red, "expectation_failure"))
    cat("65.56 original expectation red:", conditionMessage(red), "\n")
  } else {
    expect_error(bad[1, ], class = "ledgr_invalid_args")
    expect_error(ledgr_sweep_returns(bad, x$candidate_id[1]), class = "ledgr_invalid_args")
    expect_error(ledgr_sweep_save(bad, s, "bad"), class = "ledgr_invalid_args")
  }
})))
if (arm != "candidate") finish()

fixture(mixed_prefix, "for (sweep in", quote({
  ids <- x$candidate_id
  eq(x$status, c("DONE", "INCOMPLETE"))
  eq(x$n_trades, c(1L, 1L))
  all <- ledgr_sweep_returns(x)
  trades <- ledgr_sweep_trades(x, ids)
  nonempty(all, trades)
  eq(trades$realized_pnl, c(2, 2))
  cp <- copy_closed(s)
  on.exit(ledgr_snapshot_close(cp), add = TRUE)
  copied <- ledgr_sweep_open(cp, "prefix")
  views <- list(x, reopened, copied)
  check("65.03", {
    eq(copied$candidate_id, ids)
    eq(ledgr_sweep_returns(copied), ledgr_sweep_returns(reopened))
    eq(ledgr_sweep_trades(copied, ids), ledgr_sweep_trades(reopened, ids))
    eq(without_locator(ledgr_sweep_returns(copied)), without_locator(all))
    eq(without_locator(ledgr_sweep_trades(copied, ids)), without_locator(trades))
  })
  for (i in seq_along(views)) {
    view <- views[[i]]
    check(paste0("65.06/view", i), {
      expected <- all[all$candidate_id == ids[1], ]
      eq(expected$equity, c(1000, 1000, 1002, 1002, 1001, 1000))
      for (value in c("returns", "equity")) {
        column <- if (value == "returns") "period_return" else value
        wide <- ledgr_sweep_returns_wide(view, ids[1], value)
        eq(names(wide), c("ts_utc", ids[1]))
        eq(wide$ts_utc, expected$ts_utc)
        eq(wide[[ids[1]]], expected[[column]])
      }
    })
    check(paste0("65.07/view", i), {
      expected <- rbind(all[all$candidate_id == ids[2], ], all[all$candidate_id == ids[1], ])
      eq(unique(expected$status), c("INCOMPLETE", "DONE"))
      eq(without_locator(ledgr_sweep_returns(view, rev(ids))), without_locator(expected))
    })
    check(paste0("65.11/view", i), {
      long <- ledgr_sweep_returns(view[0, ])
      # Use the public columns pinned by the populated export, including UTC.
      expected <- tibble::tibble(sweep_id = character(), candidate_id = character(),
        status = character(), ts_utc = as.POSIXct(character(), tz = "UTC"),
        equity = numeric(), period_return = numeric())
      eq(long, expected)
    })
  }
}))

fixture(diagnostics, "expect_identical(mixed$status", quote({
  ids <- c("clean", "frozen")
  eq(mixed$status, c("DONE", "DONE", "INCOMPLETE", "FAILED"))
  stopifnot(all(mixed$time_in_market[1:2] > 0))
  check("65.61 68.33", {
    for (value in c("returns", "equity")) {
      field <- if (value == "returns") "period_return" else value
      long <- ledgr_sweep_returns(done)
      nonempty(long)
      wide <- ledgr_sweep_returns_wide(mixed, rev(ids), value)
      eq(names(wide), c("ts_utc", rev(ids)))
      for (id in ids) {
        eq(wide$ts_utc, long$ts_utc[long$candidate_id == id])
        eq(wide[[id]], long[[field]][long$candidate_id == id])
      }
    }
  })
  check("68.32", {
    for (value in c("returns", "equity")) for (id in c("incomplete", "failed")) {
      err <- refuses(ledgr_sweep_returns_wide(mixed, id, value),
                     "ledgr_sweep_returns_candidate_not_completed")
      eq(err$excluded_candidate_ids, id)
    }
  })
}))

check("65.18", fixture("inherited histories require proved omissions and save only selected owners",
  "views <-", quote({
    stopifnot(all(x$time_in_market > 0))
    eq(v$candidate_id, x$candidate_id[c(3L, 1L)])
    for (initial in list(v, dplyr::slice(x, 3, 1))) {
      narrowed <- initial[1, ]
      expected <- ledgr_sweep_returns(x[3, ])
      nonempty(expected)
      eq(narrowed$candidate_id, x$candidate_id[3])
      eq(ledgr_sweep_returns(narrowed), expected)
    }
  })))

fixture(mixed_prefix, "for (sweep in", quote({
  con <- ledgr:::get_connection(s)
  ids <- x$candidate_id
  eq(x$n_trades, c(1L, 1L))
  ledgr_sweep_save(x[1, ], s, "part")
  other_exp <- experiment(s, function(ctx, params) c(A = 1, B = 0))
  folds <- ledgr_folds_rolling("2020-01-01", "2020-01-06T23:59:59Z", "3 days", "3 days")
  other <- ledgr_walk_forward(other_exp, data.frame(row.names = 1), folds,
                              ledgr_rule_argmax("annualized_return"))
  on.exit(close_walk_test_runs(other$test_runs), add = TRUE)
  nonempty(other$scores, ledgr_results(other$test_runs[[1]], "fills"))
  read <- function() c(native(con, c(sweep_tables, "ledger_events")),
                       walk_publication_rows(con, other$session_id))
  before <- read()
  raw_part <- function(tab) before[[tab]][before[[tab]]$sweep_id == "part", , drop = FALSE]
  part_ret <- raw_part("sweep_returns")
  part_trades <- raw_part("sweep_trades")
  nonempty(part_ret, part_trades, before$snapshots, before$sweeps, before$sweep_parameter_map)
  check("65.30", {
    for (table in c("sweep_returns", "sweep_trades")) {
      raw <- before[[table]]
      expected <- raw[raw$sweep_id == "prefix" & raw$candidate_row == 1L, ]
      expected$sweep_id <- "part"
      actual <- raw_part(table)
      rownames(expected) <- rownames(actual) <- NULL
      nonempty(expected)
      eq(actual, expected)
    }
    eq(part_ret$pulse_index, 1:6)
    eq(part_trades$trade_seq, 1L)
  })
  for (mode in c("swap", "unknown", "row", "sweep")) {
    bad <- x
    for (table in c("sweep_returns", "sweep_trades")) {
      raw <- attr(x, table)
      nonempty(raw)
      j <- which(raw$candidate_row == 2L)
      nonempty(j)
      keys <- raw[c("candidate_id", "candidate_row")]
      eq(unique(keys$candidate_id[j]), ids[2])
      if (mode == "swap") {
        raw$candidate_id <- rev(ids)[raw$candidate_row]
        eq(raw$candidate_id, rev(ids)[keys$candidate_row])
        eq(raw$candidate_row, keys$candidate_row)
        stopifnot(all(raw$candidate_id != keys$candidate_id))
      } else if (mode == "unknown") {
        raw$candidate_id[j] <- "unknown-owner"
        raw$candidate_row[j] <- 99L
        eq(unique(raw$candidate_id[j]), "unknown-owner")
        eq(unique(raw$candidate_row[j]), 99L)
        stopifnot(!99L %in% before$sweep_parameter_map$candidate_row,
                  !"unknown-owner" %in% before$sweep_parameter_map$label)
      } else if (mode == "row") {
        raw$candidate_row[j] <- 1L
        eq(unique(raw$candidate_row[j]), 1L)
      } else {
        raw$sweep_id[j] <- "wrong-sweep"
        eq(unique(raw$sweep_id[j]), "wrong-sweep")
      }
      variant <- bad
      attr(variant, table) <- raw
      check(paste(switch(mode, swap = "65.20", unknown = "65.22", "65.32"),
                  table, mode, sep = "/"), {
        reader <- if (table == "sweep_returns") ledgr_sweep_returns else ledgr_sweep_trades
        refuses(variant[1, ], "ledgr_invalid_args")
        refuses(reader(variant, ids[1]), "ledgr_invalid_args")
        refuses(ledgr_sweep_save(variant, s, "bad"), "ledgr_invalid_args")
        eq(read(), before)
      })
    }
  }
  for (table in c("sweep_returns", "sweep_trades")) check(paste0("65.29/", table), {
    index <- if (table == "sweep_returns") "pulse_index" else "trade_seq"
    sql <- paste("UPDATE", table, "SET candidate_row = ? WHERE sweep_id = 'part' AND", index, "= 1")
    eq(DBI::dbExecute(con, sql, params = list(2L)), 1)
    changed <- read()
    expected <- before[[table]]
    j <- expected$sweep_id == "part" & expected[[index]] == 1L
    eq(sum(j), 1L)
    expected$candidate_row[j] <- 2L
    expected <- expected[order(expected$sweep_id, expected$candidate_row, expected[[index]]), ]
    rownames(expected) <- NULL
    eq(changed[[table]], expected)
    eq(raw_part("sweep_parameter_map")$label, ids)
    eq(raw_part("sweep_candidates")$candidate_id, ids[1])
    refuses(ledgr_sweep_open(s, "part"), "ledgr_sweep_schema_incompatible")
    eq(DBI::dbExecute(con, sql, params = list(1L)), 1)
    eq(read(), before)
  })
  check("65.25", {
    eq(DBI::dbExecute(con, "DELETE FROM sweep_returns WHERE sweep_id = 'part' AND pulse_index = 3"), 1)
    actual <- DBI::dbGetQuery(con, "SELECT * FROM sweep_returns WHERE sweep_id = 'part' ORDER BY pulse_index")
    expected <- part_ret[part_ret$pulse_index != 3L, ]
    rownames(expected) <- NULL
    eq(actual, expected)
    eq(range(actual$pulse_index), c(1L, 6L))
    eq(range(actual$ts_utc), range(part_ret$ts_utc))
    refuses(ledgr_sweep_open(s, "part"), "ledgr_sweep_schema_incompatible", "corrupt_evidence",
            "consecutive pulse indexes")
  })
}))

check("65.53", local({
  fixture("CSCV ranks an always-best candidate above the median in every held-out partition")
  s <- ledgr_snapshot_from_df(constant_bars(list(A = c(100, 100, 103, 105, 99, 108, 104, 110, 109))))
  on.exit(ledgr_snapshot_close(s))
  ex <- experiment(s, function(ctx, params) {
    if (ctx$ts_utc >= "2020-01-07") c(A = 0) else c(A = params$q)
  })
  sw <- ledgr_sweep(ex, data.frame(q = 1:3), retain = ledgr_sweep_retention("completed", "closed"))
  eq(sw$n_trades, rep(1L, 3))
  panel <- ledgr_sweep_returns_panel(sw)
  eq(dim(panel$matrix), c(8L, 3L))
  eq(panel$candidate_ids, sw$candidate_id)
  actual <- ledgr_pbo(sw, S = 4L)
  nonempty(actual$cases)
  eq(nrow(actual$cases), 6L)
  eq(actual, ledgr_pbo(panel, S = 4L))
}))

for (name in c("wide populations are explicit and long histories keep their achieved bounds",
               ownership, "a stop with zero or one valuation preserves exactly its recorded prefix",
               "inherited histories require proved omissions and save only selected owners",
               "closed trade retention is minimal opt-in evidence and reopens without reconstructing fills",
               "trade pools disclose exclusions and a saved subset cannot carry another owner's win",
               "closed trade counts require exactly one of each sequence number")) {
  check(paste("65.58", name), fixture(name))
}
finish()
