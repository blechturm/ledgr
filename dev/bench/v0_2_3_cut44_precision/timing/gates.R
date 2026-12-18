# Cut 44, decision (15): the timing gate over the shared harness.
#
#   Rscript gates.R freeze <A/A attempt dir> <bounds csv (new)>
#   Rscript gates.R judge <A/A attempt dir> <gate attempt dir> <bounds csv>
#   Rscript gates.R probe
#
# The protocol is dev/bench/timing/protocols/cut44-precision-1 (its
# protocol.md states the rule this script applies). Both records must pass
# the shared checker (check.R, --aa for the A/A record) and the stricter host
# rule: no R process outside the runner's own chain in any raw.csv row or
# host.csv snapshot. `freeze` writes the whole-unit bounds from the A/A
# record, before any candidate ratio exists:
#   bound = 1 + max(0.03, 3 * |r_AA - 1|),  r_AA = median(arm 2) / median(arm 1)
# `judge` requires the bounds file to be that rule's output for that A/A
# record, then reports each whole-unit cell's gate ratio against its bound
# (PASS when ratio <= bound) and the fractional cell apart, with no verdict.
# Exit status 0 when every whole-unit cell passes and both records are valid.

here <- dirname(normalizePath(sub("^--file=", "", grep("^--file=", commandArgs(FALSE), value = TRUE)[[1L]])))
harness <- normalizePath(file.path(here, "..", "..", "timing"), winslash = "/")
protocol_dir <- file.path(harness, "protocols", "cut44-precision-1")
source(file.path(harness, "host.R"))
source(file.path(harness, "protocol.R"))
source(file.path(harness, "check.R"))
repo <- normalizePath(file.path(here, "..", "..", "..", ".."), winslash = "/")

fractional_cells <- "run_rebalance_fractional"
bound_rule <- function(r_aa) 1 + pmax(0.03, 3 * abs(r_aa - 1))

# The stricter host rule: any foreign R process seen anywhere in a record.
foreign_r <- function(raw, host) {
  seen <- c(raw$foreign_r, host$foreign_r)
  seen <- seen[!is.na(seen) & nzchar(seen)]
  unique(seen)
}

# One record: shared checker plus the host rule. Returns its cells or stops.
valid_record <- function(record, aa) {
  res <- timing_check(protocol_dir, record, aa = aa, repo = repo)
  raw <- timing_read_csv(file.path(record, "raw.csv"))
  host <- timing_read_csv(file.path(record, "host.csv"))
  foreign <- foreign_r(raw, host)
  problems <- c(if (!res$ok) paste(res$failures$reason, res$failures$detail, sep = ": "),
    if (length(foreign)) paste("foreign R process:", paste(foreign, collapse = ", ")))
  list(ok = !length(problems), problems = problems, cells = res$cells)
}

bounds_from <- function(cells) {
  whole <- cells[!cells$cell %in% fractional_cells, , drop = FALSE]
  data.frame(cell = whole$cell, aa_ratio = sprintf("%.6f", whole$ratio),
    bound = sprintf("%.6f", bound_rule(whole$ratio)), stringsAsFactors = FALSE)
}

judge <- function(gate_cells, bounds) {
  whole <- gate_cells[!gate_cells$cell %in% fractional_cells, , drop = FALSE]
  b <- as.numeric(bounds$bound[match(whole$cell, bounds$cell)])
  verdict <- ifelse(is.na(b) | is.na(whole$ratio), "NO_DATA", ifelse(whole$ratio <= b, "PASS", "FAIL"))
  list(whole = data.frame(cell = whole$cell, median_base = whole$median_base, median_candidate = whole$median_candidate,
    ratio = sprintf("%.6f", whole$ratio), bound = sprintf("%.6f", b), verdict = verdict, stringsAsFactors = FALSE),
    fractional = gate_cells[gate_cells$cell %in% fractional_cells, c("cell", "median_base", "median_candidate", "ratio")],
    pass = all(verdict == "PASS"))
}

report <- function(label, rec) {
  cat(label, if (rec$ok) "VALID" else "INVALID", "\n")
  for (p in rec$problems) cat("  ", p, "\n")
}

a <- commandArgs(TRUE)
mode <- if (length(a)) a[[1L]] else ""
if (identical(mode, "freeze")) {
  stopifnot(length(a) == 3L, !file.exists(a[[3L]]))
  aa <- valid_record(a[[2L]], aa = TRUE)
  report("A/A record", aa)
  if (!aa$ok) quit(status = 1L)
  bounds <- bounds_from(aa$cells)
  utils::write.csv(bounds, a[[3L]], row.names = FALSE)
  print(bounds, row.names = FALSE)
  cat("BOUNDS FROZEN\n")
} else if (identical(mode, "judge")) {
  stopifnot(length(a) == 4L)
  aa <- valid_record(a[[2L]], aa = TRUE)
  gate <- valid_record(a[[3L]], aa = FALSE)
  report("A/A record", aa)
  report("gate record", gate)
  bounds <- timing_read_csv(a[[4L]])
  if (!aa$ok || !identical(bounds, as.data.frame(lapply(bounds_from(aa$cells), as.character), stringsAsFactors = FALSE))) {
    cat("BOUNDS do not follow from this A/A record\n")
    quit(status = 1L)
  }
  if (!gate$ok) quit(status = 1L)
  j <- judge(gate$cells, bounds)
  options(width = 160)
  cat("Whole-unit cells (ratio = median candidate / median base):\n")
  print(j$whole, row.names = FALSE)
  cat("\nFractional cell, reported apart (base sizes it in whole units; not a comparison of like work, no claim):\n")
  print(j$fractional, row.names = FALSE, digits = 6)
  cat(if (j$pass) "\nGATE PASS\n" else "\nGATE FAIL\n")
  quit(status = if (j$pass) 0L else 1L)
} else if (identical(mode, "probe")) {
  # Made-up cells and records that must fail the rule, and one that passes.
  cells <- data.frame(cell = c("run_rebalance_bars", "run_rebalance_fractional"), median_base = c(3, 3),
    median_candidate = c(3.03, 3.6), ratio = c(1.01, 1.2), stringsAsFactors = FALSE)
  bounds <- bounds_from(transform(cells, ratio = c(1.004, 1.5)))
  stopifnot(identical(bounds$bound, "1.030000"))
  stopifnot(judge(cells, bounds)$pass)
  stopifnot(!judge(transform(cells, ratio = c(1.031, 1.2)), bounds)$pass)
  stopifnot(identical(bounds_from(transform(cells, ratio = c(0.98, 1)))$bound, "1.060000"))
  stopifnot(!judge(transform(cells, ratio = c(NA, 1)), bounds)$pass)
  stopifnot(length(foreign_r(data.frame(foreign_r = c("", "")), data.frame(foreign_r = "Rscript.exe:1@2"))) == 1L)
  stopifnot(!length(foreign_r(data.frame(foreign_r = c("", NA)), data.frame(foreign_r = ""))))
  cat("PROBE OK: the bound rule, a ratio above its bound, a missing ratio and a foreign R process are caught\n")
} else {
  stop("usage: gates.R freeze|judge|probe ...")
}
