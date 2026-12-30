# Usage: Rscript --vanilla <this script> <new output directory>
a <- commandArgs(TRUE); out <- a[1L]; stopifnot(!file.exists(out)); dir.create(out, recursive=TRUE)
out <- normalizePath(out,winslash="/")
proto <- "dev/audit/ws3_ws9/protocol_draft/ws9-verified-open-1"
reg <- "E:/ledgr-tmp/night-prep/30/inputs.csv"; inputs <- read.csv(reg)
e <- new.env(); sys.source(file.path(proto,"workloads.R"),e)
reserve <- function(label, ordinal) {
  p <- file.path(out,label,paste0("attempt-",ordinal)); dir.create(file.path(p,"protocol"),recursive=TRUE)
  file.copy(file.path(proto,c("workloads.R","protocol.md","matrix.csv","thresholds.csv")),file.path(p,"protocol"))
  write.csv(data.frame(key=c("protocol_source","label","attempt","status"), value=c(proto,label,ordinal,"running")),file.path(p,"session.csv"),row.names=FALSE)
  p
}
results <- list()
expect <- function(name, expr, reason="PASS") {
  actual <- tryCatch({force(expr);"PASS"},error=function(err) class(err)[1L])
  stopifnot(identical(actual,reason)); results[[name]] <<- data.frame(case=name,result=actual); cat(name,actual,"\n")
}
cal_out <- file.path(out,"calibration")
e$verified_open_issue_receipt(reg,inputs,proto,"calibration",cal_out)
stopifnot(!dir.exists(file.path(cal_out,"attempt-1")))
expect("reissue_pending_attempt",e$verified_open_issue_receipt(reg,inputs,proto,"calibration",cal_out),"simpleError")
cal <- reserve("calibration","1")
expect("own_attempt",e$verified_open_require_receipt(reg,inputs,file.path(cal,"protocol")))
for (pair in list(c("comparison","2"),c("calibration","2"),c("comparison","1"))) {
  dest <- reserve(pair[1L],pair[2L])
  file.copy(e$verified_open_receipt_path(cal),e$verified_open_receipt_path(dest))
  expect(paste(pair,collapse="_"),e$verified_open_require_receipt(reg,inputs,file.path(dest,"protocol")),"verified_open_preflight_attempt_mismatch")
}
gap <- file.path(out,"gaps","comparison"); dir.create(file.path(gap,"attempt-1"),recursive=TRUE); dir.create(file.path(gap,"attempt-3"))
r <- e$verified_open_issue_receipt(reg,inputs,proto,"comparison",gap)
stopifnot(r$attempt$ordinal=="4", !dir.exists(r$attempt$path)); cat("ordinal_gap_predicts_4 PASS\n")
source("dev/bench/timing/protocol.R")
stopifnot(identical(timing_new_attempt(gap), r$attempt$path)); cat("frozen_harness_reserves_predicted_4 PASS\n")
# Use the nine-case record's committed protocol and harness for shared validation.
base <- "E:/ledgr-tmp/night-prep/30/third-no-harness-pairs/separate_ordinals"
cmp <- file.path(base,"comparison","attempt-2"); aa <- file.path(base,"calibration","attempt-1")
checker <- "dev/audit/ws3_ws9/protocol_draft/ws9-verified-open-1-check-pairs.R"
check <- function(extra=FALSE) {
  z <- new.env(); z$commandArgs <- function(trailingOnly=FALSE) if(trailingOnly)
    if(extra) c(cmp,file.path(aa,"observations"), "5bec69a3e7e5846789bbb221d46d12dae865450d",aa) else c(cmp,"5bec69a3e7e5846789bbb221d46d12dae865450d",aa) else paste0("--file=",checker)
  z$source <- function(file) {target <- parent.frame(); sys.source(file,target); target$protocol <- "E:/ledgr-tmp/night-prep/30/third-no-harness-pairs/protocols/ws9-verified-open-1"}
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
