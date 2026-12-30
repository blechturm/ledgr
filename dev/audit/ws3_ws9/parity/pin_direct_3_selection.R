# Usage: Rscript --vanilla pin_direct_3_selection.R <pin|integrated|prior> <library> <fresh-prep23/3-output>  (from checkout root)
a <- commandArgs(TRUE)
arm <- a[1]; lib <- normalizePath(a[2], winslash = "/"); out <- a[3]
sha <- c(pin = "7f65733f", integrated = "5bec69a3e", prior = "40343f75")
stopifnot(length(a) == 3, arm %in% names(sha), !dir.exists(out),
  startsWith(out, "E:/ledgr-tmp/pin-port-all/prep23/3/"),
  startsWith(readLines(file.path(lib, if (arm == "pin") "LEDGR_INSTALLED_FROM_COMMIT" else "SOURCE_COMMIT.txt"))[1], sha[[arm]]))
.libPaths(c(lib, .libPaths())); suppressPackageStartupMessages(library(ledgr))
ns <- asNamespace("ledgr")
stopifnot(normalizePath(getNamespaceInfo(ns,"path"),winslash="/") == paste0(lib,"/ledgr"))
dir.create(out,recursive=TRUE)
write <- function(d, f) {
  stopifnot(!any(grepl("[A-Za-z]:[/\\\\]+[Uu]sers[/\\\\]+",unlist(d))))
  write.csv(d,file.path(out,paste0(f,".csv")),row.names=FALSE,na="<missing>")
}
src <- "../pin-src-7f65733f/dev"
load_defs <- function(file, wanted) {
  for (e in parse(file)) if (is.call(e) && identical(e[[1]],as.name("<-")) &&
    is.symbol(e[[2]]) && as.character(e[[2]]) %in% wanted) eval(e, globalenv())
}
load_defs(file.path(src,"bench/v0_2_3_output_freeze/lib.R"),
  c("a0_run_keys","a0_canon","a0_fmt_col","a0_fmt_atomic","a0_flat","a0_str","a0_path_tokens","a0_exclusions","a0_detokenize"))
keys <- c(a0_run_keys,list(wf_folds="fold_seq",wf_scores=c("fold_seq","window","candidate_key","metric_name"),wf_status="status"))
workload <- "s5_walk_forward_costs"
if (arm=="pin") {
  # Only the original outcome. No pin recipe or regenerated pin values.
  data <- readRDS(file.path("../pin-outcomes-7f65733f/gate",paste0(workload,".rds")))$walk_forward
  load_defs("dev/audit/ws3_ws9/parity/pin_capture_probe.R","table_digest")
  write(do.call(rbind,lapply(names(data),function(t)
    data.frame(table=t,rows=nrow(data[[t]]),digest=table_digest(data[[t]],t)))), "recorded_digests")
} else {
  keys$reconciliation <- c("run_id","diagnostic_seq")
  work <- out
  for (f in c("loop_parity","loop_workloads","loop_workloads_slice2","loop_workloads_slice5"))
    load_defs(file.path(src,"lean_core/parity",paste0(f,".R")),
      c("build","lw_witness_db","lw_snapshot","lw_bars","s2_chain","s5_walk_forward_costs"))
  # Keep the exact recipe through ledgr_walk_forward(), including ns$ledgr_fold_list.
  # Replace only collection. Read logical diagnostics publicly and raw economic rows read-only.
  b <- as.list(body(s5_walk_forward_costs))
  at <- which(vapply(b,function(x) is.call(x) && identical(x[[2]],as.name("ids")),TRUE))
  stopifnot(length(at)==1L)
  body(s5_walk_forward_costs) <- as.call(c(b[seq_len(at-1L)],list(quote({
    on.exit(lapply(wf$test_runs,close),add=TRUE,after=FALSE)
    ids <- vapply(wf$test_runs,function(bt) bt$run_id,"")
    stopifnot(length(ids)==2L,!anyDuplicated(ids))
    list(wf_folds=as.data.frame(wf$folds), wf_scores=as.data.frame(wf$scores),
         wf_status=data.frame(status=wf$status,test_run_ids=paste(ids,collapse=",")),
         reconciliation=do.call(rbind,lapply(wf$test_runs,function(bt) as.data.frame(ledgr_results(bt,"reconciliation")))),
         run_diagnostics=do.call(rbind,lapply(wf$test_runs,function(bt) as.data.frame(ledgr_results(bt,"diagnostics")))))
  }))))
  data <- tryCatch(s5_walk_forward_costs(),error=function(e) {
    write(data.frame(class=paste(class(e),collapse="/"),message=conditionMessage(e)),"condition")
    stop(e)
  })
  con <- DBI::dbConnect(duckdb::duckdb(shared_home=FALSE),dbdir=file.path(work,"lw_witness.duckdb"),read_only=TRUE)
  for (t in intersect(setdiff(names(keys),c("run_diagnostics","reconciliation")),DBI::dbListTables(con))) {
    d <- DBI::dbReadTable(con,t)
    data[[t]] <- d[d$run_id %in% data$wf_folds$test_run_id,,drop=FALSE]
  }
  DBI::dbDisconnect(con,shutdown=TRUE)
  for (t in names(data)) data[[t]] <- a0_canon(data[[t]],t,keys[[t]])
}
folds <- data$wf_folds; scores <- data$wf_scores
stopifnot(nrow(folds)==2, !anyDuplicated(folds$test_run_id))
write(folds,"folds")
write(scores,"scores")
fields <- list(wf_folds=c("scheme","train_start_utc","train_end_utc","test_start_utc","test_end_utc",
  "train_scoring_start_utc","test_scoring_start_utc","opening_state_policy","status","selection_source"),
  wf_scores=c("metric_value","n_trades","status","stop_reason","affected_instrument_ids","valuation_state",
    "frozen_instrument_sessions","max_frozen_equity_weight","frozen_at_end_value","assumed_terminal_outcomes","error_class","error_msg","execution_seed"),
  wf_status="status",runs=c("status","snapshot_id","error_msg"),run_telemetry=c("status","pulse_count","decision_pulse_count","scheduled_skip_count"),
  reconciliation=NULL,run_diagnostic_implicit=NULL,run_completion=NULL,ledger_events=NULL,equity_curve=NULL,run_diagnostics=NULL,run_diagnostic_summary=NULL,run_diagnostic_coverage="logical_count")
