# Rscript --vanilla boundaries.R base|internal|public
# Run from the repository root in a fresh installed R process.
library(ledgr)
mode <- match.arg(commandArgs(TRUE)[1], c("base","internal","public"))
base <- mode=="base"
stage <- "dev/spikes/strategy_helpers"
# Use exactly the historical author cases, never run the old author or reader.
expressions <- parse(file=file.path(stage,"response_review_probe.R"),keep.source=FALSE)
take <- function(name) {
  which(vapply(expressions,function(x) is.call(x) && identical(x[[1]],as.name("<-")) &&
    identical(x[[2]],as.name(name)),logical(1)))
}
suppressPackageStartupMessages(library(dplyr))
world <- new.env(parent=globalenv())
for (i in seq(take("weights"),take("cases"))) eval(expressions[[i]], world)
cases <- world$cases
stopifnot(setequal(names(cases),read.csv(file.path(stage,"response_evidence/recovery.csv"))$id))
private <- local({
  pick_qty <- function(...) 2
  function(ctx, params) {
    g <- function(pick_qty) pick_qty(2, 1)
    c(AAA = tryCatch(g(0), error=function(e) 1))
  }
})
other <- private
environment(other) <- baseenv()
stopifnot(private(NULL,NULL)==2,other(NULL,NULL)==1)
cases$private <- private
cases$attached <- function(ctx, params) {g <- function(lag) lag(1:2); g(0)}
cases$base <- function(ctx, params) {g <- function(min) min(2,1); g(0)}
cases$nested <- function(ctx, params) {
  pick_qty <- function(...) 2
  g <- function(pick_qty) pick_qty(2,1)
  g(0)
}
cases$proven <- function(ctx, params) {
  g <- function(pick_qty) pick_qty(2,1)
  c(AAA=g(function(x,y) x))
}
cases$provider <- function(ctx,params) c(AAA=median(1:3))
cases$conditional <- function(ctx,params) { if (params$v) min <- function(...) 4; min(2,1) }
cases$rebound <- function(ctx,params) { min <- function(...) 4; min <- 1; min(2,1) }
cases$operator_syntax <- local({`[` <- function(...) 4; function(ctx,params) params[1]})
cases$optional <- function(ctx,params) { g <- function(fn=base::min) fn(2,1); c(AAA=g()) }
cases$lapse <- function(ctx,params) { g <- function(fn=base::min) fn(2,1); c(AAA=g(0)) }
cases$other_call <- function(ctx,params) { g <- function(fn) fn(2,1); g(base::min); g(0) }
cases$alias <- function(ctx,params) { g <- function(fn) fn(2,1); a <- g; g(base::min); a(0) }
cases$default_time <- function(ctx,params) { g <- function(x=Sys.time()) x; g() }
cases$dynamic <- function(ctx,params) { a <- "min"; lapply(1:2, a) }
cases$formal <- function(ctx,params) { g <- function(fn) lapply(1:2,fn); g("min") }
cases$constant <- function(ctx,params) c(AAA=floor(pi))
cases$replacement <- local({`[<-` <- function(...) 4; function(ctx,params) {x <- c(AAA=1); x[1] <- 2; x}})
cases$unused <- function(ctx,params) c(AAA=1)
read_count <- new.env(parent=emptyenv())
read_count$n <- 0L
for (kind in c("active","lazy")) {
  box <- new.env(parent=baseenv())
  hit <- function() {read_count$n <- read_count$n + 1L; function(x) x}
  if (kind=="active") makeActiveBinding("user_call",hit,box)
  else delayedAssign("user_call",hit(),assign.env=box)
  cases[[kind]] <- function(ctx,params) c(AAA=user_call(2))
  environment(cases[[kind]]) <- box
}
classify <- function(f) {
  if (mode=="internal") ledgr:::ledgr_strategy_prepare_definition(f)$preflight else ledgr_strategy_preflight(f)
}
observed <- vapply(cases, function(f) classify(f)$tier,"")
print(observed)
cat("binding reads",read_count$n,"\n")
if (base) {
  old <- read.csv(file.path(stage,"response_evidence/recovery.csv"))
  stopifnot(all(observed[old$id]==old$tier),observed["private"]=="tier_1", read_count$n>0)
} else {
  allowed <- c("local_fn","qualified","qualified_lag","rounded","proven","provider","optional","constant","unused",
               "base","nested","conditional","rebound","lapse","other_call","alias","formal")
  expected <- ifelse(names(cases) %in% allowed, "tier_1","tier_3")
  expected[names(cases)=="qualified_lag"] <- "tier_2"
  stopifnot(all(observed==expected),read_count$n==0L)
}
cat("BOUNDARIES PASS",mode,"\n")
