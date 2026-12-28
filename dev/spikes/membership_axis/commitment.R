# Membership RFC, representation prototype: a stored commitment to the member
# list the strategy was shown, compared with the list SQL resolves.
#
# Usage: Rscript --vanilla dev/spikes/membership_axis/commitment.R <ledgr library> <out dir> [extra library]
#
# <ledgr library> is an installed build with SOURCE_COMMIT.txt beside the
# package folder; [extra library] goes first on the search path (a pinned
# DuckDB). Writes commitment_<build>_duckdb<version>.csv, long. Nothing in the
# product changes: the commitment lives in temporary tables on the store's
# connection, and the comparison reads the product's own axis query
# (ledgr_diagnostic_axis_cte). Disposable stores in tempdir(), serial, seconds.
#
# Two layouts and two digest definitions are exercised on the same runs:
#   P     one digest per pulse header (a column on run_diagnostic_pulses)
#   E     one row per membership epoch (first header pulse, digest); the
#         response's boundary binding is not reproduced here, its own probe is
#         in response/
#   list  the response's axis digest: SHA-256 over a tag and the ordered,
#         length-prefixed member IDs
#   sum   SHA-256 over a tag and four position-weighted sums of the
#         members' hashes: binds members and order, needs no ordered
#         aggregation in SQL

a <- commandArgs(trailingOnly = TRUE)
stopifnot(length(a) >= 2L)
lib <- normalizePath(a[[1L]], winslash = "/"); out_dir <- a[[2L]]
stopifnot(dir.exists(out_dir))
if (length(a) >= 3L) .libPaths(c(normalizePath(a[[3L]], winslash = "/"), .libPaths()))
suppressPackageStartupMessages(library(ledgr, lib.loc = lib))
build <- substr(trimws(readLines(file.path(lib, "SOURCE_COMMIT.txt"), warn = FALSE)[[1L]]), 1L, 8L)
session_collation <- Sys.getlocale("LC_COLLATE")
internal <- function(name) get(name, envir = asNamespace("ledgr"))
sha <- function(text) digest::digest(charToRaw(enc2utf8(text)), algo = "sha256", serialize = FALSE)
tag <- "ledgr:membership-axis:1"

# --- the two digest definitions, each whole ------------------------------------
# list: SHA-256(tag, LF, then for each member in the order shown its UTF-8
# byte length in decimal, a colon and its UTF-8 bytes). paste0() of
# zero-length vectors and ":" is ":", so the empty list is spelled out.
list_digest <- function(ids) {
  ids <- enc2utf8(as.character(ids))
  sha(paste0(tag, "\n", if (length(ids) == 0L) "" else paste0(nchar(ids, type = "bytes"), ":", ids, collapse = "")))
}
# sum: take the first twenty hex digits of SHA-256(UTF-8 bytes of an ID) as
# four 20-bit numbers. For j = 1..4, S_j is the sum over members k = 1..n,
# in the order shown, of k times the j-th number of member k (0 for no
# member). The digest is SHA-256(tag, LF, S_1 "." S_2 "." S_3 "." S_4), sums
# in plain decimal. The sums are exact in R doubles up to 130,000 members.
limb_start <- c(1L, 6L, 11L, 16L)
limb_table <- function(ids) {
  hex <- vapply(as.character(ids), sha, "")
  matrix(strtoi(substring(rep(hex, each = 4L), limb_start, limb_start + 4L), 16L), ncol = 4L, byrow = TRUE)
}
sum_digest <- function(ids) {
  # Doubles, not integers: position times a 20-bit number passes 2^31 from
  # member 2,049 on.
  sums <- if (length(ids) == 0L) numeric(4L) else colSums(as.numeric(seq_along(ids)) * limb_table(ids))
  sha(paste0(tag, "\n", paste(sprintf("%.0f", sums), collapse = ".")))
}
quoted_tag <- sprintf("'%s' || chr(10)", tag)
sql_list <- function(id, ordinal) sprintf(
  "sha256(%s || COALESCE(string_agg(CAST(strlen(%s) AS VARCHAR) || ':' || %s, '' ORDER BY %s ASC), ''))", quoted_tag, id, id, ordinal)
sql_limbs <- function(id) paste(sprintf("CAST(('0x' || substr(sha256(%s), %d, 5)) AS BIGINT) AS l%d", id, limb_start, 1:4), collapse = ", ")
sql_sum <- function(ordinal, limb = "l") sprintf("sha256(%s || concat_ws('.', %s))", quoted_tag,
  paste(sprintf("CAST(COALESCE(SUM(%s * %s%d), 0) AS VARCHAR)", ordinal, limb, 1:4), collapse = ", "))

