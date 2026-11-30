# Extracts the fold-accounting reference values from the frozen records of
# the pin (7f65733f, the old engine) into tests/testthat/fixtures/fold-accounting/.
# It loads no ledgr: the values are the pin's recorded outputs, never the
# code under test. Each source file and each selected record is checked
# against its committed digest first; a mismatch writes nothing.
#
#   Rscript --vanilla tools/extract-pin-reference.R
#     --pin=<pin-outcomes-7f65733f> --fifo=<pin-outcomes-7f65733f-fifo-live> [--out=<dir>]
#
# Selection, projection and canonical form: fixtures/fold-accounting/PROVENANCE.md.
args <- commandArgs(TRUE)
arg <- function(n, d = NULL) { v <- grep(paste0("^--", n, "="), args, value = TRUE); if (length(v)) sub(paste0("^--", n, "="), "", v[[1L]]) else d }
script <- normalizePath(sub("^--file=", "", grep("^--file=", commandArgs(FALSE), value = TRUE)[[1L]]), winslash = "/")
root <- dirname(dirname(script))
out <- arg("out", file.path(root, "tests", "testthat", "fixtures", "fold-accounting"))
evidence <- file.path(root, "dev", "lean_core", "parity", "evidence")
records <- utils::read.csv(file.path(evidence, "ldg3282", "oracle_records.csv"), stringsAsFactors = FALSE)
tables <- utils::read.csv(file.path(evidence, "ldg3282", "oracle_tables.csv"), stringsAsFactors = FALSE)
sha <- function(x) digest::digest(x, algo = "sha256")
check <- function(ok, what) if (!isTRUE(ok)) stop("digest mismatch: ", what, call. = FALSE)
read_pin <- function(rel) {
  f <- file.path(arg("pin"), rel)
  check(identical(digest::digest(file = f, algo = "sha256"), records$sha256[records$file == rel]), rel)
  readRDS(f)
}
fmt <- function(x) ifelse(is.na(x), NA_character_, sprintf("%.17g", x))
# Every output is prepared before any is written, so a failing check writes nothing.
outputs <- list()
write <- function(d, name) outputs[[name]] <<- d

# 1. Cost resolution: the R2 value cases of dev/lean_core/parity/cut18_witness.R
# (the run's resolver called on one batch), inputs as that script defines them.
cut18 <- read_pin("cut18/cut18_pin.rds")
chain <- "ledgr_cost_chain(%s)"
std <- list(side = c(1L, -1L, 1L, -1L), qty = c(120, 35.5, 7, 1e4), open = c(37.13, 101.7, 9.83, 0.012345))
cases <- list(
  zero = list("ledgr_cost_zero()", std),
  spread = list("ledgr_cost_spread_bps(10)", std),
  fixed = list("ledgr_cost_fixed_fee(1)", std),
  notional = list("ledgr_cost_notional_bps_fee(5)", std),
  chain_slice2 = list(sprintf(chain, "ledgr_cost_spread_bps(10), ledgr_cost_fixed_fee(1), ledgr_cost_notional_bps_fee(5)"), std),
  notional_before_fixed = list(sprintf(chain, "ledgr_cost_spread_bps(10), ledgr_cost_notional_bps_fee(5), ledgr_cost_fixed_fee(1)"), std),
  repeated_spread = list(sprintf(chain, "ledgr_cost_spread_bps(7), ledgr_cost_spread_bps(13)"), std),
  repeated_fixed_order_sensitive = list(sprintf(chain, "ledgr_cost_fixed_fee(1), ledgr_cost_fixed_fee(2^-53), ledgr_cost_fixed_fee(2^-53)"), std),
  rounding_boundary = list("ledgr_cost_spread_bps(3)", list(side = c(1L, -1L), qty = c(1, 1), open = c(12.345678905, 98.765432105)))
)
cost <- do.call(rbind, lapply(names(cases), function(id) {
  key <- paste0("R2|", id)
  rec <- cut18[[key]]
  check(identical(sha(rec), tables$sha256[tables$kind == "cut18" & tables$path == key]), key)
  inp <- cases[[id]][[2L]]
  data.frame(case = id, model = cases[[id]][[1L]], row = seq_along(inp$side), side = inp$side, qty = fmt(inp$qty),
             open = fmt(inp$open), price = fmt(rec$value$price), fee = fmt(rec$value$fee), stringsAsFactors = FALSE)
}))
write(cost, "cost-resolution.csv")

