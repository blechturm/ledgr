args <- commandArgs(trailingOnly = TRUE)
stopifnot(length(args) %in% c(2L, 3L), Sys.getenv("LEDGR_INTERNAL_DEBUG") == "1")
if (length(args) == 3L) stopifnot(args[[3L]] == "gut")
.libPaths(c(args[[1L]], .libPaths()))
suppressPackageStartupMessages(library(ledgr))
stopifnot(normalizePath(find.package("ledgr")) ==
  normalizePath(file.path(args[[1L]], "ledgr")))
library(DBI)

observe <- function(case, value) {
  evidence[[length(evidence) + 1L]] <<- data.frame(case, value = paste(value, collapse = " | "))
}
evidence <- list()
internal <- function(name) getFromNamespace(name, "ledgr")
digest_bytes <- function(x) digest::digest(charToRaw(enc2utf8(x)), "sha256", serialize = FALSE)
frame <- function(x) {
  x <- enc2utf8(x)
  if (length(x) == 0L) return(character())
  paste0(nchar(x, type = "bytes"), ":", x)
}
axis_tag <- "ledgr:membership-axis:1\n"
epoch_tag <- "ledgr:membership-epoch:1\n"
axis_hash <- function(ids) digest_bytes(paste0(axis_tag, paste0(frame(ids), collapse = "")))
epoch_hash <- function(run, first, next_first, axis) {
  digest_bytes(paste0(epoch_tag, frame(run), frame(first), frame(next_first), axis))
}
seconds <- function(time) sprintf("%.0f", as.numeric(time))
stamp <- function(x) as.POSIXct(x, format = "%Y-%m-%dT%H:%M:%SZ", tz = "UTC")
as_hex <- function(x) paste(format(x), collapse = "")
attempt <- function(expr) tryCatch(expr, error = function(e) class(e)[[1L]])

pit <- ledgr_sim_pit_inputs(c("AAA", "BBB", "CCC"), from = "2024-01-02",
  to = "2024-01-19", seed = 7L, cases = character())
days <- sort(unique(pit$bars$ts_utc))
early <- as.POSIXct("2023-12-01", tz = "UTC")
set <- function(ids, id, effective = early, knowledge = effective) {
  data.frame(instrument_id = ids, set_id = id, source = id,
    effective_from = effective, knowledge_time = knowledge)
}
session <- ledgr_facts_sessions(pit$sessions, venue_id = "DEMO_VENUE",
  knowledge = "evidenced", timezone = "UTC")
membership <- function(rows, complete = TRUE) {
  ledgr_facts_membership_snapshots(rows, universe_id = "U", complete = complete)
}
members_at <- function(facts) {
  rows <- ledgr_facts_resolve(ledgr_facts(session, facts), "membership", "U", at = days[[1L]])$rows
  paste(sort(rows$instrument_id[rows$member %in% TRUE], method = "radix"), collapse = "+")
}
orders <- function(case, lhs, rhs, complete_left, complete_right) {
  adjudicate <- function(delay_left, delay_right) {
    members_at(membership(rbind(set(lhs, "set_a", knowledge = early + delay_left),
      set(rhs, "Set_B", knowledge = early + delay_right)),
      rep(c(complete_left, complete_right), c(length(lhs), length(rhs)))))
  }
  observe(case, c(adjudicate(0, 1), adjudicate(1, 0)))
}

# Same ordered input and framing in R and DuckDB, with explicit ordinals.
sql_frame <- function(x) sprintf("octet_length(encode(%1$s))::VARCHAR || ':' || %1$s", x)
quote_str <- function(con, x) as.character(dbQuoteString(con, x))
digest_sql <- function(con, payload) paste0("sha256(", quote_str(con, axis_tag), " || ", payload, ")")
vectors <- function(con) {
  for (ids in list(character(), c("A", "BC"), c("AB", "C"),
                   c("A:", "\u00e9"), c("\u00e9", "A:"))) {
    dbWriteTable(con, "vector_input", data.frame(instrument_id = ids, ordinal = seq_along(ids)),
      temporary = TRUE, overwrite = TRUE)
    sql <- paste0("SELECT ", digest_sql(con, paste0("COALESCE(string_agg(",
      sql_frame("instrument_id"), ", '' ORDER BY ordinal ASC NULLS LAST), '')")),
      " AS digest FROM vector_input")
    duck <- dbGetQuery(con, sql)$digest
    r <- axis_hash(ids)
    stopifnot(identical(duck, r))
    bytes <- paste0(axis_tag, paste0(frame(ids), collapse = ""))
    observe("axis_vector", c(as_hex(charToRaw(bytes)), r))
  }
  axis <- axis_hash(c("A:", "\u00e9"))
  raw <- charToRaw(paste0(epoch_tag, frame("r"), frame("0"), frame("END"), axis))
  r <- epoch_hash("r", "0", "END", axis)
  sql <- paste0("SELECT lower(hex(from_hex(sha256(", quote_str(con, rawToChar(raw)),
    ")))) AS digest")
  stopifnot(identical(r, dbGetQuery(con, sql)$digest))
  observe("epoch_vector", c(as_hex(raw), r))
}

