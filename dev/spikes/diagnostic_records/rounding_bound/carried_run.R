# WS17 rounding bound, the opening rule on a real run: a run that opens with a
# carried lot of 0.1 and the handed-over position (1000 + 0.1) - 1000, holds
# for two days and then trades to 0.3. It answers three questions by
# execution: does the stored configuration keep the handed-over position bit
# for bit; which position does the run show before and after the first trade;
# and what do the two chain rules say about it. The carried opening is built
# by hand in the shape walk-forward carry produces.
#   Rscript dev/spikes/diagnostic_records/rounding_bound/carried_run.R <library> <output dir>
a <- commandArgs(trailingOnly = TRUE)
stopifnot(length(a) == 2L)
here <- dirname(normalizePath(sub("^--file=", "", grep("^--file=", commandArgs(FALSE), value = TRUE)[[1L]]),
                              winslash = "/"))
Sys.setenv(LEDGR_INTERNAL_DEBUG = "1")
suppressPackageStartupMessages(library(ledgr, lib.loc = a[[1L]]))
ns <- asNamespace("ledgr")
source(file.path(here, "..", "..", "..", "..", "tests", "testthat", "helper-data.R"))
dir.create(a[[2L]], recursive = TRUE, showWarnings = FALSE)
eps <- 2^-52
gam <- function(k) k * eps / (1 - k * eps)
num <- function(x) trimws(formatC(x, digits = 17, format = "g"))

handed <- (1000 + 0.1) - 1000
db <- tempfile("carried_run_", tmpdir = a[[2L]], fileext = ".duckdb")
snap <- availability_snapshot(list(AAA = rep(10, 6)), db_path = db)
opening <- ledgr_opening(cash = 1e6, positions = c(AAA = handed), cost_basis = c(AAA = 10))
opening$carried <- list(lots = list(instrument_id = "AAA", qty = 0.1, price = 10))
strategy <- function(ctx, params) {
  z <- ctx$hold()
  if (as.Date(substr(ctx$ts_utc, 1, 10)) >= as.Date("2020-01-03")) z[["AAA"]] <- 0.3
  z
}
run <- ledgr_run(ledgr_experiment(snap, strategy, opening = opening, cost_model = ledgr_cost_zero()))
completion <- ledgr_run_completion(run)$completion_status
ledger <- ledgr_results(run, "ledger")
diag <- ledgr_results(run, "diagnostics")
close(run)
ledgr_snapshot_close(snap)
con <- DBI::dbConnect(duckdb::duckdb(), db, read_only = TRUE)
json <- DBI::dbGetQuery(con, "SELECT config_json FROM runs")$config_json
DBI::dbDisconnect(con, shutdown = TRUE)
stored <- as.numeric(ns$ledgr_json_read_config(json[[1L]])$opening$positions[["AAA"]])

delta <- ledger$position_delta[order(ledger$event_seq)]
shown <- unique(diag$position_before[diag$instrument_id %in% "AAA"])
stopifnot(length(delta) == 2L, length(shown) == 2L)
# Through the opening anchor (round 1): the shown opening position against
# the opening posting. The rule: from 0 to the anchor after the first trade.
through_err <- abs(shown[[1L]] - (0 + delta[[1L]]))
through_bound <- gam(8 * (1 + 1)) * max(1, abs(shown[[1L]]), abs(delta[[1L]]))
rule_err <- abs(shown[[2L]] - (0 + sum(delta)))
rule_bound <- gam(8 * (2 + 1)) * max(1, abs(shown[[2L]]), sum(abs(delta)))

# Any double through the canonical writer and the configuration reader.
set.seed(20261213L)
x <- readBin(as.raw(sample.int(256L, 8e5L, TRUE) - 1L), "double", n = 1e5L, size = 8L)
x <- c(x[is.finite(x)], 0.1 + 0.2, 1 / 3, .Machine$double.xmax, .Machine$double.xmin, 5e-324, handed, 0, -0)
back <- as.numeric(ns$ledgr_json_read_config(ns$ledgr_canonical_json_encode(list(v = x)))$v)

out <- c(
  completion = completion,
  handed_over_position = num(handed),
  opening_posting_delta = num(delta[[1L]]),
  stored_configuration_identical = identical(stored, handed),
  shown_before_first_trade = num(shown[[1L]]),
  shown_before_first_trade_is_handed_over = identical(shown[[1L]], handed),
  first_trade_delta = num(delta[[2L]]),
  shown_after_first_trade = num(shown[[2L]]),
  through_opening_error = num(through_err),
  through_opening_bound = num(through_bound),
  through_opening_refuses = through_err > through_bound,
  rule_error = num(rule_err),
  rule_bound = num(rule_bound),
  rule_refuses = rule_err > rule_bound,
  doubles_through_configuration_json = sprintf("%d of %d identical", sum(back == x & 1 / back == 1 / x), length(x))
)
utils::write.csv(data.frame(check = names(out), value = unname(out)), file.path(a[[2L]], "carried_run.csv"),
                 row.names = FALSE)