rows <- schema <- list()
for (t in names(data)) {
  d <- data[[t]]
  types <- attr(d,"a0_types")
  schema[[t]] <- data.frame(table=t,field=names(d),type=types,rows=nrow(d))
  if (!nrow(d) || !t %in% names(fields)) next
  if (t=="wf_scores") {
    labels <- ifelse(d$window=="train",d$candidate_label,"test_run")
    stopifnot(all(labels %in% c("small","large","test_run")))
    key <- paste(d$fold_seq,d$window,labels,d$metric_name,sep=";")
  } else if (t=="wf_status") key <- "session"
  else if (t=="wf_folds") key <- d$fold_seq
  else {
    i <- match(d$run_id,folds$test_run_id); stopifnot(!anyNA(i))
    key <- do.call(paste,c(list(folds$fold_seq[i]),as.list(d[setdiff(keys[[t]],"run_id")]),list(sep=";")))
  }
  stopifnot(!anyDuplicated(key))
  cols <- if(is.null(fields[[t]])) setdiff(names(d),c("run_id","event_id","summary_hash")) else intersect(names(d),fields[[t]])
  if (t=="run_diagnostics") {
    cols <- setdiff(cols,c("detail","detail_json","feature_identity","feature_identity_json"))
    if (arm=="pin") {
      stopifnot(all(is.na(d$feature_identity_json)))
      for (i in seq_len(nrow(d))) {
        z <- jsonlite::fromJSON(d$detail_json[i],simplifyVector=FALSE)
        if (!length(z)) next
        stopifnot(d$stage[i]=="reconciliation")
        for (j in names(z)) rows[[length(rows)+1L]] <- data.frame(workload,path="walk_forward",
          table="reconciliation",key=key[i],field=j,value=a0_fmt_atomic(z[[j]]),missing=is.na(z[[j]]),type=class(z[[j]])[1])
      }
    } else stopifnot(all(d$feature_identity=="N"),all(d$detail %in% c("N","L4:list[0]()")))
    rows[[length(rows)+1L]] <- data.frame(workload,path="walk_forward",table=t,key,field="feature_identity",
      value=NA_character_,missing=TRUE,type=if(arm=="pin") "JSON" else "list")
  }
  if (t=="reconciliation") cols <- setdiff(cols,c("diagnostic_seq","ts_utc"))
  if (t=="wf_scores") {
    map <- c(completion_status="intended_terminal_status",requested_start_utc="intended_start_utc",
      requested_end_utc="intended_end_utc",achieved_start_utc="achieved_start_utc",achieved_end_utc="achieved_end_utc",
      last_fully_valued_ts_utc="last_fully_valued_ts_utc",last_executed_ts_utc="last_executed_ts_utc",
      complete_performance="complete_performance",affected_exposure="affected_exposure",
      affected_exposure_ts_utc="affected_exposure_ts_utc",affected_exposure_basis="affected_exposure_basis")
    if (arm=="pin") {
      comp <- lapply(d$completion_json,jsonlite::fromJSON,simplifyVector=FALSE)
      for (j in names(map)) {
        v <- vapply(comp,function(x) {
          stopifnot(map[[j]] %in% names(x))
          y <- x[[map[[j]]]]
          if(is.null(y)) NA_character_ else a0_fmt_atomic(y)
        },"")
        rows[[length(rows)+1L]] <- data.frame(workload,path="walk_forward",table=t,key,
          field=j,value=v,missing=is.na(v),type="JSON scalar")
      }
    } else cols <- c(cols,names(map),"completion_evidence_available","assumptions_available")
  }
  for (j in cols) rows[[length(rows)+1L]] <- data.frame(workload,path="walk_forward",table=t,key,field=j,
    value=d[[j]],missing=is.na(d[[j]]),type=types[match(j,names(d))])
}
for(i in seq_len(nrow(folds))) {
  z <- scores[scores$fold_seq==folds$fold_seq[i] & scores$window=="train" &
    scores$candidate_key==folds$selected_candidate_key[i] & scores$metric_name=="sharpe_ratio",]
  stopifnot(nrow(z)==1L)
  rows[[length(rows)+1L]] <- data.frame(workload,path="walk_forward",table="winner",key=folds$fold_seq[i],
    field="candidate_label",value=z$candidate_label,missing=FALSE,type="character")
}
write(do.call(rbind,schema),"schema")
write(do.call(rbind,rows),"endpoints")
