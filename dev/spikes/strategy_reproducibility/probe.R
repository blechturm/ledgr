# Rscript --vanilla probe.R with the paused WS85 package on R_LIBS.
Sys.setenv(LEDGR_INTERNAL_DEBUG = "1")
library(ledgr)
ctx0 <- list(hold = function() c(AAA = 0))
cases <- list(
  recall = local({
    min <- function(...) 99
    function(ctx, params) {
      g <- function(min, n) if (n == 0) min(2, 1) else Recall(0, n - 1)
      c(AAA = g(base::max, 1))
    }
  }),
  dispatch = local({
    min <- function(...) 99
    function(ctx, params) {
      format.lot <- function(x, min, ...) min(2, 1)
      format.lot(1, base::max)
      c(AAA = format(structure(1, class = "lot"), 0))
    }
  }),
  formula = function(ctx, params) {
    d <- data.frame(y = c(1, 2, 4), x = 1:3)
    stats::lm(y ~ x, data = d)
    ctx$hold()
  },
  literal = function(ctx, params) { quote(missing_column); ctx$hold() },
  quasi = function(ctx, params) { bquote(missing_column); ctx$hold() },
  option = function(ctx, params) c(AAA = getOption("ledgr.probe.qty")),
  global = function(ctx, params) c(AAA = .GlobalEnv$probe_qty),
  parameter = function(ctx, params) c(AAA = params$qty)
)
compare <- function(fn) {
  options(ledgr.probe.qty = 2)
  probe_qty <<- 2
  prepared <- ledgr:::ledgr_strategy_prepare_definition(fn)
  call_fn <- function(f) unname(f(ctx0, list(qty = 2)))
  before <- call_fn(fn)
  run <- function() if (is.function(prepared$fn)) call_fn(prepared$fn) else NA_real_
  first <- run()
  options(ledgr.probe.qty = 7)
  probe_qty <<- 7
  c(public = ledgr_strategy_preflight(fn)$tier, pending = prepared$preflight$tier,
    original = before, prepared = first, same_fn = run())
}
probe_qty <- 2
print(t(vapply(cases, compare, character(5))), quote = FALSE)
