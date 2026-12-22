# Rscript --vanilla components.R. Descriptive only, same installed package
# before activation. Measure complete calls and their inclusive parts apart.
library(ledgr)
folder <- dirname(normalizePath(sub("^--file=", "", grep("^--file=",commandArgs(),value=TRUE)[1])))
source(file.path(folder,"../timing/protocols/cut52-helpers-1/workloads.R"))
f <- cut52_plain
a <- ledgr:::ledgr_strategy_prepare_definition(f)
expr <- ledgr:::ledgr_strategy_definition(f)
scope <- ledgr:::ledgr_strategy_scope(expr)
provider <- ledgr:::ledgr_strategy_prepare_definition(function(ctx,params) median(1:3))
pkg <- ledgr:::ledgr_strategy_prepare_definition(function(ctx,params) yyjsonr::write_json_str(1))
bench <- function(name,n,fn) {
  force(fn)
  invisible(fn())
  elapsed <- replicate(3L, {
    before <- as.numeric(Sys.time())
    for (i in seq_len(n)) fn()
    as.numeric(Sys.time())-before
  })
  data.frame(operation=name,n,t1=elapsed[1],t2=elapsed[2],t3=elapsed[3],us=median(elapsed)*1e6/n)
}
cases <- rbind(
  bench("original_preflight",500,function() ledgr_strategy_preflight(f)),
  bench("prepare_plain",500,function() ledgr:::ledgr_strategy_prepare_definition(f)),
  bench("prepare_signal_inner",300,function() ledgr:::ledgr_strategy_prepare_definition(cut52_signal)),
  bench("scope",2000,function() ledgr:::ledgr_strategy_scope(expr)),
  bench("resolve",2000,function() ledgr:::ledgr_strategy_resolve(scope,environment(f))),
  bench("policy",1000,function() ledgr:::ledgr_strategy_policy(expr,scope)),
  bench("parse",4000,function() ledgr:::ledgr_strategy_parse_definition(a$source,"root")),
  bench("build",10000,function() ledgr:::ledgr_strategy_build(expr,list())),
  bench("check_plain",10000,function() ledgr:::ledgr_strategy_verify_providers(list(),environment(a$fn))),
  bench("check_median",3000,function() ledgr:::ledgr_strategy_verify_providers(provider$providers,environment(provider$fn))),
  bench("check_yyjsonr",3000,function() ledgr:::ledgr_strategy_requirements("yyjsonr",pkg$requirements)),
  bench("original_rebuild",500,function() ledgr:::ledgr_strategy_recover_function(expr)),
  bench("readmit_plain",500,function() ledgr:::ledgr_strategy_prepare_definition(a$fn,recorded=list())))
print(cases)
write.csv(cases,commandArgs(TRUE)[1],row.names=FALSE)
