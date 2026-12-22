# Rscript --vanilla providers.R nnet|mgcv. The named package is attached last.
library(ledgr)
last <- match.arg(commandArgs(TRUE)[1], c("mgcv","nnet"))
prepare <- ledgr:::ledgr_strategy_prepare_definition
unknown <- function(ctx, params) no_such_ledgr_provider()
before <- loadedNamespaces()
stopifnot(!prepare(unknown)$preflight$allowed, setequal(before, loadedNamespaces()))
detach("package:stats")
fn <- function(ctx, params) median(1:3)
a <- prepare(fn)
stopifnot(identical(a$providers, list(median="stats")), a$fn(NULL,NULL)==2L,
          !prepare(function(ctx,params) { g <- function(median) median(1:3); g(0) })$preflight$allowed,
          !prepare(function(ctx,params) { g <- function(median) median(1:3); median(1:3); g(0) })$preflight$allowed,
          !prepare(function(ctx,params) { g <- function(noSuchFn) noSuchFn(); noSuchFn() })$preflight$allowed)
library(stats)
fallback <- function(ctx,params) { g <- function(median) median(1:3); g(0) }
stopifnot(identical(prepare(fallback)$providers, a$providers))
for (pkg in c(setdiff(c("mgcv","nnet"),last),last)) {
  suppressPackageStartupMessages(library(pkg,character.only=TRUE))
}
for (masked in list(function(ctx,params) multinom, function(ctx,params) multinom())) {
  report <- prepare(masked)$preflight
  stopifnot(!report$allowed,grepl(paste0(last,"::multinom"),report$reason,fixed=TRUE))
}
stopifnot(!identical(mgcv::multinom,nnet::multinom))
# Exercise both real exported functions using their respective signatures.
for (qualified in list(function(ctx, params) mgcv::multinom(K=2),
                       function(ctx, params) nnet::multinom(y ~ x, data=params, trace=FALSE))) {
  data <- data.frame(y=factor(rep(1:3, 4)), x=1:12)
  q <- prepare(qualified)
  stopifnot(q$preflight$allowed, !length(q$providers))
  fit <- q$fn(NULL,data)
  if (inherits(fit,"multinom")) stopifnot(identical(fit$lev, levels(data$y)))
  else stopifnot(inherits(fit,"general.family"), fit$nlp==2)
}
median <- function(...) 99
stopifnot(!prepare(fn)$preflight$allowed,!prepare(fallback)$preflight$allowed)
for (source in list(a, local({ environment(fallback) <- as.environment("package:stats"); prepare(fallback) }))) {
  bindings <- ledgr:::ledgr_strategy_verify_providers(source$providers)
  expr <- ledgr:::ledgr_strategy_parse_definition(source$source,"root")
  build <- function(values) ledgr:::ledgr_strategy_build(expr,values)
  recovered <- build(bindings)
  x <- prepare(recovered, recorded=source$providers)
  stopifnot(identical(x$providers,a$providers),identical(x$fn(NULL,NULL),2L))
  refuses <- function(fn, record) {
    err <- tryCatch(prepare(fn,recorded=record),error=identity)
    stopifnot(inherits(err,"ledgr_strategy_provider_unavailable"))
  }
  for (bad in list(list(median="utils"),list(median="noSuchProviderLedgr"),list())) {
    refuses(recovered,bad)
  }
  refuses(build(list()),a$providers)
  refuses(build(list(median=median)),a$providers)
}
other <- prepare(function(ctx,params) yyjsonr::write_json_str(1))
stopifnot(identical(other$requirements,list(yyjsonr=unname(as.character(getNamespaceVersion("yyjsonr"))))))
cat("PROVIDERS PASS last",last,"\n")
