# WS86. Public economics under two ambient settings. Fresh --vanilla process.
library(ledgr)
px <- as.numeric(10:18)
bars <- data.frame(instrument_id = "AAA", ts_utc = ledgr_utc("2020-01-01 16:00:00") + 86400 * 0:8,
                   open = px, high = px, low = px, close = px, volume = 10000)
s <- ledgr_snapshot_from_df(bars, price_basis = "split_adjusted", snapshot_id = "fixture",
                            db_path = tempfile(fileext = ".duckdb"))
make <- function(fn) ledgr_experiment(s, fn, opening = ledgr_opening(1000), cost_model = ledgr_cost_zero())
plain <- function(ctx, params) {
  d <- data.frame(y = c(1,2,3), x = 0:2)
  c(AAA = round(unname(stats::coef(stats::lm(y ~ x, data = d))[1])))
}
explicit <- function(ctx, params) {
  d <- data.frame(y = c(1,1,3,3,NA), z = factor(c("a","a","b","b","a"), levels = c("a","b")))
  fit <- stats::lm(y ~ z, data = d, contrasts = list(z = "contr.sum"), na.action = stats::na.omit)
  q <- round(unname(stats::coef(fit)[1]))
  stopifnot(format(1.23456789, digits = 3) == "1.23", sort(c("a","B"), method = "radix")[1] == "B")
  c(AAA = q)
}
implicit <- function(ctx, params) {
  d <- data.frame(y = c(1,1,3,3), z = factor(c("a","a","b","b"), levels = c("a","b")))
  c(AAA = round(unname(stats::coef(stats::lm(y ~ z, data = d))[1])))
}
quote_case <- function(ctx, params) {
  stopifnot(identical(quote(unknown), bquote(unknown)))
  c(AAA = params$q)
}
for (fn in list(function(ctx, params) { quote <- identity; quote(getOption("digits")) },
                function(ctx, params) bquote(.(getOption("digits"))))) {
  stopifnot(!ledgr_strategy_preflight(fn)$allowed)
}
models <- lapply(list(plain = plain, explicit = explicit, implicit = implicit, literal = quote_case), make)
trial <- function(i) {
  options(digits = c(3,10)[i], contrasts = c(c("contr.sum","contr.treatment")[i], "contr.poly"),
          na.action = c("na.omit", "na.fail")[i])
  locale <- Sys.setlocale("LC_COLLATE", c("C", "English_United States.utf8")[i])
  stopifnot(nzchar(locale))
  print(list(locale, format(1.23456789), sort(c("a","B")), tryCatch(stats::na.fail(c(NA,1)),error = conditionMessage)))
  out <- lapply(names(models), function(key) {
    id <- paste0(key,i)
    bt <- ledgr_run(models[[key]], params = list(q = 2), run_id = id)
    on.exit(close(bt))
    f <- ledgr_results(bt, "fills")
    stopifnot(identical(f$qty, switch(key, plain = 1, implicit = 3 - i, 2)), f$price == 11)
    recovered <- ledgr_run_strategy(s, id, trust = TRUE)
    stopifnot(identical(recovered$strategy_function(NULL, list(q = 2)), c(AAA = f$qty)))
    f$run_id <- NULL
    f
  })
  names(out) <- names(models)
  out
}
a <- trial(1)
b <- trial(2)
stopifnot(identical(a[-3], b[-3]), !identical(a$implicit, b$implicit))
ledgr_snapshot_close(s)
cat("PUBLIC MODEL AND QUOTATION PASS\n")