# 2. The costed run: gate workload s2_sizing_combo (dev/lean_core/parity/
# loop_workloads_slice2.R), the pin's committed run, A0 canonical text as recorded.
gate <- read_pin("gate/s2_sizing_combo.rds")
project <- list(
  fills = c("event_seq", "ts_utc", "instrument_id", "side", "qty", "price", "fee", "realized_pnl", "action"),
  ledger_events = c("event_seq", "ts_utc", "event_type", "instrument_id", "side", "qty", "price", "fee",
                    "cash_delta", "position_delta"),
  equity_curve = c("ts_utc", "cash", "positions_value", "equity")
)
for (t in names(project)) {
  d <- gate$run[[t]]
  check(identical(sha(d), tables$sha256[tables$kind == "gate" & tables$key == "s2_sizing_combo" & tables$path == "run" & tables$table == t]),
        paste("s2_sizing_combo", t))
  d <- d[, project[[t]], drop = FALSE]
  attr(d, "a0_types") <- NULL
  write(d, sprintf("costed-run-%s.csv", gsub("_", "-", t)))
}

# 3. The lot kernel: steps 1-18 of random_conflict_free_1 and all of
# reversal_fee_split (dev/lean_core/parity/fifo_streams.R), as the pin's
# capture recorded them (fifo_pin_capture.R): each step's resolved arguments,
# its applied rows and leg fees, and the book's totals or the refusal.
fifo_file <- file.path(arg("fifo"), "fifo_pin_live.rds")
check(identical(digest::digest(file = fifo_file, algo = "sha256"),
                "0ed2253bd3d9209fbcc8a180ab475d257597b991bb8e21fff9f87a5c0bcccf4b"), fifo_file)
fifo <- readRDS(fifo_file)
take <- list(random_conflict_free_1 = 1:18, reversal_fee_split = 1:3)
cols <- c("operation", "pos", "side", "qty", "price", "fee", "realized_model_pnl", "new_run")
applied <- c("position_before", "position_after", "close_qty", "open_qty", "realized_close", "realized_delta",
             "event_realized", "event_cost_basis")
rows <- list(); steps <- list()
for (s in names(take)) for (i in take[[s]]) {
  st <- fifo$streams[[s]]$steps[[i]]
  n <- length(st$args$pos)
  a <- lapply(stats::setNames(cols, cols), function(k) {
    v <- st$args[[k]]
    if (is.null(v)) return(rep(NA_character_, n))
    if (is.logical(v)) return(rep_len(ifelse(v, "TRUE", "FALSE"), n))
    if (is.integer(v)) return(rep_len(as.character(v), n))
    rep_len(fmt(v), n)
  })
  refused <- !is.null(st$outcome$class)
  ap <- lapply(stats::setNames(applied, applied), function(k) if (refused) rep(NA_character_, n) else fmt(st$outcome$applied[[k]]))
  legs <- if (!refused && identical(st$op, "fill")) st$legs else list(close = rep(NA_real_, n), open = rep(NA_real_, n))
  rows[[length(rows) + 1L]] <- data.frame(stream = s, step = i, row = seq_len(n), op = st$op, a, ap,
                                          leg_close_fee = fmt(legs$close), leg_open_fee = fmt(legs$open), stringsAsFactors = FALSE)
  b <- st$outcome$book
  steps[[length(steps) + 1L]] <- data.frame(stream = s, instruments = length(fifo$streams[[s]]$book$net_by_inst), step = i, op = st$op,
    total_cost_basis = if (refused) NA_character_ else fmt(b$total_cost_basis),
    realized_pnl = if (refused) NA_character_ else fmt(b$realized_pnl),
    realized_comp = if (refused) NA_character_ else fmt(b$realized_comp),
    refusal_class = if (refused) st$outcome$class[[1L]] else NA_character_,
    refusal_message = if (refused) st$outcome$message else NA_character_, stringsAsFactors = FALSE)
}
write(do.call(rbind, rows), "lot-stream-rows.csv")
write(do.call(rbind, steps), "lot-stream-steps.csv")
dir.create(out, recursive = TRUE, showWarnings = FALSE)
for (name in names(outputs)) utils::write.csv(outputs[[name]], file.path(out, name), row.names = FALSE, na = "NA")
cat("wrote", length(outputs), "reference files to", out, "\n")
