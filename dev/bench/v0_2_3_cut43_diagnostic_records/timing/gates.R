# Cut 43 gates (LDG-3340, LDG-3210), frozen before the first slot.
# Protocol: dev/bench/timing/protocols/cut43-diagnostic-records-1.
#
# Reads one checker-valid window and its slot sidecars and applies the gates
# of Cut 43's decision (9). Absolute limits take the candidate arm's median;
# ratio limits take the candidate median over the base median of the same
# window. A gate window also needs the base A/A window: a ratio gate is
# judged only if that cell's A/A ratio lies within half the gate's margin of
# one (the screen). Any foreign R process in either window returns it.
# Exit 0: every gate passes (gate window) or the A/A is recorded. Exit 1: a
# gate is missed. Exit 4: host return. Exit 5: screen return. A refused
# record stops with an error. Nothing is retried, dropped or re-paired here.
#
# Usage: gates.R <attempt> <observations> [<A/A attempt> <A/A observations>]
#        gates.R --probe     (the decision logic on made-up records)
args <- commandArgs(TRUE)

main_run <- "run_sharadar_long_unscheduled"
run_cells <- c("run_sharadar_long", "run_sharadar_short", "run_dense", "sweep_sharadar_short", "sweep_dense", main_run)
read_cells <- c("read_full_unscheduled", "read_history_unscheduled", "read_point_unscheduled", "read_full_scheduled")
cells <- c(run_cells, read_cells)
pairs_n <- 8L
mib <- 2^20

# gate, cell, measure, kind (absolute on the candidate, or ratio to the base), limit.
gates <- data.frame(
  gate = c("validation before commit", "validation on a first read", "validation peak, unscheduled run",
    "validation peak, scheduled run", "later full table", "later history", "first full table", "first history",
    "later decision", "first decision"),
  cell = c(main_run, "read_full_unscheduled", "read_full_unscheduled", "read_full_scheduled", "read_full_unscheduled",
    "read_history_unscheduled", "read_full_unscheduled", "read_history_unscheduled", "read_point_unscheduled",
    "read_point_unscheduled"),
  measure = c("validation_s", "validation_s", "validation_peak_out_mib", "validation_peak_out_mib", "later_s", "later_s",
    "first", "first", "later_s", "first"),
  kind = c("absolute", "absolute", "absolute", "absolute", "ratio", "ratio", "ratio", "ratio", "absolute", "absolute"),
  limit = c(0.75, 0.75, 1536, 1536, 1.60, 1.05, 1.05, 1.05, 1.00, 2.00),
  stringsAsFactors = FALSE)

# One row per gate from the slots of a window (columns cell, pair, arm and
# the measures) and, for a gate window, the A/A window's slots.
cut43_report <- function(slots, aa_slots, aa) {
  arm_median <- function(x, cell, measure, arm) {
    v <- x[[measure]][x$cell == cell & x$arm == arm]
    if (length(v) != pairs_n || any(!is.finite(v)) || any(v <= 0)) {
      stop(sprintf("measure %s of cell %s is incomplete or invalid", measure, cell))
    }
    stats::median(v)
  }
  do.call(rbind, lapply(seq_len(nrow(gates)), function(i) {
    g <- gates[i, ]
    base <- arm_median(slots, g$cell, g$measure, "base")
    candidate <- arm_median(slots, g$cell, g$measure, "candidate")
    value <- if (g$kind == "ratio") candidate / base else candidate
    screen <- NA_real_
    result <- if (aa) "A/A" else if (value <= g$limit) "PASS" else "MISS"
    if (g$kind == "ratio") {
      screen <- arm_median(aa_slots, g$cell, g$measure, "candidate") / arm_median(aa_slots, g$cell, g$measure, "base")
      if (abs(screen - 1) > (g$limit - 1) / 2) result <- "SCREEN"
    }
    data.frame(gate = g$gate, cell = g$cell, measure = g$measure, base, candidate, kind = g$kind, value, limit = g$limit,
      aa_ratio = screen, result, stringsAsFactors = FALSE)
  }))
}

