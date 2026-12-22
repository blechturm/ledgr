# Rscript --vanilla locale.R write|read <directory> utf8|ascii
# Fresh sessions, same R version within each direction. R's C-locale RDS
# reader itself transliterates symbol names. Transport text only. Build
# original symbols under UTF-8 before testing admission in a C session.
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
  saveRDS(list(ascii=lapply(ascii,`[[`,"source"),
               text=lapply(unicode,function(f) charToRaw(enc2utf8(prepare(f)$source)))),path)
} else {
  a <- readRDS(file.path(box,"ascii.rds"))
  u <- readRDS(file.path(box,"utf8.rds"))
  stopifnot(identical(a$ascii,u$ascii))
  for (i in seq_along(plain)) {
    f <- read_fn(a$ascii[[i]])
    stopifnot(identical(f(NULL,NULL),plain[[i]](NULL,NULL)),
              identical(prepare(f,recorded=list())$source,u$ascii[[i]]))
  }
  texts <- lapply(u$text,function(raw) {
    value <- rawToChar(raw)
    Encoding(value) <- "UTF-8"
    value
  })
  if (!utf8) {
    for (text in texts) refuse(read_fn(text))
    loc <- if (.Platform$OS.type=="windows") "English_United States.utf8" else "C.UTF-8"
    stopifnot(nzchar(Sys.setlocale("LC_CTYPE",loc)), l10n_info()[["UTF-8"]])
  }
  inputs <- lapply(texts,function(s) eval(parse(text=s,keep.source=FALSE)[[1]],baseenv()))
  attributed <- function(key, value) {
    x <- 1
    attr(x, key) <- value
    as.function(list(ctx=quote(expr=), params=quote(expr=), x))
  }
  attrs <- list(attributed("unit", "\u6771"), attributed("\u6771", "unit"))
  if (!utf8) stopifnot(Sys.setlocale("LC_CTYPE","C")=="C", !l10n_info()[["UTF-8"]])
  for (fn in c(list(attributed("unit","ascii")), if (utf8) attrs)) {
    a <- prepare(fn)
    stopifnot(!a$preflight$allowed,grepl("round-trip exactly",a$preflight$reason,fixed=TRUE))
  }
  if (!utf8) for (fn in attrs) refuse(prepare(fn))
  for (i in seq_along(inputs)) {
    fn <- inputs[[i]]
    if (utf8) {
      stopifnot(identical(prepare(fn)$source,texts[[i]]),
                identical(read_fn(texts[[i]])(NULL,NULL),fn(NULL,NULL)))
    } else refuse(prepare(fn))
  }
  if (!utf8) refuse(read_fn(escape))
  file <- tempfile()
  refuse(read_fn(sprintf("file.create(%s)",deparse(file))),"ledgr_strategy_not_function")
  stopifnot(!file.exists(file))
}
cat("LOCALE PASS",as.character(getRversion()),args[1],args[3],"\n")
