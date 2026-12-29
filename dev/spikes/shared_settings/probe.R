# Investigation B probe: do settings a caller makes on a shared DuckDB
# instance change what ledgr returns, stores or refuses?
#
# Usage: Rscript --vanilla dev/spikes/shared_settings/probe.R <ledgr library> <out dir> [<library to put first>]
#
# The optional third argument is a library holding another duckdb release
# (see dev/audit/ws3_ws9/tools/install_duckdb_pin.R); it is put ahead of the
# host library. Writes, with <tag> = <ledgr build>_duckdb<version>:
#   mechanism_<tag>.csv  which SQL forms answer the same under each setting
#                        (scratch tables, no ledgr code)
#   surfaces_<tag>.csv   public ledgr results under each setting, against
#                        the same call with no setting
# One process, serial, disposable stores in tempdir(), about a minute.
#
# The caller is an independent DBI connection to the same database file. It
# sets one thing, ledgr is exercised, the setting is read back (ledgr must
# not have changed it) and reset.

a <- commandArgs(trailingOnly = TRUE)
stopifnot(length(a) >= 2L)
extra <- a[-(1:2)]
pin <- "pin" %in% extra
extra <- setdiff(extra, "pin")
if (length(extra)) .libPaths(c(normalizePath(extra[[1L]], winslash = "/"), .libPaths()))
lib <- normalizePath(a[[1L]], winslash = "/"); out_dir <- a[[2L]]
stopifnot(dir.exists(out_dir))
suppressPackageStartupMessages(library(ledgr, lib.loc = lib))
build <- substr(trimws(readLines(file.path(lib, "SOURCE_COMMIT.txt"), warn = FALSE)[[1L]]), 1L, 8L)
tag <- sprintf("%s_duckdb%s%s", build, as.character(utils::packageVersion("duckdb")), if (pin) "_pinned" else "")
# `pin` is the positive control for one candidate repair. It changes no
# installed code: a trace hook on the package's one connection opener sets
# three SESSION-scoped values on every connection ledgr opens. Without `pin`
# the probe shows the product as installed.
if (pin) suppressMessages(trace("ledgr_open_duckdb_with_retry", where = asNamespace("ledgr"), print = FALSE,
  exit = quote({
    opened_now <- returnValue()
    for (statement in c("SET SESSION default_order = 'ASC'", "SET SESSION default_null_order = 'NULLS_LAST'",
      "SET SESSION default_collation = ''")) DBI::dbExecute(opened_now$con, statement)
  })))
attempt <- function(expr) tryCatch(expr, error = function(e) paste("REFUSED:", class(e)[[1L]]))
key <- function(x) if (is.character(x) && length(x) == 1L && startsWith(x, "REFUSED")) x else
  substr(digest::digest(x, algo = "sha256"), 1L, 12L)
settings <- c(
  "default_order = 'DESC'", "default_null_order = 'NULLS_FIRST'", "default_collation = 'nocase'",
  "integer_division = true", "ieee_floating_point_ops = false", "TimeZone = 'Asia/Tokyo'",
  "preserve_insertion_order = false", "threads = 1")
name_of <- function(setting) trimws(sub("=.*", "", setting))

# ---------------------------------------------------------------------------
# Part 1. Mechanisms, on a scratch table.
# ---------------------------------------------------------------------------
scratch <- DBI::dbConnect(duckdb::duckdb(), dbdir = ":memory:")
DBI::dbExecute(scratch, "CREATE TABLE t (id VARCHAR, ts TIMESTAMP, v DOUBLE)")
DBI::dbExecute(scratch, paste("INSERT INTO t VALUES ('Alpha', TIMESTAMP '2024-01-02', 1), ('alpha', TIMESTAMP '2024-01-03', 2),",
  "('BETA', TIMESTAMP '2024-01-04', 3), ('beta', NULL, 4), ('\u00c4ra', TIMESTAMP '2024-01-05', 5), (NULL, TIMESTAMP '2024-01-06', 0)"))