out <- list()
note <- function(case, collation, setting, layout, measure, value) {
  out[[length(out) + 1L]] <<- data.frame(case = case, collation = collation, setting = setting, layout = layout,
    measure = measure, value = paste(value, collapse = " "), stringsAsFactors = FALSE)
}
attempt <- function(expr) tryCatch(expr, error = function(e) paste("REFUSED:", class(e)[[1L]]))

# --- 1. test vectors: R and SQL agree, whatever the settings ------------------
vectors <- list(empty = character(), one = "AAA", two = c("AAA", "BBB"), reversed = c("BBB", "AAA"),
  split_a = c("AB", "C"), split_b = c("A", "BC"), colon = c("1:A", "B"), mixed_case = c("b", "A"),
  non_ascii = c("\u00c4\u20ac", "Z"), response = c("A:", "\u00e9"), thousand = sprintf("I%04d", 1:1000),
  five_thousand = sprintf("J%05d", 1:5000))
scratch <- DBI::dbConnect(duckdb::duckdb())
long <- do.call(rbind, lapply(names(vectors), function(n) {
  data.frame(name = rep(n, length(vectors[[n]])), ordinal = seq_along(vectors[[n]]), id = enc2utf8(vectors[[n]]), stringsAsFactors = FALSE)
}))
duckdb::duckdb_register(scratch, "v", long)
for (setting in c("", "default_order='DESC'", "default_collation='nocase'")) {
  if (nzchar(setting)) DBI::dbExecute(scratch, paste("SET", setting))
  select <- function(where) paste0("SELECT ", sql_list("id", "ordinal"), " AS list, ", sql_sum("ordinal"),
    " AS sum FROM (SELECT name, ordinal, id, ", sql_limbs("id"), " FROM v) x ", where)
  got <- rbind(DBI::dbGetQuery(scratch, sub("^SELECT ", "SELECT name, ", select("GROUP BY name"))),
    cbind(name = "empty", DBI::dbGetQuery(scratch, select("WHERE FALSE"))))
  for (n in names(vectors)) for (kind in c("list", "sum")) {
    r <- if (kind == "list") list_digest(vectors[[n]]) else sum_digest(vectors[[n]])
    if (!nzchar(setting)) note("vector", "", "", kind, paste0(n, ": digest"), r)
    note("vector", "", setting, kind, paste0(n, ": SQL equals R"), identical(got[[kind]][got$name == n], r))
  }
  if (nzchar(setting)) DBI::dbExecute(scratch, paste("RESET", sub("=.*", "", setting)))
}
for (kind in c("list", "sum")) {
  d <- if (kind == "list") list_digest else sum_digest
  note("vector", "", "", kind, "order is bound", d(vectors$two) != d(vectors$reversed))
  note("vector", "", "", kind, "boundaries are bound", d(vectors$split_a) != d(vectors$split_b))
}
note("vector", "", "", "list", "equals the response's axis hash for [A:, e-acute] and for no member",
  identical(list_digest(vectors$response), "6a95280c28d84fc8ea6584e915506e675ff8dcb9ba2814bd75eac196ab7e23ea") &&
    identical(list_digest(character()), "9a1efa23634224562d127a4111ca02381e43b950ce56cb56911cd045ee986bd2"))
# A statement whose own result is empty must still carry the refusal.
guard <- function(bad, form) {
  chk <- sprintf("WITH chk AS (SELECT %d AS n) ", bad)
  sql <- if (form == "filter") paste0(chk, "SELECT id FROM v WHERE FALSE AND (SELECT CASE WHEN n > 0 THEN error('axis') ELSE 0 END FROM chk) = 0") else
    paste0(chk, "SELECT id FROM v WHERE FALSE UNION ALL SELECT CASE WHEN n > 0 THEN error('axis') END FROM chk WHERE n > 0")
  tryCatch(paste("returns", nrow(DBI::dbGetQuery(scratch, sql)), "rows"), error = function(e) "raises")
}
note("vector", "", "", "", "empty result, differing evidence, guard inside the filter", guard(3L, "filter"))
note("vector", "", "", "", "empty result, differing evidence, guard as its own branch", guard(3L, "branch"))
note("vector", "", "", "", "empty result, equal evidence, guard as its own branch", guard(0L, "branch"))
DBI::dbDisconnect(scratch, shutdown = TRUE)