# Stand-in for the three-column format. For the main fixture every invocation
# has a header. The table is private to the disposable store.
write_epochs <- function(con, run_id, seen) {
  change <- c(TRUE, !vapply(seq_len(length(seen) - 1L), function(i) {
    identical(seen[[i]]$members, seen[[i + 1L]]$members)
  }, logical(1)))
  starts <- seen[change]
  first <- as.POSIXct(vapply(starts, function(x) as.numeric(x$time), 0.0),
    origin = "1970-01-01", tz = "UTC")
  last <- c(seconds(first)[-1L], "END")
  axis <- vapply(starts, function(x) axis_hash(x$members), "")
  hashes <- vapply(seq_along(first), function(i) {
    epoch_hash(run_id, seconds(first[[i]]), last[[i]], axis[[i]])
  }, "")
  batch <- internal("ledgr_diagnostic_register")(con, "response_write_", data.frame(
    run_id = run_id, first_ts_utc = first, digest_hex = hashes
  ))
  on.exit(batch$release(), add = TRUE)
  dbExecute(con, paste("INSERT INTO run_diagnostic_membership_epochs",
    "SELECT run_id, first_ts_utc, from_hex(digest_hex) FROM", batch$relation))
}

# Use the installed hold query itself. Its hx/dict are also the proof inputs.
# The ordinal perturbation affects only the decoder statement in this probe.
proof <- function(con, run_id, instrument = NULL, point = NULL, flip = FALSE,
                  gut = FALSE, with_holds = TRUE, flip_extra = FALSE, check_suffix = FALSE,
                  work = FALSE) {
  meta <- internal("ledgr_diagnostic_run_axis")(con, run_id)
  axis <- internal("ledgr_diagnostic_register")(con, "response_axis_", meta$axis)
  on.exit(axis$release(), add = TRUE)
  cte <- if (with_holds) {
    internal("ledgr_diagnostic_holds_cte")(con, meta, axis$relation, instrument, point)
  } else {
    internal("ledgr_diagnostic_axis_cte")(con, meta, axis$relation, point)
  }
  if (flip) cte <- sub("PARTITION BY e.ep ORDER BY a.irank",
    "PARTITION BY e.ep ORDER BY a.irank DESC NULLS LAST", cte, fixed = TRUE)
  if (flip_extra) cte <- sub("PARTITION BY h.ts_utc ORDER BY a.irank",
    "PARTITION BY h.ts_utc ORDER BY a.irank DESC NULLS LAST", cte, fixed = TRUE)
  run_sql <- quote_str(con, run_id)
  first <- "(epoch_us(e.first_ts_utc) // 1000000)::VARCHAR"
  next_first <- "COALESCE((epoch_us(e.next_ts) // 1000000)::VARCHAR, 'END')"
  row_hash <- paste0("from_hex(sha256(", quote_str(con, epoch_tag), " || ",
    sql_frame(run_sql), " || ", sql_frame(first), " || ", sql_frame(next_first), " || ",
    "COALESCE(d.axis_digest, ", quote_str(con, axis_hash(character())), ")))")
  axis_digest <- digest_sql(con, paste0("string_agg(", sql_frame("instrument_id"),
    ", '' ORDER BY ordinal ASC NULLS LAST)"))
  sql <- paste0("WITH ", cte,
    ", actual AS (SELECT ep, ", axis_digest, " AS axis_digest FROM dict GROUP BY ep)",
    ", epochs AS (SELECT first_ts_utc, digest, ",
    "LEAD(first_ts_utc) OVER (ORDER BY first_ts_utc ASC NULLS LAST) AS next_ts ",
    "FROM run_diagnostic_membership_epochs WHERE encode(run_id) = encode(", run_sql, "))",
    ", pairs AS (SELECT DISTINCT h.ep, e.first_ts_utc, e.next_ts, e.digest ",
    "FROM hx h ASOF LEFT JOIN epochs e ON h.ts_utc >= e.first_ts_utc)",
    ", compared AS (SELECT e.first_ts_utc, e.digest, ", row_hash, " AS expected FROM pairs e ",
    "LEFT JOIN actual d ON e.ep = d.ep)",
    if (check_suffix) paste0(", suffix AS (SELECT encode(instrument_id) AS id, ",
      "lag(encode(instrument_id)) OVER (PARTITION BY ts_utc ORDER BY ordinal ASC NULLS LAST) AS prior FROM extras)") else "",
    " SELECT (SELECT count(*) FROM compared ",
    "WHERE first_ts_utc IS NULL OR digest IS DISTINCT FROM expected)",
    if (check_suffix) " + (SELECT count(*) FROM suffix WHERE prior >= id)" else "",
    " AS bad",
    if (with_holds) paste0(", (SELECT string_agg(instrument_id, '+' ",
      "ORDER BY diagnostic_seq ASC NULLS LAST) FROM holds) AS holds") else "",
    if (work) paste0(", (SELECT count(*) FROM hx) AS headers, ",
      "(SELECT count(*) FROM dict) AS dictionary_ids, ",
      "(SELECT count(*) FROM actual) AS dictionary_hashes, ",
      "(SELECT count(*) FROM pairs) AS epoch_pairs") else "")
  answer <- dbGetQuery(con, sql)
  if (answer$bad[[1L]] > 0L && !gut) return("ledgr_diagnostic_corrupt")
  if (work) return(vapply(answer[setdiff(names(answer), "bad")], as.character, ""))
  if (with_holds) return(if (is.na(answer$holds[[1L]])) "<empty>" else answer$holds[[1L]])
  "verified"
}