forms <- c(
  "order, bare"                 = "SELECT id FROM t ORDER BY id",
  "order, ASC NULLS LAST"       = "SELECT id FROM t ORDER BY id ASC NULLS LAST",
  "order, binary collation"     = "SELECT id FROM t ORDER BY id COLLATE \"binary\" ASC NULLS LAST",
  "order, encoded bytes"        = "SELECT id FROM t ORDER BY encode(id) ASC NULLS LAST",
  "time order, bare"            = "SELECT v FROM t ORDER BY ts",
  "time order, ASC NULLS LAST"  = "SELECT v FROM t ORDER BY ts ASC NULLS LAST",
  "equality, bare"              = "SELECT count(*) AS n FROM t WHERE id = 'Alpha'",
  "equality, binary collation"  = "SELECT count(*) AS n FROM t WHERE id COLLATE \"binary\" = 'Alpha'",
  "equality, encoded bytes"     = "SELECT count(*) AS n FROM t WHERE encode(id) = encode('Alpha')",
  "IN list, bare"               = "SELECT count(*) AS n FROM t WHERE id IN ('Alpha', 'BETA')",
  "join, bare"                  = "SELECT count(*) AS n FROM t a JOIN t b ON a.id = b.id",
  "join, encoded bytes"         = "SELECT count(*) AS n FROM t a JOIN t b ON encode(a.id) = encode(b.id)",
  "group, bare"                 = "SELECT count(*) AS n FROM (SELECT id FROM t GROUP BY id) g",
  "group, encoded bytes"        = "SELECT count(*) AS n FROM (SELECT encode(id) AS k FROM t GROUP BY k) g",
  "distinct, bare"              = "SELECT count(DISTINCT id) AS n FROM t",
  "partition, bare"             = "SELECT sum(r) AS n FROM (SELECT row_number() OVER (PARTITION BY id ORDER BY ts ASC NULLS LAST) AS r FROM t) w",
  "window order, bare"          = "SELECT string_agg(r::VARCHAR, '' ORDER BY v ASC) AS n FROM (SELECT v, row_number() OVER (ORDER BY id) AS r FROM t) w",
  "window order, encoded bytes" = "SELECT string_agg(r::VARCHAR, '' ORDER BY v ASC) AS n FROM (SELECT v, row_number() OVER (ORDER BY encode(id) ASC NULLS LAST) AS r FROM t) w",
  "min of text, bare"           = "SELECT min(id) AS n FROM t",
  "range on text, bare"         = "SELECT count(*) AS n FROM t WHERE id >= 'B'",
  "ordered aggregate, bare"     = "SELECT string_agg(id, ',' ORDER BY id) AS n FROM t",
  "integer division"            = "SELECT 7 / 2 AS n",
  "division by zero"            = "SELECT (1.0::DOUBLE / 0.0::DOUBLE)::VARCHAR AS n",
  "timestamp as text"           = "SELECT ts::VARCHAR AS n FROM t ORDER BY v ASC LIMIT 1",
  "epoch of timestamp"          = "SELECT epoch(ts) AS n FROM t ORDER BY v ASC LIMIT 1"
)
answer <- function(sql) attempt(paste(unlist(DBI::dbGetQuery(scratch, sql)), collapse = "|"))
baseline <- vapply(forms, answer, "")
mechanism <- data.frame(form = names(forms), setting = "none", answer = unname(baseline), same_as_none = TRUE,
  stringsAsFactors = FALSE)
for (setting in settings) {
  applied <- attempt(DBI::dbExecute(scratch, paste("SET", setting)))
  now <- if (is.character(applied)) rep(applied, length(forms)) else vapply(forms, answer, "")
  mechanism <- rbind(mechanism, data.frame(form = names(forms), setting = setting, answer = unname(now),
    same_as_none = unname(now == baseline), stringsAsFactors = FALSE))
  attempt(DBI::dbExecute(scratch, paste("RESET", name_of(setting))))
}
DBI::dbDisconnect(scratch, shutdown = TRUE)
utils::write.csv(mechanism, file.path(out_dir, sprintf("mechanism_%s.csv", tag)), row.names = FALSE, fileEncoding = "UTF-8")

