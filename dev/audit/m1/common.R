library(ledgr)
stopifnot(packageVersion("ledgr") == "0.3.0",
          identical(normalizePath(dirname(find.package("ledgr"))), normalizePath(.libPaths()[1])))
source("tests/testthat/helper-data.R")
# Compare parsed functions to installed closures, ignoring bytecode and srcrefs.
verify <- function() {
  ns <- asNamespace("ledgr")
  for (file in list.files("R", pattern = "\\.R$", full.names = TRUE)) {
    for (x in parse(file, keep.source = FALSE)) {
      if (!is.call(x) || !identical(x[[1]], quote(`<-`)) ||
          !is.call(x[[3]]) || !identical(x[[3]][[1]], quote(`function`))) next
      fun <- get(as.character(x[[2]]), ns)
      stopifnot(identical(formals(fun), x[[3]][[2]]), identical(body(fun), x[[3]][[3]]))
    }
  }
  print(find.package("ledgr"))
  print(sapply(c("ledgr","DBI","duckdb","tibble","rlang","collapse","digest","cpp11"),
               function(x) as.character(packageVersion(x))))
  print(sessionInfo())
}
experiment <- function(s, strategy) ledgr_experiment(s, strategy,
  opening = ledgr_opening(cash = 1000), cost_model = ledgr_cost_zero())