# --- 2. product runs ----------------------------------------------------------
inputs <- function(ids) ledgr_sim_pit_inputs(ids, from = "2024-01-02", to = "2024-01-19", seed = 7L, cases = character())
plain <- inputs(c("AAA", "BBB", "CCC", "DDD"))
cased <- inputs(c("B1", "a2", "CCC", "DDD"))
t0 <- as.POSIXct("2023-12-01", tz = "UTC"); later <- as.POSIXct("2023-12-15", tz = "UTC")
mid <- as.POSIXct("2024-01-10", tz = "UTC")
sets <- function(members, set_id, source, effective = t0, knowledge = t0) {
  data.frame(instrument_id = members, effective_from = effective, knowledge_time = knowledge,
    source = source, set_id = set_id, stringsAsFactors = FALSE)
}
fixtures <- list(
  equal_width_conflict = list(pit = plain, rows = rbind(sets("AAA", "set_a", "one"), sets("BBB", "Set_B", "two"))),
  equivalent_sets = list(pit = plain, rows = rbind(sets(c("AAA", "BBB"), "set_a", "one"), sets(c("AAA", "BBB"), "Set_B", "two"))),
  no_tie_control = list(pit = plain, rows = rbind(sets("AAA", "set_a", "one"), sets("BBB", "Set_B", "two", knowledge = later))),
  two_epochs = list(pit = plain, rows = rbind(sets(c("AAA", "BBB"), "s1", "one"),
    sets(c("BBB", "CCC"), "s2", "one", effective = mid, knowledge = mid))),
  mixed_case_order = list(pit = cased, rows = sets(c("B1", "a2"), "s1", "one"))
)
flat <- function(ctx, params) {
  target <- ctx$flat()
  cat("AXIS", gsub(" ", "T", as.character(ctx$ts_utc)), names(target), "\n")
  target
}

# The comparison a cut would fold into the validation and every reconstructing
# read: the digest of the list SQL resolves for each header, against the
# committed one. The sum digest joins the per-instrument numbers by axis
# position, an integer, never by an identifier.
compare <- function(con, meta, relation, layout, kind, header_ts = NULL) {
  cte <- internal("ledgr_diagnostic_axis_cte")(con, meta, relation, header_ts = header_ts)
  join <- if (layout == "P") "LEFT JOIN temp.ws3_commit_p c ON c.ts_utc = h.ts_utc" else
    "ASOF LEFT JOIN temp.ws3_commit_e c ON h.ts_utc >= c.ts_utc"
  dg <- if (kind == "list") paste0("dg AS (SELECT ep, ", sql_list("instrument_id", "ordinal"), " AS digest FROM dict GROUP BY ep)") else
    paste0("al AS (SELECT axis_pos, ", sql_limbs("instrument_id"), " FROM ax), ",
      "dg AS (SELECT d.ep, ", sql_sum("d.ordinal", "a.l"), " AS digest FROM dict d JOIN al a ON a.axis_pos = d.axis_pos GROUP BY d.ep)")
  none <- sprintf("'%s'", if (kind == "list") list_digest(character()) else sum_digest(character()))
  DBI::dbGetQuery(con, paste0("WITH ", cte, ", ", dg, " ",
    "SELECT COUNT(*) AS headers, COUNT(*) FILTER (WHERE c.", kind, "_digest IS NULL) AS uncommitted, ",
    "COUNT(*) FILTER (WHERE c.", kind, "_digest IS DISTINCT FROM COALESCE(d.digest, ", none, ")) AS differ ",
    "FROM hx h ", join, " LEFT JOIN dg d ON d.ep IS NOT DISTINCT FROM h.ep"))
}
# Supporting observation: is the instrument rank the axis query sorts by
# still byte order? One row per instrument.
rank_rule <- function(con, meta, relation) {
  cte <- internal("ledgr_diagnostic_axis_cte")(con, meta, relation)
  DBI::dbGetQuery(con, paste0("WITH ", cte, " SELECT COUNT(*) AS bad FROM (SELECT encode(instrument_id) AS b, ",
    "LAG(encode(instrument_id)) OVER (ORDER BY irank ASC) AS prior FROM ax) x WHERE prior >= b"))$bad
}
resolved <- function(con, meta, relation) {
  cte <- internal("ledgr_diagnostic_axis_cte")(con, meta, relation)
  rows <- DBI::dbGetQuery(con, paste0("WITH ", cte, " SELECT h.ts_utc, COALESCE(string_agg(d.instrument_id, '+' ORDER BY d.ordinal ASC), '') AS axis ",
    "FROM hx h LEFT JOIN dict d ON d.ep IS NOT DISTINCT FROM h.ep GROUP BY h.ts_utc ORDER BY h.ts_utc ASC"))
  rows$axis
}
runs <- function(x) { r <- rle(x); paste(sprintf("%dx %s", r$lengths, r$values), collapse = ", ") }
verdict <- function(x) sprintf("%d headers, %d uncommitted, %d differ", x$headers, x$uncommitted, x$differ)

