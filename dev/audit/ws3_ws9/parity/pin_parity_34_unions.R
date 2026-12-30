# Usage: Rscript --vanilla pin_parity_34_unions.R <pin|integrated> <library> <fresh prep34/unions directory>
a <- commandArgs(TRUE); arm <- a[1]; out <- a[3]
base <- "E:/ledgr-tmp/pin-port-all"
stopifnot(arm %in% c("pin","integrated"),startsWith(out,paste0(base,"/prep34/unions/")),!dir.exists(out))
lib <- normalizePath(a[2],winslash="/")
stopifnot(startsWith(readLines(file.path(lib,if(arm=="pin") "LEDGR_INSTALLED_FROM_COMMIT" else "SOURCE_COMMIT.txt"))[1],
                    if(arm=="pin") "7f65733f" else "5bec69a3e"))
.libPaths(c(lib,.libPaths()));suppressPackageStartupMessages(library(ledgr))
stopifnot(normalizePath(getNamespaceInfo("ledgr","path"),winslash="/")==paste0(lib,"/ledgr"))
dir.create(out,recursive=TRUE)
ns <- asNamespace("ledgr"); lean <- new.env()
load_defs <- function(file,wanted=NULL) {
 for(e in parse(file)) if(is.call(e) && identical(e[[1]],as.name("<-")) && is.symbol(e[[2]]) &&
  (is.null(wanted) || as.character(e[[2]]) %in% wanted)) eval(e,globalenv())
}
src <- "../pin-src-7f65733f/dev"
load_defs(file.path(src,"bench/v0_2_3_output_freeze/lib.R"))
load_defs(file.path(src,"lean_core/parity/loop_parity.R"),"build")
load_defs(file.path(src,"lean_core/parity/loop_workloads.R"))
load_defs("dev/audit/ws3_ws9/parity/pin_capture_probe.R",c("keys","table_digest"))
save <- function(d,name) {
 stopifnot(!any(grepl("[a-zA-Z]:[/\\\\]+[Uu]sers[/\\\\]+",unlist(d))))
 write.csv(d,file.path(out,paste0(name,".csv")),row.names=FALSE)
}
results <- digests <- guards <- list()
for(w in c("witness_prefix_reads_sweep","witness_sweep")) {
 work <- file.path(out,w);dir.create(work)
 # Standalone admission precedes any historical internal observation hooks.
 db <- lw_witness_db()
 snapshot <- ledgr_snapshot_open(db,"lw_witness",verify=TRUE)
 adm <- tryCatch({lw_surface_exp(snapshot);NULL},error=identity)
 ledgr_snapshot_close(snapshot)
 if(inherits(adm,"condition")) {
   results[[w]] <- data.frame(workload=w,stage="experiment admission",state="refused",
    class=paste(class(adm),collapse="/"),message=conditionMessage(adm))
   save(do.call(rbind,results),"outcomes")
   next
 }
 original <- readRDS(file.path("../pin-outcomes-7f65733f/gate",paste0(w,".rds")))
 now <- loop_witnesses[[w]]()
 stopifnot(arm=="pin",setequal(names(original),names(now)))
 for(path in names(original)) {
  stopifnot(setequal(names(original[[path]]),names(now[[path]])))
  for(tab in names(original[[path]])) {
   x <- original[[path]][[tab]];y <- now[[path]][[tab]]
   digest_value <- function(d) if(tab=="prefix_reads") digest::digest(d,algo="sha256") else table_digest(d,tab)
   digests[[length(digests)+1]] <- data.frame(workload=w,path,table=tab,recorded=digest_value(x),
                                            regenerated=digest_value(y),rows=nrow(x))
  }
 }
 save(do.call(rbind,digests),"digests")
 if(any(vapply(digests,function(x) x$recorded!=x$regenerated,TRUE))) stop("Original pin outcome digest did not reproduce")
 attrs <- now$sweep$sweep_attrs
 u <- attrs$value[attrs$attribute=="feature_union"]
 h <- regmatches(attrs$value[attrs$attribute=="feature_union_hash"],regexpr("[0-9a-f]{64}",attrs$value[attrs$attribute=="feature_union_hash"]))
 members <- regmatches(u,gregexpr("[0-9a-f]{64}",u))[[1]]
 stopifnot(length(members)==2,identical(members,sort(unique(members),method="radix")))
 js <- yyjsonr::write_json_str(list(feature_fingerprints=members),opts=yyjsonr::opts_write_json(auto_unbox=TRUE))
 attr(js,"ledgr_canonical_json") <- TRUE
 computed <- digest::digest(js,algo="sha256")
 stopifnot(identical(h,computed))
 bad <- sub(substr(members[1],1,1),if(substr(members[1],1,1)=="a") "b" else "a",members[1],fixed=TRUE)
 stopifnot(bad!=members[1])
 bad_js <- yyjsonr::write_json_str(list(feature_fingerprints=c(bad,members[-1])),
                                 opts=yyjsonr::opts_write_json(auto_unbox=TRUE))
 attr(bad_js,"ledgr_canonical_json") <- TRUE
 guards[[w]] <- data.frame(workload=w,probe="changed union member",detected=digest::digest(bad_js,algo="sha256")!=h)
 stopifnot(guards[[w]]$detected)
 save(do.call(rbind,guards),"guards")
 results[[w]] <- data.frame(workload=w,stage="original sweep and full digest",state="reproduced",
                            class="",message=paste(members,collapse=";"))
 save(do.call(rbind,results),"outcomes")
}
