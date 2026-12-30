# Usage: Rscript --vanilla pin_direct_1_stored.R <current-lib> <checkout> <records> <fresh-out>
# Read saved tables only. No workload execution, private calls or store writes.
a <- commandArgs(TRUE)
stopifnot(length(a) == 4L, !dir.exists(a[[4L]]),
  startsWith(a[[4L]], "E:/ledgr-tmp/pin-port-all/prep20/review-1/"))
.libPaths(c(normalizePath(a[[1L]], winslash = "/"), .libPaths()))
stopifnot(startsWith(readLines(file.path(a[[1L]], "SOURCE_COMMIT.txt"))[[1L]], "40343f75"))
root <- a[[2L]]; records <- a[[3L]]; out <- a[[4L]]
dir.create(out, recursive = TRUE)
here <- file.path(root, "dev/audit/ws3_ws9/parity")
for (e in parse(file.path(root, "dev/bench/v0_2_3_output_freeze/lib.R")))
  if (is.call(e) && identical(e[[1L]], as.name("<-")) && is.symbol(e[[2L]]) &&
      as.character(e[[2L]]) %in% c("a0_fmt_atomic", "a0_str", "a0_flat", "a0_fmt_col",
        "a0_exclusions", "a0_path_tokens", "a0_detokenize", "a0_canon", "a0_run_keys")) eval(e)
redact <- function(x) gsub("[A-Za-z]:[/\\\\]+[Uu]sers[/\\\\]+[^/\\\\ ;:\"']+", "<home>", x, perl = TRUE)
write <- function(d, name) {
  for (n in names(d)) if (is.character(d[[n]])) d[[n]] <- redact(d[[n]])
  write.csv(d, file.path(out, name), row.names = FALSE, na = "<missing>")
}
om <- read.csv("E:/ledgr-tmp/pin-port-all/prep13/inventory-complete/omissions.csv", colClasses = "character")
# The earlier 4,997 excludes the two final restart paths (20 equity rows).
for (k in c("K1", "K2")) for (w in c("s5_restart_opening", "s5_restart_plain"))
  om <- rbind(om, data.frame(kind = k, case = paste0(w, "/run"), table = "equity_curve",
    column = if (k == "K1") "realized_pnl" else "unrealized_pnl", recorded_values = "10", standing = "restart P&L still unread"))
inputs <- om[om$kind == "K1", ]
inputs$column <- "equity"; inputs$kind <- "K3_input"
om <- rbind(om, inputs, transform(inputs, kind = "K4_input"))
caps <- c("reconciliation-prep5-part1-1798561307121", "reconciliation-prep5-part3-1798563051272",
  "reconciliation-prep5-part1-public-probes-1798561610592", "reconciliation-prep5-part1-sweeps-1798561482412",
  "reconciliation-prep5-unseeded-replay-1798562673263", "attention6-final-2/capture", "prep15/fact-endpoints")
