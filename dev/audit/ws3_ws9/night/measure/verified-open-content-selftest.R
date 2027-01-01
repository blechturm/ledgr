# Run sequentially, with one installed build per R process:
#   Rscript --vanilla <this script> build <library> <new directory> <schema>
#   Rscript --vanilla <this script> check <current library> <new directory> <baseline directory>
# The baseline directory contains public-134, public-137 and membership-134.
a <- commandArgs(TRUE)
stopifnot(length(a) == 4L, a[1L] %in% c("build", "check"), !file.exists(a[3L]))
lib <- normalizePath(a[2L], winslash = "/", mustWork = TRUE)
.libPaths(c(lib, .libPaths()))
suppressPackageStartupMessages(library(ledgr))
stopifnot(identical(normalizePath(dirname(find.package("ledgr")), winslash = "/"), lib))
out <- a[3L]
stopifnot(dir.create(out, recursive = TRUE))
out <- normalizePath(out, winslash = "/")
repo <- normalizePath(".", winslash = "/")
draft <- file.path(repo, "dev/audit/ws3_ws9/protocol_draft/ws9-verified-open-1")
rule <- new.env()
sys.source(file.path(draft, "workloads.R"), rule)

build_membership <- function(schema) {
  stopifnot(schema %in% c(134L, 137L))
  bars <- ledgr_sim_bars(2L, 4L, seed = 420L)
  effective <- as.POSIXct(sort(unique(as.Date(bars$ts_utc)))[1:2], tz = "UTC")
  members <- data.frame(instrument_id = sort(unique(bars$instrument_id)),
    effective_from = effective, knowledge_time = effective - 1, source = "synthetic")
  facts <- ledgr_facts(ledgr_facts_membership_snapshots(members, "U", complete = c(TRUE, FALSE)))
  id <- "membership"
  path <- file.path(out, paste0(id, ".duckdb"))
  s <- ledgr_snapshot_from_df(bars, facts = facts, db_path = path, snapshot_id = id,
    price_basis = "split_adjusted")
  root <- ledgr_snapshot_info(s)$snapshot_hash
  ledgr_snapshot_close(s)
  write.csv(data.frame(schema = schema, fixture = "sharadar", path = path, id = id,
    root = root, source = "synthetic", universe = "U"), file.path(out, "membership.csv"), row.names = FALSE)
}

if (a[1L] == "build") {
  build_membership(as.integer(a[4L]))
  quit(save = "no")
}
baseline <- normalizePath(a[4L], winslash = "/", mustWork = TRUE)
build_membership(137L)
read_registry <- function(path) read.csv(path, colClasses = c(universe = "character"))
members <- rbind(read_registry(file.path(baseline, "membership-134", "membership.csv")),
  read_registry(file.path(out, "membership.csv")))
public <- rbind(read_registry(file.path(baseline, "public-134", "inputs.csv")),
  read_registry(file.path(baseline, "public-137", "inputs.csv")))
fixture_digests <- function(rows) vapply(seq_len(nrow(rows)), function(i) {
  rule$verified_open_content(rows$path[i], rows$id[i], rows$root[i], fixture = rows$fixture[i])
}, "")
fails_with <- function(expr, expected) {
  actual <- tryCatch(force(expr), error = conditionMessage)
  if (!identical(actual, expected)) stop("Expected ", expected, "; got ", paste(actual, collapse = ", "))
}
failures <- character()
check <- function(name, expr) {
  result <- tryCatch({ force(expr); "PASS" }, error = function(e) paste("FAIL", conditionMessage(e)))
  cat(name, ": ", result, "\n", sep = "")
  if (result != "PASS") failures <<- c(failures, name)
}

check("generated_membership_v1_differs", {
  v1 <- vapply(1:2, function(i) rule$verified_open_content(members$path[i], members$id[i], members$root[i]), "")
  stopifnot(v1[1L] != v1[2L])
})
check("generated_membership_v2_agrees", {
  members$content_digest <- fixture_digests(members)
  stopifnot(members$content_digest[1L] == members$content_digest[2L])
  rule$verified_open_check_inputs(members, recompute = TRUE)
})

