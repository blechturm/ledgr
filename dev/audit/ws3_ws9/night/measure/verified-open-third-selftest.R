# Usage: Rscript --vanilla <this script> <new output directory>
a <- commandArgs(TRUE); out <- a[1L]; stopifnot(!file.exists(out)); dir.create(out, recursive=TRUE)
out <- normalizePath(out,winslash="/")
repo <- normalizePath(".", winslash = "/")
proto_source <- "dev/audit/ws3_ws9/protocol_draft/ws9-verified-open-1"
proto <- file.path(repo, proto_source)
reg <- "E:/ledgr-tmp/night-prep/30/inputs.csv"; inputs <- read.csv(reg)
e <- new.env(); sys.source(file.path(proto,"workloads.R"),e)
reserve <- function(dir, label, ordinal, source = proto_source) {
  p <- file.path(dir,paste0("attempt-",ordinal)); dir.create(file.path(p,"protocol"),recursive=TRUE)
  file.copy(file.path(proto,c("workloads.R","protocol.md","matrix.csv","thresholds.csv")),file.path(p,"protocol"))
  write.csv(data.frame(key=c("protocol_source","label","attempt","status"), value=c(source,label,ordinal,"running")),file.path(p,"session.csv"),row.names=FALSE)
  p
}
results <- list()
expect <- function(name, expr, reason="PASS") {
  actual <- tryCatch({force(expr);"PASS"},error=function(err) class(err)[1L])
  stopifnot(identical(actual,reason)); results[[name]] <<- data.frame(case=name,result=actual); cat(name,actual,"\n")
}
cal_out <- file.path(out,"calibration")
other_out <- file.path(out,"elsewhere","calibration")
cmp_out <- file.path(out,"comparison")
issue <- function(dir, label, registry = reg, protocol = proto)
  e$verified_open_issue_receipt(registry, protocol, label, dir, repo)
check_receipt <- function(attempt, receipt, registry = reg)
  e$verified_open_require_receipt(registry, file.path(attempt,"protocol"), receipt)
receipt <- issue(cal_out, "calibration")
elsewhere <- issue(other_out, "calibration")
cal <- reserve(cal_out, "calibration", "1")
expect("interrupted_A_after_B", check_receipt(cal, elsewhere), "verified_open_preflight_attempt_mismatch")
expect("another_out", check_receipt(reserve(other_out,"calibration","1"), receipt), "verified_open_preflight_attempt_mismatch")
expect("copied_calibration_for_comparison_2", check_receipt(reserve(cmp_out,"comparison","2"), receipt), "verified_open_preflight_attempt_mismatch")
expect("another_label", check_receipt(reserve(cal_out,"comparison","3"), receipt), "verified_open_preflight_attempt_mismatch")
expect("same_out_retry", check_receipt(reserve(cal_out,"calibration","2"), receipt))
expect("missing_receipt", check_receipt(cal, ""), "verified_open_preflight_missing")
setwd(out)
expect("outside_checkout", check_receipt(cal, receipt))
setwd(repo)
alternate <- file.path(out, "other-registry.csv")
file.copy(reg, alternate)
expect("another_registry", check_receipt(cal, receipt, alternate), "verified_open_preflight_registry_mismatch")
calc <- file.path(out,"metadata.csv")
store <- file.path(out,"tiny.duckdb")
stopifnot(file.copy(inputs$path[1L], store))
inputs$path[1L] <- store
write.csv(inputs, calc, row.names=FALSE)
meta <- issue(cal_out,"calibration",calc)
mtime <- file.info(store)$mtime
stopifnot(Sys.setFileTime(store, mtime - 60))
expect("mtime_only", check_receipt(cal,meta,calc), "verified_open_preflight_store_mismatch")
stopifnot(file.copy(read.csv(reg)$path[1L], store, overwrite=TRUE))
meta <- issue(cal_out,"calibration",calc)
mtime <- file.info(store)$mtime
cat("extra",file=store,append=TRUE)
stopifnot(Sys.setFileTime(store,mtime))
expect("size_changed", check_receipt(cal,meta,calc), "verified_open_preflight_store_mismatch")
cat("\n",file=calc,append=TRUE)
expect("registry_changed", check_receipt(cal,meta,calc), "verified_open_preflight_registry_mismatch")
moved <- file.path(out,"moved-protocol"); dir.create(moved)
file.copy(list.files(proto,full.names=TRUE),moved)
other_protocol <- issue(cal_out,"calibration",protocol=moved)
expect("other_protocol", check_receipt(cal,other_protocol), "verified_open_preflight_protocol_mismatch")
writeLines(receipt,file.path(out,"public-receipt.txt"))
# Use the nine-case record's committed protocol and harness for shared validation.
base <- "E:/ledgr-tmp/night-prep/30/fourth-pairs/separate_ordinals"
cmp <- file.path(base,"comparison","attempt-2"); aa <- file.path(base,"calibration","attempt-1")
checker <- "dev/audit/ws3_ws9/protocol_draft/ws9-verified-open-1-check-pairs.R"
check <- function(extra=FALSE) {
  z <- new.env(); z$commandArgs <- function(trailingOnly=FALSE) if(trailingOnly)
    if(extra) c(cmp,file.path(aa,"observations"), "5bec69a3e7e5846789bbb221d46d12dae865450d",aa) else c(cmp,"5bec69a3e7e5846789bbb221d46d12dae865450d",aa) else paste0("--file=",checker)
  z$source <- function(file) {target <- parent.frame(); sys.source(file,target); target$protocol <- "E:/ledgr-tmp/night-prep/30/fourth-pairs/protocols/ws9-verified-open-1"}
  z$quit <- function(save,status) z$code <- status
  capture.output(eval(parse(checker),z)); z$code
}
Sys.setenv(GIT_DIR=sub("^gitdir: ","",readLines(".git")),GIT_WORK_TREE=normalizePath(".",winslash="/"))
files <- list.files(file.path(cmp,"observations"),full.names=TRUE)
original <- lapply(files,read.csv)
for(i in seq_along(files)) {
  x <- original[[i]]; if(x$cell=="sharadar_default" && x$arm=="candidate") x$peak_bytes <- 2e6
  write.csv(x,files[i],row.names=FALSE)
}
stopifnot(check()==1L); cat("own_peaks MISS\n")
for(kind in c("calibration","previous_comparison","missing_identity")) {
  if(kind=="calibration") dir.create(file.path(aa,"observations"),showWarnings=FALSE)
  for(i in seq_along(files)) {
    x <- original[[i]]
    if(kind=="calibration") {x$attempt <- aa; x$label <- "calibration"; x$attempt_ordinal <- 1L}
    if(kind=="previous_comparison") {x$attempt <- sub("attempt-2$","attempt-1",cmp); x$attempt_ordinal <- 1L}
    if(kind=="missing_identity") x <- x[setdiff(names(x),c("attempt","label","attempt_ordinal"))]
    write.csv(x,files[i],row.names=FALSE)
    if(kind=="calibration") write.csv(x,file.path(aa,"observations",basename(files[i])),row.names=FALSE)
  }
  stopifnot(check()==2L); cat(kind,"SIDECARS_REFUSED\n")
}
stopifnot(check(extra=TRUE)==2L)
for(i in seq_along(files)) write.csv(original[[i]],files[i],row.names=FALSE)
stopifnot(check()==0L)
write.csv(do.call(rbind,results),file.path(out,"receipts.csv"),row.names=FALSE)
writeLines(cal,file.path(out,"public-attempt.txt"))