# Recorded, not gated: the six invocation cells against their A/A noise, and
# what the validation adds to the process peak of the unscheduled run.
cut43_records <- function(slots, aa_slots) {
  wide <- function(x, cell, measure) {
    b <- x[x$cell == cell & x$arm == "base", ]
    k <- x[x$cell == cell & x$arm == "candidate", ]
    k[[measure]][match(b$pair, k$pair)] - b[[measure]]
  }
  do.call(rbind, lapply(run_cells, function(cell) {
    d <- 1000 * wide(slots, cell, "seconds")
    noise <- stats::median(abs(1000 * wide(aa_slots, cell, "seconds")))
    k <- slots[slots$cell == cell & slots$arm == "candidate", ]
    b <- slots[slots$cell == cell & slots$arm == "base", ]
    data.frame(cell, base_s = stats::median(b$seconds), candidate_s = stats::median(k$seconds), change_ms = stats::median(d),
      noise_ms = noise, slower_beyond_noise = stats::median(d) > noise,
      base_peak_mib = stats::median(b$peak_mib), candidate_peak_mib = stats::median(k$peak_mib),
      candidate_validation_s = stats::median(k$validation_s),
      candidate_validation_rise_mib = stats::median(k$validation_peak_out_mib - k$validation_peak_in_mib),
      stringsAsFactors = FALSE)
  }))
}

# The foreign-R rule on one window's raw rows and host snapshots.
cut43_host <- function(raw, host) {
  if (sum(host$phase == "before") != 1L || sum(host$phase == "after") != 1L ||
      !setequal(as.character(host$slot[host$phase == "during"]), as.character(raw$slot)) ||
      anyDuplicated(host$slot[host$phase == "during"])) stop("Required host evidence is missing")
  seen <- function(x) !is.na(x) & nzchar(trimws(x))
  if (any(seen(raw$foreign_r)) || any(seen(host$foreign_r))) "RETURN" else "CLEAR"
}

# What every slot must have measured before any gate is read: at least one
# validation call with a positive time and positive peaks on every cell that
# keeps a trace (a sweep keeps none), and positive read clocks on the read
# cells. A negative, zero or missing measure refuses the record.
cut43_valid_measures <- function(slots) {
  durable <- slots$cell %in% c(setdiff(run_cells, c("sweep_sharadar_short", "sweep_dense")), read_cells)
  calls <- slots$validation_calls[durable]
  if (any(!is.finite(calls)) || any(calls < 1) || any(calls != floor(calls))) stop("a slot that keeps a trace reports no validation call")
  positive <- function(measure, rows) {
    v <- slots[[measure]][rows]
    if (any(!is.finite(v)) || any(v <= 0)) stop(sprintf("measure %s is missing, zero or negative in a slot", measure))
  }
  for (m in c("validation_s", "validation_peak_in_mib", "validation_peak_out_mib")) positive(m, durable)
  for (m in c("first", "later_s")) positive(m, slots$cell %in% read_cells)
  invisible(TRUE)
}

# Work the two arms must agree on: the frozen requests and the rows returned.
cut43_same_work <- function(slots) {
  for (cell in read_cells) {
    x <- slots[slots$cell == cell, ]
    if (length(unique(x$requests_md5)) != 1L || is.na(x$requests_md5[[1L]])) stop(sprintf("cell %s was not asked one frozen set of requests", cell))
    if (length(unique(x$rows)) != 1L || is.na(x$rows[[1L]])) stop(sprintf("cell %s did not return the same rows in every slot", cell))
  }
  invisible(TRUE)
}

cut43_outcome <- function(report, host, aa) {
  if (any(host == "RETURN")) return(list(status = 4L, line = "CUT43_HOST_RETURN"))
  if (any(report$result == "SCREEN")) return(list(status = 5L, line = "CUT43_SCREEN_RETURN"))
  if (any(report$result == "MISS")) return(list(status = 1L, line = "CUT43_GATE_MISS"))
  list(status = 0L, line = if (aa) "CUT43_AA_RECORDED" else "CUT43_GATES_PASS")
}