observe <- function(name, collation, universe = "members") {
  Sys.setlocale("LC_COLLATE", collation)
  on.exit(Sys.setlocale("LC_COLLATE", session_collation), add = TRUE)
  case <- if (universe == "members") name else paste0(name, ", fixed universe")
  say <- function(setting, layout, measure, value) note(case, collation, setting, layout, measure, value)
  pit <- fixtures[[name]]$pit
  facts <- ledgr_facts(
    ledgr_facts_sessions(pit$sessions, venue_id = "DEMO_VENUE", knowledge = "evidenced", timezone = "UTC"),
    ledgr_facts_membership_snapshots(fixtures[[name]]$rows, universe_id = "U", complete = TRUE))
  path <- tempfile(fileext = ".duckdb")
  snapshot <- ledgr_snapshot_from_df(pit$bars, instruments_df = pit$instruments, db_path = path, snapshot_id = "axis", facts = facts)
  on.exit(try(ledgr_snapshot_close(snapshot), silent = TRUE), add = TRUE)
  experiment <- ledgr_experiment(snapshot, flat, opening = ledgr_opening(cash = 1e6), cost_model = ledgr_cost_zero(),
    universe = if (universe == "members") ledgr_universe_members("U") else NULL)
  lines <- utils::capture.output(bt <- attempt(ledgr_run(experiment, run_id = "flat")))
  if (is.character(bt)) return(say("", "", "run", bt))
  close(bt)
  shown <- strsplit(trimws(sub("^AXIS ", "", grep("^AXIS ", lines, value = TRUE))), " ", fixed = TRUE)
  ts <- as.POSIXct(sub("Z$", "", vapply(shown, `[[`, "", 1L)), tz = "UTC", tryFormats = c("%Y-%m-%dT%H:%M:%S", "%Y-%m-%d"))
  shown <- lapply(shown, `[`, -1L)
  say("", "", "strategy was shown", runs(vapply(shown, paste, "", collapse = "+")))

  # The prototype writer: digests recomputed only when the list changes; an
  # epoch starts where it changes.
  change <- c(TRUE, !mapply(identical, shown[-1L], shown[-length(shown)]))
  rows <- data.frame(ts_utc = ts, epoch_start = change,
    list_digest = vapply(shown[change], list_digest, "")[cumsum(change)],
    sum_digest = vapply(shown[change], sum_digest, "")[cumsum(change)], stringsAsFactors = FALSE)
  con <- internal("ledgr_snapshot_connection")(snapshot)$con
  meta <- internal("ledgr_diagnostic_run_axis")(con, "flat")
  axis <- internal("ledgr_diagnostic_register")(con, "ws3_axis_", meta$axis)
  on.exit(axis$release(), add = TRUE)
  header_ts <- DBI::dbGetQuery(con, internal("ledgr_sql")(con,
    "SELECT ts_utc FROM {run}run_diagnostic_pulses WHERE run_id = 'flat' ORDER BY ts_utc ASC"))$ts_utc
  stopifnot(all(as.numeric(header_ts) %in% as.numeric(ts)))
  write <- function() {
    duckdb::duckdb_register(con, "ws3_commit_rows", rows)
    DBI::dbExecute(con, "CREATE OR REPLACE TEMP TABLE ws3_commit_p AS SELECT ts_utc, list_digest, sum_digest FROM ws3_commit_rows")
    DBI::dbExecute(con, "CREATE OR REPLACE TEMP TABLE ws3_commit_e AS SELECT ts_utc, list_digest, sum_digest FROM ws3_commit_rows WHERE epoch_start")
    duckdb::duckdb_unregister(con, "ws3_commit_rows")
  }
  write()
  all_four <- function(setting, label = "comparison", header_ts = NULL) {
    for (layout in c("P", "E")) for (kind in c("list", "sum")) {
      say(setting, paste(layout, kind), label, attempt(verdict(compare(con, meta, axis$relation, layout, kind, header_ts))))
    }
  }
  say("", "", "headers", length(header_ts))
  say("", "E", "epoch rows", sum(change))
  say("", "", "SQL resolves", attempt(runs(resolved(con, meta, axis$relation))))
  all_four("")
  say("", "", "instrument rank: instruments out of byte order", attempt(rank_rule(con, meta, axis$relation)))
  all_four("", "comparison, point read of the last header", header_ts[[length(header_ts)]])

  # Another connection changes an instance setting; the store is then read.
  for (setting in c("default_collation='nocase'", "default_order='DESC'")) {
    caller <- DBI::dbConnect(con@driver)
    DBI::dbExecute(caller, paste("SET", setting))
    say(setting, "", "SQL resolves", attempt(runs(resolved(con, meta, axis$relation))))
    all_four(setting)
    say(setting, "", "instrument rank: instruments out of byte order", attempt(rank_rule(con, meta, axis$relation)))
    DBI::dbExecute(caller, paste("RESET", sub("=.*", "", setting)))
    DBI::dbDisconnect(caller)
  }

  # Damage to the commitment itself.
  if (name == "two_epochs" && collation == "C") {
    damage <- function(label, layout, sql) {
      write()
      DBI::dbExecute(con, sql)
      for (kind in c("list", "sum")) {
        say(paste("damage:", label), paste(layout, kind), "comparison", attempt(verdict(compare(con, meta, axis$relation, layout, kind))))
      }
    }
    last <- "(SELECT MAX(ts_utc) FROM temp.ws3_commit_p)"
    first <- function(col) sprintf("(SELECT %s FROM temp.ws3_commit_p ORDER BY ts_utc ASC LIMIT 1)", col)
    damage("last header takes the first header's digest", "P", paste("UPDATE temp.ws3_commit_p SET list_digest =", first("list_digest"),
      ", sum_digest =", first("sum_digest"), "WHERE ts_utc =", last))
    damage("one header's digest removed", "P", paste("UPDATE temp.ws3_commit_p SET list_digest = NULL, sum_digest = NULL WHERE ts_utc =", last))
    damage("second epoch row deleted", "E", "DELETE FROM temp.ws3_commit_e WHERE ts_utc > (SELECT MIN(ts_utc) FROM temp.ws3_commit_e)")
    damage("every epoch row deleted", "E", "DELETE FROM temp.ws3_commit_e")
    damage("second epoch row moved one pulse later", "E", paste("UPDATE temp.ws3_commit_e SET ts_utc =",
      "(SELECT MIN(ts_utc) FROM temp.ws3_commit_p WHERE ts_utc > (SELECT MAX(ts_utc) FROM temp.ws3_commit_e))",
      "WHERE ts_utc = (SELECT MAX(ts_utc) FROM temp.ws3_commit_e)"))
    damage("second epoch row moved one pulse earlier", "E", paste("UPDATE temp.ws3_commit_e SET ts_utc =",
      "(SELECT MAX(ts_utc) FROM temp.ws3_commit_p WHERE ts_utc < (SELECT MAX(ts_utc) FROM temp.ws3_commit_e))",
      "WHERE ts_utc = (SELECT MAX(ts_utc) FROM temp.ws3_commit_e)"))
    damage("digests of another list", "P", sprintf("UPDATE temp.ws3_commit_p SET list_digest = '%s', sum_digest = '%s'",
      list_digest(c("AAA", "DDD")), sum_digest(c("AAA", "DDD"))))
  }
  invisible(NULL)
}

loud <- function(expr) tryCatch(expr, error = function(e) cat("FAILED:", conditionMessage(e), "\n"))
for (name in names(fixtures)) for (collation in unique(c("C", session_collation))) {
  loud(observe(name, collation))
  cat(name, collation, "\n")
}
loud(observe("no_tie_control", "C", universe = "fixed"))

result <- do.call(rbind, out)
result$build <- build
result$duckdb <- as.character(utils::packageVersion("duckdb"))
file <- file.path(out_dir, sprintf("commitment_%s_duckdb%s.csv", build, result$duckdb[[1L]]))
utils::write.csv(result, file, row.names = FALSE, fileEncoding = "UTF-8")

# The gut demonstration: the defect's own case, in one line each.
gut <- result[result$case == "equal_width_conflict" & result$collation != "C" & result$setting == "", ]
cat("\nEqual-width tie, session collation, release build", build, "\n")
for (i in seq_len(nrow(gut))) cat(sprintf("  %-48s %-7s %s\n", gut$measure[[i]], gut$layout[[i]], gut$value[[i]]))
bad <- result[result$case == "vector" & result$value == "FALSE", ]
cat("Test vectors that disagree between R and SQL:", nrow(bad), "\n")
cat("Wrote", file, "\n")