tamper <- function(name, sql) {
  rows <- members
  rows$path[2L] <- file.path(out, paste0(name, ".duckdb"))
  stopifnot(file.copy(members$path[2L], rows$path[2L]))
  con <- DBI::dbConnect(duckdb::duckdb(shared_home = FALSE), rows$path[2L])
  on.exit(DBI::dbDisconnect(con, shutdown = TRUE))
  stopifnot(as.numeric(DBI::dbExecute(con, sql)) == 1)
  rows
}
first_member <- " WHERE effective_from = (SELECT min(effective_from) FROM snapshot_membership)"
check("moved_member_refused", {
  moved <- tamper("moved", paste0("UPDATE snapshot_membership SET set_id = ",
    "(SELECT set_id FROM snapshot_membership_sets ORDER BY effective_from DESC LIMIT 1)", first_member))
  fails_with(rule$verified_open_check_inputs(moved, recompute = TRUE),
    "Verified-open content digest is stale: sharadar")
  moved$content_digest <- fixture_digests(moved)
  stopifnot(moved$content_digest[1L] != moved$content_digest[2L])
  fails_with(rule$verified_open_check_inputs(moved, recompute = TRUE),
    "Verified-open common content differs across arms: sharadar")
})
check("missing_set_refused", {
  rows <- tamper("missing", paste0("UPDATE snapshot_membership SET set_id = 'no-such-list'", first_member))
  fails_with(fixture_digests(rows), "Verified-open common content v2: missing membership set_id")
})
check("null_set_refused", {
  rows <- tamper("null", paste0("UPDATE snapshot_membership SET set_id = NULL", first_member))
  fails_with(fixture_digests(rows), "Verified-open common content v2: NULL membership set_id")
})
check("ambiguous_set_id_refused", {
  rows <- tamper("ambiguous", paste("INSERT INTO snapshot_membership_sets",
    "SELECT * REPLACE ('another-universe' AS universe_id) FROM snapshot_membership_sets",
    "ORDER BY effective_from LIMIT 1"))
  fails_with(fixture_digests(rows), "Verified-open common content v2: ambiguous membership set_id")
})
check("duplicate_set_content_refused", {
  rows <- tamper("duplicate-set", paste("INSERT INTO snapshot_membership_sets",
    "SELECT * REPLACE ('another-id' AS set_id) FROM snapshot_membership_sets",
    "ORDER BY effective_from LIMIT 1"))
  fails_with(fixture_digests(rows), "Verified-open common content v2: duplicate membership set content")
})
check("member_multiplicity_retained", {
  rows <- tamper("duplicate-member", paste0("INSERT INTO snapshot_membership ",
    "SELECT * REPLACE ('duplicate-member' AS fact_id) FROM snapshot_membership", first_member))
  digests <- fixture_digests(rows)
  stopifnot(digests[1L] != digests[2L])
})
for (fixture in c("tiny_bars", "tiny_facts", "large_facts")) {
  check(paste0(fixture, "_v1_unchanged"), {
    rows <- public[public$fixture == fixture, ]
    stopifnot(setequal(rows$schema, c(134L, 137L)), length(unique(rows$content_digest)) == 1L,
      identical(fixture_digests(rows), rows$content_digest))
  })
}

for (case in c("knowledge", "instrument", "window", "volume")) {
  check(paste0(case, "_stale_and_recomputed_refused"), {
    bars <- ledgr_sim_bars(2L, 64L, seed = 420L)
    if (case == "instrument") bars <- bars[bars$instrument_id == bars$instrument_id[1L], ]
    if (case == "window") bars$ts_utc <- bars$ts_utc + 7 * 86400
    if (case == "volume") bars$volume[1L] <- bars$volume[1L] + 1
    days_open <- unique(as.Date(bars$ts_utc)); days <- seq(min(days_open), max(days_open), by = "day")
    open <- days %in% days_open
    bars$ts_utc <- as.POSIXct(as.Date(bars$ts_utc), tz = "UTC") + 16 * 3600
    sessions <- data.frame(session_date = days, status = ifelse(open, "open", "closed"),
      session_open = ifelse(open, "09:30:00", NA_character_), session_close = ifelse(open, "16:00:00", NA_character_),
      knowledge_time = as.POSIXct(days, tz = "UTC") - 1)
    if (case == "knowledge") sessions$knowledge_time[1L] <- sessions$knowledge_time[1L] - 1
    path <- file.path(out, paste0(case, ".duckdb"))
    s <- ledgr_snapshot_from_df(bars, facts = ledgr_facts(ledgr_facts_sessions(sessions, venue_id = "CUT33", timezone = "UTC")),
      db_path = path, snapshot_id = "tiny_facts", price_basis = "split_adjusted")
    root <- ledgr_snapshot_info(s)$snapshot_hash; ledgr_snapshot_close(s)
    rows <- public[public$fixture == "tiny_facts", ]
    at <- rows$schema == 137L
    rows$path[at] <- path; rows$root[at] <- root
    registry <- file.path(out, paste0(case, ".csv"))
    issue <- function(rows) {
      write.csv(rows, registry, row.names = FALSE)
      rule$verified_open_issue_receipt(registry, draft, "comparison", file.path(out, "comparison"), repo)
    }
    fails_with(issue(rows), "Verified-open content digest is stale: tiny_facts")
    rows$content_digest[at] <- fixture_digests(rows[at, ])
    fails_with(issue(rows), "Verified-open common content differs across arms: tiny_facts")
  })
}
if (length(failures)) quit(save = "no", status = 1L)
write.csv(rbind(public[names(members)], members), file.path(out, "inputs.csv"), row.names = FALSE)