main <- function() {
  gut <- length(args) == 3L
  local_collation <- Sys.getlocale("LC_COLLATE")
  on.exit(Sys.setlocale("LC_COLLATE", local_collation), add = TRUE)
  stopifnot(Sys.setlocale("LC_COLLATE", "C") == "C")
  observe("build", c(as.character(packageVersion("ledgr")), as.character(packageVersion("duckdb")),
    paste(R.version$major, R.version$minor, sep = "."), local_collation))
  orders("complete_disagrees", "AAA", "BBB", TRUE, TRUE)
  orders("complete_partial_outside", "AAA", "BBB", TRUE, FALSE)
  orders("complete_partial_inside", c("AAA", "BBB"), "BBB", TRUE, FALSE)
  orders("complete_agrees", c("AAA", "BBB"), c("BBB", "AAA"), TRUE, TRUE)
  orders("partial_union", "AAA", "BBB", FALSE, FALSE)
  generated <- rbind(set("AAA", "set_a"), set("BBB", "Set_B"))
  generated$set_id <- NULL
  auto <- membership(generated)
  observe("generated_ids_tied_declarations", nrow(auto$headers))

  rows <- rbind(set("AAA", "set_a"), set("BBB", "Set_B"),
    set("BBB", "latest_b", days[[5L]]), set(c("AAA", "BBB"), "both", days[[9L]]),
    set("AAA", "latest_a", days[[12L]]))
  facts <- ledgr_facts(session, membership(rows))
  path <- tempfile(fileext = ".duckdb")
  snapshot <- ledgr_snapshot_from_df(pit$bars, instruments_df = pit$instruments,
    db_path = path, snapshot_id = "axis", facts = facts)
  seen <- list()
  strategy <- function(ctx, params) {
    targets <- ctx$flat()
    signalCondition(structure(list(time = ctx$ts_utc, members = ctx$members,
      ids = names(targets), prices = unname(ctx$close), targets = unname(targets)),
      class = c("response_axis", "condition")))
    targets
  }
  experiment <- function(source) ledgr_experiment(source, strategy,
    opening = ledgr_opening(cash = 1e6), cost_model = ledgr_cost_zero(),
    universe = ledgr_universe_members("U"))
  exp <- experiment(snapshot)
  run_id <- "axis-proof"
  record <- function(e) {
    seen[[length(seen) + 1L]] <<- list(time = stamp(e$time), members = e$members,
      ids = e$ids, prices = e$prices, targets = e$targets)
  }
  bt <- withCallingHandlers(ledgr_run(exp, run_id = run_id), response_axis = record)
  decision <- function(bt) {
    result <- as.data.frame(ledgr_results(bt, "diagnostics"))
    result <- result[result$stage == "decision" & nzchar(result$instrument_id), ]
    result[order(result$diagnostic_seq), ]
  }
  flat <- decision(bt)
  expected <- unlist(lapply(seen, `[[`, "ids"), use.names = FALSE)
  stopifnot(identical(flat$instrument_id, expected),
    identical(flat$target, unlist(lapply(seen, `[[`, "targets"), use.names = FALSE)),
    identical(as.numeric(flat$ts_utc), unlist(lapply(seen, function(x) rep(as.numeric(x$time), length(x$ids))))),
    identical(flat$price, unlist(lapply(seen, `[[`, "prices"), use.names = FALSE)))
  observe("producer_axis", expected)
  observe("baseline_public_axis", flat$instrument_id)
  observe("snapshot_hash", ledgr_snapshot_info(snapshot)$snapshot_hash)
  point <- seen[[1L]]$time
  later_point <- seen[[9L]]$time
  original <- seen
  other_locale <- suppressWarnings(Sys.setlocale("LC_COLLATE", "English_United States.1252"))
  if (nzchar(other_locale)) {
    seen <- list()
    other <- withCallingHandlers(ledgr_run(exp, run_id = "locale"), response_axis = record)
    observe("english_producer_and_public_first",
      c(other_locale, seen[[1L]]$members, decision(other)$instrument_id[[1L]]))
    available <- ledgr_results(bt, "availability")
    observe("english_change_on_c_run", c(decision(bt)$instrument_id[[1L]],
      available$instrument_id[available$ts_utc == point],
      attempt(nrow(ledgr_run_explain(bt, "AAA", point)))))
    close(other)
  }
  close(bt)
  stopifnot(Sys.setlocale("LC_COLLATE", "C") == "C")
  held_strategy <- function(ctx, params) {
    targets <- ctx$hold()
    signalCondition(structure(list(time = ctx$ts_utc, members = ctx$members,
      ids = names(targets), prices = unname(ctx$close), targets = unname(targets)),
      class = c("response_axis", "condition")))
    targets
  }
  held_exp <- ledgr_experiment(snapshot, held_strategy,
    opening = ledgr_opening(1e6, positions = c(BBB = 1, CCC = 1),
      cost_basis = c(BBB = 10, CCC = 10)),
    cost_model = ledgr_cost_zero(), universe = ledgr_universe_members("U"))
  seen <- list()
  held_bt <- withCallingHandlers(ledgr_run(held_exp, run_id = "held"), response_axis = record)
  held_seen <- seen
  observe("held_producer_first", held_seen[[1L]]$ids)
  close(held_bt)
  seen <- original
  ledgr_snapshot_close(snapshot)

  con <- dbConnect(duckdb::duckdb(), dbdir = path)
  on.exit(if (dbIsValid(con)) dbDisconnect(con), add = TRUE)
  driver <- internal("ledgr_diagnostic_run_axis")(con, run_id)
  stopifnot(identical(driver$universe_id, "U"))
  dbExecute(con, "UPDATE runs SET status = 'RUNNING' WHERE run_id = 'axis-proof'")
  recovery_snapshot <- ledgr_snapshot_open(path, verify = TRUE)
  seen <- list()
  recovered <- withCallingHandlers(ledgr_run(experiment(recovery_snapshot), run_id = run_id), response_axis = record)
  observe("installed_done_recovery", c(ledgr_run_info(recovery_snapshot, run_id)$status,
    length(seen), identical(decision(recovered), flat)))
  close(recovered)
  ledgr_snapshot_close(recovery_snapshot)
  seen <- original
  vectors(con)
  dbExecute(con, paste("CREATE TABLE run_diagnostic_membership_epochs",
    "(run_id VARCHAR, first_ts_utc TIMESTAMP, digest BLOB NOT NULL,",
    "CHECK(isfinite(first_ts_utc) AND epoch_us(first_ts_utc) % 1000000 = 0),",
    "CHECK(octet_length(digest) = 32), PRIMARY KEY(run_id, first_ts_utc))"))
  close_stamp <- function(t) format(t, "%Y-%m-%dT%H:%M:%SZ", tz = "UTC")
  publish <- function(setting) {
    if (!is.null(setting)) dbExecute(con, setting)
    on.exit(dbExecute(con, "RESET default_collation"), add = TRUE)
    tryCatch(dbWithTransaction(con, {
      write_epochs(con, run_id, seen)
      verdict <- proof(con, run_id, gut = gut, with_holds = FALSE)
      if (verdict != "verified") stop(structure(list(message = verdict), class = c(verdict, "error", "condition")))
      verdict
    }), error = function(e) class(e)[[1L]])
  }
  observe("publication_nocase", publish("SET default_collation = 'nocase'"))
  observe("rows_after_nocase", dbGetQuery(con, "SELECT count(*) AS n FROM run_diagnostic_membership_epochs")$n)
  dbExecute(con, "DELETE FROM run_diagnostic_membership_epochs")
  observe("publication_pinned", publish(NULL))
  epochs <- dbGetQuery(con, paste("SELECT first_ts_utc, lower(hex(digest)) AS digest_hex",
    "FROM run_diagnostic_membership_epochs ORDER BY first_ts_utc ASC"))
  for (i in seq_len(nrow(epochs))) observe("epoch_row", c(close_stamp(epochs$first_ts_utc[[i]]), epochs$digest_hex[[i]]))
  write_epochs(con, "held", held_seen)
  observe("held_baseline_point", proof(con, "held", point = point, check_suffix = TRUE))
  observe("suffix_reorder_member_digest_only", proof(con, "held", point = point, flip_extra = TRUE))
  observe("suffix_reorder_with_order_check", proof(con, "held", point = point,
    flip_extra = TRUE, check_suffix = TRUE))
  observe("baseline_proof_full", proof(con, run_id))
  observe("baseline_proof_point", proof(con, run_id, "AAA", point))
  observe("work_full_headers_ids_digests_pairs", proof(con, run_id, with_holds = FALSE, work = TRUE))
  observe("work_selective_headers_ids_digests_pairs", proof(con, run_id, "AAA", with_holds = FALSE, work = TRUE))
  observe("work_point_headers_ids_digests_pairs", proof(con, run_id, "AAA", point, with_holds = FALSE, work = TRUE))
  observe("decoder_only_reorder_point", proof(con, run_id, point = later_point, flip = TRUE, gut = gut))
  dbDisconnect(con)

  copy <- tempfile(fileext = ".duckdb")
  stopifnot(file.copy(path, copy))
  copy_snapshot <- ledgr_snapshot_open(copy, verify = TRUE)
  bt <- ledgr_run_open(copy_snapshot, run_id)
  con <- dbConnect(duckdb::duckdb(), dbdir = copy)
  observe("copy_public_point", nrow(ledgr_run_explain(bt, "AAA", point)))
  observe("copy_proof_full", proof(con, run_id))
  for (spec in list(c("collation", "nocase"), c("order", "DESC"))) {
    dbExecute(con, paste0("SET default_", spec[[1L]], " = '", spec[[2L]], "'"))
    observe(paste0(spec[[1L]], "_public_full"), attempt(decision(bt)$instrument_id))
    observe(paste0(spec[[1L]], "_public_selective"), attempt(nrow(ledgr_run_explain(bt, "AAA"))))
    observe(paste0(spec[[1L]], "_public_point"), attempt(nrow(ledgr_run_explain(bt, "AAA", point))))
    observe(paste0(spec[[1L]], "_proof_full"), proof(con, run_id, gut = gut))
    observe(paste0(spec[[1L]], "_proof_selective"), proof(con, run_id, "AAA", gut = gut))
    observe(paste0(spec[[1L]], "_proof_point"), proof(con, run_id, "AAA", point, gut = gut))
    dbExecute(con, paste0("RESET default_", spec[[1L]]))
  }
  damage <- function(case, sql, at) {
    dbBegin(con)
    on.exit(dbRollback(con), add = TRUE)
    dbExecute(con, sql)
    observe(case, c(proof(con, run_id, gut = gut), proof(con, run_id, "AAA", at, gut = gut)))
  }
  damage("damaged_digest", paste("UPDATE run_diagnostic_membership_epochs",
    "SET digest = from_hex(repeat('0',64)) WHERE run_id = 'axis-proof'",
    "AND first_ts_utc = (SELECT min(first_ts_utc) FROM run_diagnostic_membership_epochs)"),
    point)
  damage("deleted_middle_boundary", paste("DELETE FROM run_diagnostic_membership_epochs",
    "WHERE run_id = 'axis-proof' AND first_ts_utc =",
    quote_str(con, close_stamp(epochs$first_ts_utc[[2L]])), "::TIMESTAMP"), point)
  damage("moved_terminal_boundary", paste("UPDATE run_diagnostic_membership_epochs",
    "SET first_ts_utc = first_ts_utc + INTERVAL '1 second'",
    "WHERE run_id = 'axis-proof'",
    "AND first_ts_utc = (SELECT max(first_ts_utc) FROM run_diagnostic_membership_epochs)"), later_point)
  close(bt)
  ledgr_snapshot_close(copy_snapshot)
  dbDisconnect(con)
}

main()
write.csv(do.call(rbind, evidence), args[[2L]], row.names = FALSE, fileEncoding = "UTF-8")
