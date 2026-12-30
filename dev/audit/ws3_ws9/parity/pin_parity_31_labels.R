# Usage: Rscript --vanilla dev/audit/ws3_ws9/parity/pin_parity_31_labels.R <pin|integrated> <library> <fresh prep31/5 directory>
a <- commandArgs(TRUE)
arm <- a[1]; out <- a[3]; root <- "E:/ledgr-tmp/pin-port-all"
pin <- arm=="pin"
lib <- normalizePath(a[2],winslash="/")
stopifnot(arm %in% c("pin","integrated"),!dir.exists(out),
  startsWith(readLines(file.path(lib,if(pin) "LEDGR_INSTALLED_FROM_COMMIT" else "SOURCE_COMMIT.txt"))[1],
             if(pin) "7f65733f" else "5bec69a3e"))
.libPaths(c(lib,.libPaths()))
suppressPackageStartupMessages(library(ledgr))
stopifnot(normalizePath(getNamespaceInfo("ledgr","path"),winslash="/")==paste0(lib,"/ledgr"))
write <- function(d,name) {
  stopifnot(!any(grepl("[a-zA-Z]:[/\\\\]+[Uu]sers[/\\\\]+",unlist(d))))
  write.csv(d,file.path(out,paste0(name,".csv")),row.names=FALSE,na="<missing>")
}

stopifnot(startsWith(out,paste0(root,"/prep31/5/")))
dir.create(out,recursive=TRUE)
# Grid construction only. No feature or sweep execution.
recipe <- if(pin) "../pin-src-7f65733f/dev/lean_core/parity/feature_bridge.R" else "dev/lean_core/parity/loop_workloads_features.R"
expr <- parse(text=readLines(recipe)[if(pin) 207:208 else 30:31])
stopifnot(length(expr)==1L,identical(expr[[1]][[2]],as.name(if(pin) "grid" else "fe_grid")))
eval(expr)
if (!pin) grid <- fe_grid()
a0_run_keys <- list()
for (e in parse("dev/audit/ws3_ws9/parity/pin_capture_probe.R"))
  if(is.call(e) && identical(e[[1]],as.name("<-")) && is.symbol(e[[2]]) &&
     as.character(e[[2]]) %in% c("keys","table_digest")) eval(e)
z <- do.call(rbind,lapply(seq_along(grid$params),function(i) {
  f <- grid$params[[i]]$feature_params
  st <- grid$params[[i]]$strategy_params
  stopifnot(is.integer(f$rsi_n),is.integer(f$bb_n),is.double(st$k),
    setequal(names(f),c("rsi_n","bb_n")),identical(names(st),"k"))
  data.frame(rsi_n=f$rsi_n,bb_n=f$bb_n,k=st$k,label=grid$labels[i])
}))
stopifnot(nrow(z)==2,!anyDuplicated(z$label),!anyDuplicated(z[1:3]))
write(z,"generated")
if(pin) {
  dg <- list()
  for(w in c("fe_bar_native","fe_declared")) {
    d <- readRDS(file.path("../pin-outcomes-7f65733f/gate",paste0(w,".rds")))
    for(path in c("implicit","implicit_w2","reuse","reuse_w2")) {
      for(tab in names(d[[path]])) {
        x <- d[[path]][[tab]]
        dg[[length(dg)+1]] <- data.frame(workload=w,path,table=tab,rows=nrow(x),digest=table_digest(x,tab))
        if(tab %in% c("sweep","sweep_returns","sweep_trades")) {
          if(tab=="sweep") x <- x[c("candidate_id","params","feature_params")]
          write(x,paste(w,path,tab,sep="-"))
        }
      }
    }
  }
  write(do.call(rbind,dg),"recorded_digests")
}
print(z)