cache <- new.env(parent = emptyenv())
sources <- list()
# The port normally discards its stores. Two preparation-6 sessions retained
# committed runs. Bind them to the final capture by the full shared equity
# and ledger columns. A version string alone cannot identify the build.
read_session <- function(db, run) {
  con <- DBI::dbConnect(duckdb::duckdb(shared_home = FALSE), dbdir = db, read_only = TRUE)
  on.exit(DBI::dbDisconnect(con, shutdown = TRUE))
  for (t in c("ledger_events", "equity_curve")) {
    saved <- run[[t]]
    raw <- DBI::dbReadTable(con, t)
    raw <- raw[raw$run_id %in% saved$run_id, ]
    cols <- if (t == "ledger_events") names(saved) else c("run_id", "ts_utc", "equity", "cash", "positions_value")
    canon <- function(d) a0_canon(d[cols], t, a0_run_keys[[t]])
    stopifnot(nrow(raw) > 0L, identical(canon(raw), canon(saved)))
  }
  run$equity_curve <- raw
  if (basename(db) == "failures.duckdb") {
    failure <- DBI::dbGetQuery(con, "SELECT * FROM run_diagnostics WHERE run_id = 'a0-failures-bad'")
    signal <- run$run_conditions
    stopifnot(nrow(failure) == 1L, nrow(signal) == 1L, identical(signal$run_id, failure$run_id),
      identical(signal$class, paste(failure$condition_class[[1L]], collapse = "/")),
      identical(signal$message, a0_fmt_atomic(failure$message)))
    run$run_diagnostics <- failure
  }
  run
}
# The direct comparison below always reads the two actual P&L cells. For
# attribution only, reuse the existing Cut 44 witnesses from the same
# current capture. Neither P&L endpoint is an input to that calculation.
pin_rules <- new.env(parent = globalenv())
for (e in parse(file.path(here, "pin_exact_replay.R"))) {
  if (is.call(e) && identical(e[[1L]], as.name("<-")) && is.symbol(e[[2L]]) &&
      as.character(e[[2L]]) %in% c("audit_refuse","num","norm","same","checked_match","numeric_frame","metrics","replay"))
    eval(e, pin_rules)
}
pnl <- list()
get_current <- function(w) {
  if (exists(w, cache, inherits = FALSE)) return(cache[[w]])
  files <- file.path("E:/ledgr-tmp/pin-port-all", caps, paste0(w, "_tables.rds"))
  files <- files[file.exists(files)]
  v <- if (length(files)) readRDS(tail(files, 1L))$now else NULL
  src <- if (length(files)) sub("E:/ledgr-tmp/pin-port-all/", "", tail(files, 1L), fixed = TRUE) else "no saved current table"
  if (w %in% c("s2_cost_chain", "failures")) {
    session <- if (w == "failures") "session_14ff8296f22a2/stores_14ff8a344ae" else
      "session_7f7472884e6c/stores_7f7415554c90"
    db <- file.path(session, paste0(w, ".duckdb"))
    v$run <- read_session(file.path("E:/ledgr-tmp/pin-port-all", db), v$run)
    src <- paste(src, db, sep = " + ")
    if (w == "s2_cost_chain") {
      earlier <- read_session("E:/ledgr-tmp/pin-port-all/session_e25866f27eff/stores_e25860bb7f51/s2_cost_chain.duckdb", v$run)
      stopifnot(identical(canonical(earlier$equity_curve, "equity_curve"), canonical(v$run$equity_curve, "equity_curve")))
      cap <- readRDS(tail(files, 1L))
      pnl <<- lapply(c(TRUE, FALSE), function(rule) {
        d <- pin_rules$replay(cap$now$run, cap$bars[[1L]], w, rule, "s2-s2_cost_chain", FALSE)$equity_curve
        stopifnot(!anyDuplicated(d[c("run_id","ts_utc")]))
        d
      })
    }
  }
  if (w %in% c("s5_restart_opening", "s5_restart_plain")) {
    v <- readRDS(file.path("E:/ledgr-tmp/pin-port-all/prep13/restart", paste0(w, "_current.rds")))
    # These stores were made by the preparation-13 compared-build adapter.
    db <- file.path("E:/ledgr-tmp/pin-port-all/prep13/restart", paste0(w, ".duckdb"))
    con <- DBI::dbConnect(duckdb::duckdb(shared_home = FALSE), dbdir = db, read_only = TRUE)
    eq <- DBI::dbReadTable(con, "equity_curve")
    DBI::dbDisconnect(con, shutdown = TRUE)
    # Refuse a stale store before reading the previously omitted P&L.
    old <- a0_canon(v$run$equity_curve, "equity_curve", a0_run_keys$equity_curve)
    stopifnot(nrow(eq) == nrow(old))
    j <- match(paste(old$run_id, old$ts_utc), paste(eq$run_id, format(eq$ts_utc, "%Y-%m-%dT%H:%M:%SZ", tz = "UTC")))
    stopifnot(!anyNA(j), !anyDuplicated(j), all(eq$equity[j] == as.numeric(old$equity)))
    v$run$equity_curve <- a0_canon(eq, "equity_curve", a0_run_keys$equity_curve)
    src <- paste0("prep13/restart/", w, "_current.rds; equity_curve from matching read-only .duckdb")
  }
  sources[[length(sources) + 1L]] <<- data.frame(workload = w, source = src)
  cache[[w]] <- v; v
}
keys <- c(a0_run_keys, list(fills = c("run_id", "event_seq", "action"),
  trades = c("run_id", "event_seq", "action"), metrics = c("run_id", "metric")))
