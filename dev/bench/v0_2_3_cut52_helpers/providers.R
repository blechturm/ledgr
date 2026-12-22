# Rscript --vanilla providers.R nnet|mgcv. The named package is attached last.
library(ledgr)
last <- match.arg(commandArgs(TRUE)[1], c("mgcv","nnet"))
for (pkg in c(setdiff(c("mgcv","nnet"),last),last)) {
  suppressPackageStartupMessages(library(pkg,character.only=TRUE))
}
prepare <- ledgr:::ledgr_strategy_prepare_definition
fn <- function(ctx,params) multinom
initial <- prepare(fn)
stopifnot(initial$preflight$allowed==(last=="mgcv"))
if (last=="mgcv") {
  stopifnot(identical(initial$providers,list(multinom="mgcv")))
} else stopifnot(grepl("nnet::multinom",initial$preflight$reason,fixed=TRUE))
text <- "function (ctx, params)  \nmultinom"
for (pkg in c("mgcv","nnet")) {
  providers <- list(multinom=pkg)
  bindings <- ledgr:::ledgr_strategy_verify_providers(providers)
  recovered <- ledgr:::ledgr_strategy_build(ledgr:::ledgr_strategy_parse_definition(text,"root"),bindings)
  x <- prepare(recovered, recorded=providers)
  stopifnot(identical(x$providers,providers),identical(x$fn(NULL,NULL),getExportedValue(pkg,"multinom")))
  wrong <- list(multinom=setdiff(c("mgcv","nnet"),pkg))
  for (bad in list(wrong,list(multinom="stats"),list(multinom="noSuchProviderLedgr"),list())) {
    err <- tryCatch(prepare(recovered,recorded=bad),error=identity)
    stopifnot(inherits(err,"ledgr_strategy_provider_unavailable"))
  }
}
stopifnot(!identical(mgcv::multinom,nnet::multinom))
cat("PROVIDERS PASS last",last,"\n")