if (identical(args, "--probe")) {
  # Made-up windows: every gate measure well inside its limit, then one
  # violation at a time.
  window <- function() {
    x <- expand.grid(pair = seq_len(pairs_n), arm = c("base", "candidate"), cell = cells, stringsAsFactors = FALSE)
    x$seconds <- 10; x$peak_mib <- 500; x$first <- 1.5; x$later_s <- 0.8
    x$validation_s <- 0.3; x$validation_peak_in_mib <- 400; x$validation_peak_out_mib <- 900
    x$validation_calls <- 1
    # A sweep keeps no trace and validates nothing.
    sweep <- x$cell %in% c("sweep_sharadar_short", "sweep_dense")
    x$validation_calls[sweep] <- 0
    x$validation_s[sweep] <- x$validation_peak_in_mib[sweep] <- x$validation_peak_out_mib[sweep] <- NA
    x$requests_md5 <- "r"; x$rows <- "1 1"
    x
  }
  set <- function(x, cell, measure, value, arm = "candidate") {
    x[[measure]][x$cell == cell & x$arm == arm] <- value
    x
  }
  good <- window()
  flat <- window()
  raw <- data.frame(slot = as.character(1:160), foreign_r = "")
  host <- data.frame(phase = c("before", rep("during", 160L), "after"), slot = c(NA, 1:160, NA), foreign_r = "")
  hit <- function(x) { x$foreign_r[[7L]] <- "Rscript.exe:1@1"; x }
  cases <- list(
    "control: every measure inside" = list(good, flat, raw, host, "CUT43_GATES_PASS"),
    "validation before commit 0.76 s" = list(set(good, main_run, "validation_s", 0.76), flat, raw, host, "CUT43_GATE_MISS"),
    "validation before commit exactly 0.75 s" = list(set(good, main_run, "validation_s", 0.75), flat, raw, host, "CUT43_GATES_PASS"),
    "validation on a first read 0.76 s" = list(set(good, "read_full_unscheduled", "validation_s", 0.76), flat, raw, host, "CUT43_GATE_MISS"),
    "validation peak 1,537 MiB, unscheduled" = list(set(good, "read_full_unscheduled", "validation_peak_out_mib", 1537), flat, raw, host, "CUT43_GATE_MISS"),
    "validation peak 1,537 MiB, scheduled" = list(set(good, "read_full_scheduled", "validation_peak_out_mib", 1537), flat, raw, host, "CUT43_GATE_MISS"),
    "later full table 1.61 of the base" = list(set(good, "read_full_unscheduled", "later_s", 0.8 * 1.61), flat, raw, host, "CUT43_GATE_MISS"),
    "later history 1.06 of the base" = list(set(good, "read_history_unscheduled", "later_s", 0.8 * 1.06), flat, raw, host, "CUT43_GATE_MISS"),
    "first full table 1.06 of the base" = list(set(good, "read_full_unscheduled", "first", 1.5 * 1.06), flat, raw, host, "CUT43_GATE_MISS"),
    "first history 1.06 of the base" = list(set(good, "read_history_unscheduled", "first", 1.5 * 1.06), flat, raw, host, "CUT43_GATE_MISS"),
    "later decision 1.01 s" = list(set(set(good, "read_point_unscheduled", "later_s", 1.01), "read_point_unscheduled", "later_s", 1.01, "base"), flat, raw, host, "CUT43_GATE_MISS"),
    "first decision 2.01 s" = list(set(set(good, "read_point_unscheduled", "first", 2.01), "read_point_unscheduled", "first", 2.01, "base"), flat, raw, host, "CUT43_GATE_MISS"),
    "base slower than the limit, candidate inside" = list(set(good, "read_point_unscheduled", "first", 3, "base"), flat, raw, host, "CUT43_GATES_PASS"),
    "A/A of the history cell 3% apart" = list(good, set(flat, "read_history_unscheduled", "later_s", 0.8 * 1.03), raw, host, "CUT43_SCREEN_RETURN"),
    "A/A of the history cell 2% apart" = list(good, set(flat, "read_history_unscheduled", "later_s", 0.8 * 1.02), raw, host, "CUT43_GATES_PASS"),
    "foreign R in one raw row" = list(good, flat, hit(raw), host, "CUT43_HOST_RETURN"),
    "foreign R in one host snapshot" = list(good, flat, raw, hit(host), "CUT43_HOST_RETURN"))
  ok <- TRUE
  say <- function(name, got, want) {
    cat(sprintf("%-46s %-22s %s\n", name, got, if (identical(got, want)) "as required" else "WRONG"))
    ok <<- ok && identical(got, want)
  }
  for (name in names(cases)) {
    k <- cases[[name]]
    cut43_valid_measures(k[[1L]])
    cut43_valid_measures(k[[2L]])
    cut43_same_work(k[[1L]])
    say(name, cut43_outcome(cut43_report(k[[1L]], k[[2L]], FALSE), c(cut43_host(k[[3L]], k[[4L]]), "CLEAR"), FALSE)$line, k[[5L]])
  }
  refused <- function(expr) if (inherits(try(expr, silent = TRUE), "try-error")) "refused" else "accepted"
  say("one slot's host snapshot missing", refused(cut43_host(raw, host[-5L, ])), "refused")
  say("one slot of a gated cell missing", refused(cut43_report(good[-which(good$cell == "read_full_unscheduled")[[1L]], ], flat, FALSE)), "refused")
  say("one slot without its validation time", refused(cut43_report(set(good, main_run, "validation_s", c(NA, rep(0.3, 7L))), flat, FALSE)), "refused")
  odd <- good
  odd$requests_md5[which(odd$cell == "read_point_unscheduled")[[3L]]] <- "other"
  say("one slot asked other requests", refused(cut43_same_work(odd)), "refused")
  odd <- good
  odd$rows[which(odd$cell == "read_full_unscheduled" & odd$arm == "candidate")] <- "1 2"
  say("the candidate returns other row counts", refused(cut43_same_work(odd)), "refused")
  # A measure that would pass a gate by being absurd refuses the record.
  one <- function(x, cell, measure, value) {
    x[[measure]][which(x$cell == cell & x$arm == "candidate")[[2L]]] <- value
    x
  }
  invalid <- list(
    "a negative validation time in one slot" = one(good, main_run, "validation_s", -1),
    "a zero validation time in one slot" = one(good, "read_full_unscheduled", "validation_s", 0),
    "a negative validation peak in one slot" = one(good, "read_full_scheduled", "validation_peak_out_mib", -1),
    "a negative later read in one slot" = one(good, "read_history_unscheduled", "later_s", -1),
    "a zero first read in one slot" = one(good, "read_point_unscheduled", "first", 0),
    "no validation call, a positive time" = one(good, main_run, "validation_calls", 0),
    "a missing validation call count" = one(good, "run_dense", "validation_calls", NA),
    "no validation call and no time, in a run cell" = one(one(good, "run_sharadar_short", "validation_calls", 0),
      "run_sharadar_short", "validation_s", NA))
  for (name in names(invalid)) say(name, refused(cut43_valid_measures(invalid[[name]])), "refused")
  say("a negative time reaching the gate statistic", refused(cut43_report(set(good, main_run, "validation_s", -1), flat, FALSE)), "refused")
  slow <- cut43_records(set(good, "run_dense", "seconds", 10.002), set(flat, "run_dense", "seconds", 10.001))
  say("a recorded cell 2 ms slower, noise 1 ms", if (slow$slower_beyond_noise[slow$cell == "run_dense"]) "named" else "not named", "named")
  say("the other recorded cells", if (any(slow$slower_beyond_noise[slow$cell != "run_dense"])) "named" else "not named", "not named")
  if (!ok) quit(status = 1L)
  cat("CUT43_PROBES_PASS\n")
  quit(status = 0L)
}