# ---------------------------------------------------------------------------
# Part 2. Public ledgr surfaces on a shared instance.
# ---------------------------------------------------------------------------
ids <- c("Alpha", "alpha", "BETA", "beta", "\u00c4ra")
pit <- attempt(ledgr_sim_pit_inputs(ids, from = "2024-01-02", to = "2024-01-19", seed = 7L, cases = character()))
if (is.character(pit)) {
  ids <- ids[1:4]
  pit <- ledgr_sim_pit_inputs(ids, from = "2024-01-02", to = "2024-01-19", seed = 7L, cases = character())
}
days <- sort(unique(pit$bars$ts_utc))
members <- data.frame(instrument_id = ids, effective_from = as.POSIXct("2023-12-01", tz = "UTC"),
  knowledge_time = as.POSIXct("2023-12-01", tz = "UTC"), source = "one", stringsAsFactors = FALSE)
facts <- ledgr_facts(
  ledgr_facts_sessions(pit$sessions, venue_id = "DEMO_VENUE", knowledge = "evidenced", timezone = "UTC"),
  ledgr_facts_membership_snapshots(members, universe_id = "U", complete = TRUE))
path <- tempfile(fileext = ".duckdb")
snapshot <- ledgr_snapshot_from_df(pit$bars, instruments_df = pit$instruments, db_path = path, snapshot_id = "shared", facts = facts)
trade <- function(ctx, params) {
  target <- ctx$flat()
  target[c(1L, length(target))] <- c(1, 2)
  target
}
flat <- function(ctx, params) ctx$flat()
make <- function(strategy, universe = NULL, cash = 1e6) ledgr_experiment(snapshot, strategy,
  opening = ledgr_opening(cash = cash), cost_model = ledgr_cost_zero(), universe = universe)