canonical <- function(d, t) {
  if (!is.data.frame(d)) return(NULL)
  if (is.null(attr(d, "a0_types"))) d <- a0_canon(d, t, keys[[t]])
  d
}
key <- function(d, t) {
  if (is.null(d)) return(character())
  k <- keys[[t]]; stopifnot(length(k) > 0L, all(k %in% names(d)))
  z <- do.call(paste, c(d[k], list(sep = ";")))
  if (anyDuplicated(z)) stop("Duplicated stored-table key")
  z
}
schema <- rows <- digests <- counts <- list()
proof_all <- read.csv("E:/ledgr-tmp/pin-port-all/prep17/replay/exact_rows.csv", colClasses = "character")
emit <- function() {
  if (length(rows)) write(do.call(rbind, rows), "keyed_values.csv")
  if (length(schema)) write(do.call(rbind, schema), "table_field_inventory.csv")
  if (length(counts)) write(do.call(rbind, counts), "scope_counts.csv")
  if (length(digests)) write(do.call(rbind, digests), "recorded_digests.csv")
  if (length(sources)) write(do.call(rbind, sources), "current_sources.csv")
}
for (i in seq_len(nrow(om))) {
  q <- om[i, ]; w <- sub("/.*", "", q$case); p <- substring(q$case, nchar(w) + 2L); t <- q$table
  x <- readRDS(file.path(records, "gate", paste0(w, ".rds")))[[p]][[t]]
  y <- get_current(w)[[p]][[t]]
  x <- canonical(x, t); y <- canonical(y, t)
  if (q$kind %in% paste0("K", 96:108)) {
    x <- x[x$run_id == "a0-failures-bad" & x$diagnostic_seq == "1", , drop = FALSE]
    if (!is.null(y)) y <- y[y$run_id == "a0-failures-bad" & y$diagnostic_seq == "1", , drop = FALSE]
  }
  stopifnot(is.data.frame(x), nrow(x) == as.integer(q$recorded_values))
  digests[[length(digests) + 1L]] <- data.frame(kind = q$kind, workload = w, path = p, table = t,
    source = "original recorded outcome; no pin rerun", sha256 = digest::digest(x, algo = "sha256"))
  cs <- if (nzchar(q$column)) q$column else union(names(x), names(y))
  kx <- key(x, t); ky <- key(y, t); kk <- union(kx, ky)
  counts[[length(counts) + 1L]] <- data.frame(kind = q$kind, workload = w, path = p, table = t,
    recorded_rows = nrow(x), current_rows = if (is.null(y)) NA_integer_ else nrow(y))
  for (c in cs) {
    tx <- if (c %in% names(x)) attr(x, "a0_types")[[match(c, names(x))]] else NA_character_
    ty <- if (c %in% names(y)) attr(y, "a0_types")[[match(c, names(y))]] else NA_character_
    schema[[length(schema) + 1L]] <- data.frame(kind = q$kind, workload = w, path = p, table = t,
      field = c, key_fields = paste(keys[[t]], collapse = ";"), recorded_type = tx, current_type = ty,
      recorded_rows = nrow(x), current_rows = if (is.null(y)) NA_integer_ else nrow(y))
    if (!length(kk)) next
    ix <- match(kk, kx); iy <- match(kk, ky)
    vx <- if (c %in% names(x)) x[[c]][ix] else rep(NA_character_, length(kk))
    vy <- if (c %in% names(y)) y[[c]][iy] else rep(NA_character_, length(kk))
    missing <- is.na(ix) | is.na(iy) | !c %in% names(x) | !c %in% names(y)
    eq <- (is.na(vx) & is.na(vy)) | (!is.na(vx) & !is.na(vy) & vx == vy)
    # Canonical numeric strings are round-trip doubles. Compare their values,
    # retaining storage types and literal endpoints separately in the evidence.
    if (tx %in% c("numeric", "integer") && ty %in% c("numeric", "integer")) {
      nx <- suppressWarnings(as.numeric(vx)); ny <- suppressWarnings(as.numeric(vy))
      stopifnot(!any(is.na(nx) & !is.na(vx) & !vx %in% c("NA", "NaN")),
        !any(is.na(ny) & !is.na(vy) & !vy %in% c("NA", "NaN")))
      eq <- (is.na(nx) & is.na(ny)) | (!is.na(nx) & !is.na(ny) & nx == ny)
    }
    state <- ifelse(missing, "unavailable evidence", ifelse(eq, "independently established agreement", "possible behavioural difference"))
    state[!missing & is.na(vx) & is.na(vy)] <- "both missing"
    reason <- ifelse(is.na(iy), "current table or key not retained", ifelse(!c %in% names(y), "current endpoint has no such field", ""))
    reason[is.na(ix) | !c %in% names(x)] <- "pin table or field not recorded"
    owner <- rep("", length(kk))
    if (w == "s2_cost_chain" && q$kind %in% c("K1","K2")) {
      witnesses <- lapply(pnl, function(tab) {
        j <- pin_rules$checked_match(kk, paste(tab$run_id, tab$ts_utc, sep = ";"), "P&L rule")
        a0_fmt_atomic(tab[[c]][j])
      })
      supported <- which(state == "possible behavioural difference" &
        vx == witnesses[[1L]] & vy == witnesses[[2L]])
      state[supported] <- "attributed difference"
      owner[supported] <- "Cut 44 / LDG-3346 and LDG-3347, tickets.yml:13041, pin_exact_replay.R:180"
      write(data.frame(key = kk, field = c, recorded_rule = witnesses[[1L]], current_rule = witnesses[[2L]]),
        paste0(w, "_", c, "_rules.csv"))
    }
    # Existing exact comparisons already attribute these same recorded equity
    # inputs. Reuse their keyed endpoints, never infer an owner by magnitude.
    if (q$kind %in% c("K3_input", "K4_input")) {
      proof <- proof_all
      proof <- proof[proof$table == t & proof$column == c & proof$workload == w & proof$path == p, ]
      for (j in which(state == "possible behavioural difference")) {
        wanted <- paste0("run_id=", x$run_id[ix[j]], ";ts_utc=", x$ts_utc[ix[j]])
        hit <- proof[proof$key == wanted & proof$recorded == vx[j] & proof$current == vy[j], ]
        if (nrow(hit) == 1L && hit$exact == "TRUE" && hit$target_verified == "TRUE") {
          state[j] <- "attributed difference"
          owner[j] <- "Cut 44 / LDG-3346 and LDG-3347; inst/design/ledgr_v0_2_3_spec_packet/tickets.yml:13041; existing exact keyed equity replay"
        }
      }
    }
    rows[[length(rows) + 1L]] <- data.frame(kind = q$kind, workload = w, path = p, table = t, key = kk,
      field = c, recorded = vx, current = vy, recorded_type = tx, current_type = ty,
      both_missing = !missing & is.na(vx) & is.na(vy), state, owner, reason)
    if (any(state == "possible behavioural difference")) {
      emit(); stop("possible behavioural difference: keyed_values.csv; stopped before next comparison")
    }
  }
}
emit()
z <- do.call(rbind, rows)
write(as.data.frame(table(z$kind, z$workload, z$state)), "state_counts.csv")
cat("Keyed cells", nrow(z), "\n"); print(table(z$state))
