# Rscript --vanilla locale.R write|read <directory> utf8|ascii
# Fresh sessions, same R version within each direction. Serializing the input
# language object here (never in ledgr) preserves identifiers for the C reader.
library(ledgr)
args <- commandArgs(TRUE)
utf8 <- args[3]=="utf8"
stopifnot(identical(utf8, l10n_info()[["UTF-8"]]))
prepare <- ledgr:::ledgr_strategy_prepare_definition
read_fn <- function(text) {
  expr <- ledgr:::ledgr_strategy_parse_definition(text,"root")
  ledgr:::ledgr_strategy_build(expr,list())
}
refuse <- function(expr, expected="ledgr_strategy_encoding_unsupported") {
  error <- tryCatch({force(expr);NULL},error=identity)
  stopifnot(inherits(error,expected))
  if (expected=="ledgr_strategy_encoding_unsupported") stopifnot(grepl("UTF-8",conditionMessage(error),fixed=TRUE))
}
box <- args[2]
path <- file.path(box,paste0(args[3],".rds"))
plain <- list(function(ctx,params) "cafe",function(ctx,params) "<U+00E9>",
              function(ctx,params) { g <- function(x=2L) x; g() })
escape <- 'function(ctx,params) "caf\\u00e9"'
if (args[1]=="write") {
  ascii <- lapply(plain,prepare)
  stopifnot(all(vapply(ascii,function(x) x$preflight$allowed,TRUE)))
  if (utf8) {
    unicode <- lapply(c('function(ctx,params) "caf\u00e9"',
      'function(ctx,params) { g <- function(x="\u6771") x; g() }',
      'function(ctx,params) { \u6771 <- 2; \u6771 }',
      'function(ctx,params) { g <- function(\u6771) \u6771; g(3) }',
      'function(ctx,params) { g <- function(\u6771=1) 2; g() }',
      'function(ctx,params) c(\u6771 = 1)',escape),
      function(s) eval(parse(text=s,keep.source=FALSE)[[1L]],baseenv()))
    for (fn in unicode) {
      x <- prepare(fn)
      stopifnot(x$preflight$allowed,identical(read_fn(x$source)(NULL,NULL),fn(NULL,NULL)))
    }
  } else unicode <- list()
  saveRDS(list(ascii=lapply(ascii,`[[`,"source"),unicode=unicode,
               text=lapply(unicode,function(f) prepare(f)$source)),path)
} else {
  a <- readRDS(file.path(box,"ascii.rds"))
  u <- readRDS(file.path(box,"utf8.rds"))
  stopifnot(identical(a$ascii,u$ascii))
  for (i in seq_along(plain)) {
    f <- read_fn(a$ascii[[i]])
    stopifnot(identical(f(NULL,NULL),plain[[i]](NULL,NULL)),
              identical(prepare(f,recorded=list())$source,u$ascii[[i]]))
  }
  for (i in seq_along(u$unicode)) {
    fn <- u$unicode[[i]]
    if (utf8) {
      stopifnot(identical(prepare(fn)$source,u$text[[i]]),
                identical(read_fn(u$text[[i]])(NULL,NULL),fn(NULL,NULL)))
    } else {
      refuse(prepare(fn))
      refuse(read_fn(u$text[[i]]))
    }
  }
  if (!utf8) refuse(read_fn(escape))
  file <- tempfile()
  refuse(read_fn(sprintf("file.create(%s)",deparse(file))),"ledgr_strategy_not_function")
  stopifnot(!file.exists(file))
}
cat("LOCALE PASS",as.character(getRversion()),args[1],args[3],"\n")