economics <- function(bt) {
  drop_id <- function(x) { x <- as.data.frame(x); x[setdiff(names(x), c("run_id", "event_id"))] }
  list(equity = drop_id(ledgr_results(bt, "equity")), fills = drop_id(ledgr_results(bt, "fills")))
}
book <- ledgr_run(make(trade), run_id = "Alpha")
other <- ledgr_run(make(trade, cash = 2e6), run_id = "alpha")
held <- ledgr_run(make(flat, universe = ledgr_universe_members("U")), run_id = "members")
close(other)
counter <- 0L
surfaces <- function() {
  counter <<- counter + 1L
  decisions <- function(bt) {
    d <- as.data.frame(ledgr_results(bt, "diagnostics"))
    d <- d[d$stage == "decision", ]
    d[order(d$diagnostic_seq), c("ts_utc", "instrument_id", "price", "target")]
  }
  list(
    "default universe order" = attempt(paste(make(trade)$universe, collapse = " ")),
    "new run: equity and fills" = attempt({
      bt <- ledgr_run(make(trade), run_id = paste0("fresh_", counter)); on.exit(close(bt), add = TRUE); economics(bt)
    }),
    "existing run: equity" = attempt(as.data.frame(ledgr_results(book, "equity"))),
    "existing run: returns" = attempt(as.data.frame(ledgr_results(book, "returns"))),
    "existing run: fills" = attempt(as.data.frame(ledgr_results(book, "fills"))),
    "existing run: ledger" = attempt(as.data.frame(ledgr_results(book, "ledger"))),
    "existing run: decisions, fixed universe" = attempt(decisions(book)),
    "existing run: printed summary" = attempt(utils::capture.output(print(summary(book)))),
    "membership run: decisions" = attempt(decisions(held)),
    "open run Alpha by id: its opening cash" = attempt({
      bt <- ledgr_run_open(snapshot, "Alpha"); on.exit(close(bt), add = TRUE)
      as.data.frame(ledgr_results(bt, "equity"))$equity[[1L]]
    }),
    "open run alpha by id: its opening cash" = attempt({
      bt <- ledgr_run_open(snapshot, "alpha"); on.exit(close(bt), add = TRUE)
      as.data.frame(ledgr_results(bt, "equity"))$equity[[1L]]
    }),
    "run list: ids in returned order" = attempt({
      runs <- as.data.frame(ledgr_run_list(snapshot)); paste(runs$run_id[!startsWith(runs$run_id, "fresh_")], collapse = " ")
    }),
    "run list: numeric columns of Alpha" = attempt({
      runs <- as.data.frame(ledgr_run_list(snapshot)); row <- runs[runs$run_id == "Alpha", , drop = FALSE]
      row[vapply(row, is.numeric, NA)]
    }),
    "forced snapshot verification" = attempt({
      again <- ledgr_snapshot_open(path, verify = TRUE)
      substr(ledgr_snapshot_info(again)$snapshot_hash, 1L, 12L)
    }),
    "run info for Alpha" = attempt({
      info <- ledgr_run_info(snapshot, "Alpha"); paste(info$run_id, info$status, substr(info$config_hash, 1L, 8L))
    }),
    "resolved members" = attempt({
      rows <- ledgr_facts_resolve(snapshot, "membership", "U", at = days[[1L]])$rows
      paste(rows$instrument_id[rows$member %in% TRUE], collapse = " ")
    }),
    "snapshot hash reported" = attempt(substr(ledgr_snapshot_info(snapshot)$snapshot_hash, 1L, 12L))
  )
}
show <- function(x) if (is.character(x) && length(x) == 1L) x else key(x)
caller <- DBI::dbConnect(duckdb::duckdb(), dbdir = path)
none <- surfaces()
rows <- list(data.frame(surface = names(none), setting = "none", observed = vapply(none, show, ""), same_as_none = TRUE,
  setting_after = "", stringsAsFactors = FALSE))
for (setting in settings) {
  applied <- attempt(DBI::dbExecute(caller, paste("SET", setting)))
  if (is.character(applied)) {
    rows[[length(rows) + 1L]] <- data.frame(surface = "(setting not accepted by this duckdb)", setting = setting,
      observed = applied, same_as_none = NA, setting_after = "", stringsAsFactors = FALSE)
    next
  }
  now <- surfaces()
  after <- attempt(as.character(DBI::dbGetQuery(caller, sprintf("SELECT current_setting('%s') AS s", name_of(setting)))$s))
  rows[[length(rows) + 1L]] <- data.frame(surface = names(now), setting = setting, observed = vapply(now, show, ""),
    same_as_none = vapply(names(now), function(n) identical(show(now[[n]]), show(none[[n]])) ||
      (n == "new run: equity and fills" && identical(key(now[[n]]), key(none[[n]]))), NA),
    setting_after = after, stringsAsFactors = FALSE)
  DBI::dbExecute(caller, paste("RESET", name_of(setting)))
}
restored <- surfaces()
rows[[length(rows) + 1L]] <- data.frame(surface = names(restored), setting = "none, after every reset",
  observed = vapply(restored, show, ""), same_as_none = vapply(names(restored), function(n)
    identical(show(restored[[n]]), show(none[[n]])), NA), setting_after = "", stringsAsFactors = FALSE)
DBI::dbDisconnect(caller)
close(book); close(held); ledgr_snapshot_close(snapshot)
result <- do.call(rbind, rows)
result$ledgr <- build; result$duckdb <- as.character(utils::packageVersion("duckdb"))
utils::write.csv(result, file.path(out_dir, sprintf("surfaces_%s.csv", tag)), row.names = FALSE, fileEncoding = "UTF-8")
changed <- result[result$same_as_none %in% FALSE, c("setting", "surface", "observed")]
cat(tag, ":", nrow(changed), "surface observations differ from the unset baseline\n")
print(changed, row.names = FALSE, right = FALSE)