stopifnot(length(args) %in% c(2L, 4L))
here <- dirname(sub("^--file=", "", grep("^--file=", commandArgs(FALSE), value = TRUE)[[1L]]))
harness <- normalizePath(file.path(here, "..", "..", "timing"), winslash = "/")
protocol <- file.path(harness, "protocols", "cut43-diagnostic-records-1")
source(file.path(harness, "host.R"))
source(file.path(harness, "protocol.R"))
source(file.path(harness, "check.R"))
aa <- length(args) == 2L
read_window <- function(attempt, sides, same) {
  result <- timing_check(protocol, attempt, aa = same, repo = normalizePath(file.path(harness, "..", "..", "..")))
  if (!isTRUE(result$ok)) stop("Shared timing checker refused the record")
  rows <- read.csv(file.path(attempt, "raw.csv"), colClasses = c(foreign_r = "character"), stringsAsFactors = FALSE)
  host <- read.csv(file.path(attempt, "host.csv"), colClasses = c(foreign_r = "character"), stringsAsFactors = FALSE)
  stopifnot(nrow(rows) == 2L * pairs_n * length(cells), all(rows$outcome == "ok"),
            all(table(rows$cell, rows$arm) == pairs_n), setequal(unique(rows$cell), cells),
            setequal(timing_read_protocol(protocol)$cells$cell, cells))
  measures <- c("first", "later_s", "validation_s", "validation_calls", "validation_peak_in_bytes", "validation_peak_out_bytes",
    "peak_bytes", "requests_md5", "rows")
  for (m in measures) rows[[m]] <- NA
  for (i in seq_len(nrow(rows))) {
    side <- read.csv(file.path(sides, paste0(rows$slot[[i]], ".csv")), colClasses = "character", stringsAsFactors = FALSE)
    stopifnot(all(side$slot == rows$slot[[i]]), all(side$cell == rows$cell[[i]]), all(side$arm == rows$arm[[i]]),
              !anyDuplicated(side$measure))
    value <- stats::setNames(side$value, side$measure)
    # The clock in raw.csv is the one the sidecar holds under the same name.
    stopifnot(identical(sprintf("%.17g", rows$seconds[[i]]), sprintf("%.17g", as.numeric(value[[rows$clock[[i]]]]))))
    for (m in intersect(measures, names(value))) rows[[m]][[i]] <- value[[m]]
  }
  for (m in setdiff(measures, c("requests_md5", "rows"))) rows[[m]] <- suppressWarnings(as.numeric(rows[[m]]))
  rows$peak_mib <- rows$peak_bytes / mib
  rows$validation_peak_in_mib <- rows$validation_peak_in_bytes / mib
  rows$validation_peak_out_mib <- rows$validation_peak_out_bytes / mib
  stopifnot(all(is.finite(rows$peak_mib)), all(rows$peak_mib > 0))
  cut43_valid_measures(rows)
  cut43_same_work(rows)
  list(rows = rows, host = cut43_host(rows, host))
}
record <- read_window(args[[1L]], args[[2L]], aa)
calibration <- if (aa) record else read_window(args[[3L]], args[[4L]], TRUE)
stopifnot(identical(unique(record$rows$ledgr_commit[record$rows$arm == "base"]), unique(calibration$rows$ledgr_commit)))
work <- function(x) sort(unique(paste(x$rows$cell, x$rows$work, sep = "|")))
asked <- function(x) sort(unique(paste(x$rows$cell, x$rows$requests_md5, x$rows$rows, sep = "|")[x$rows$cell %in% read_cells]))
stopifnot(identical(work(record), work(calibration)), length(work(record)) == length(cells),
          identical(asked(record), asked(calibration)))
report <- cut43_report(record$rows, calibration$rows, aa)
print(report, row.names = FALSE)
cat("\nRecorded, not gated:\n")
print(cut43_records(record$rows, calibration$rows), row.names = FALSE)
cat(sprintf("host: this window %s, A/A window %s\n", record$host, calibration$host))
outcome <- cut43_outcome(report, c(record$host, calibration$host), aa)
cat(outcome$line, "\n", sep = "")
quit(status = outcome$status)
