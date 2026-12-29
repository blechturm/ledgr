# Rscript --vanilla counts.R <output.csv>. Installed arm only. No timing claims.
library(ledgr)
folder <- dirname(normalizePath(sub("^--file=", "", grep("^--file=",commandArgs(),value=TRUE)[1])))
source(file.path(folder,"../timing/protocols/cut52-helpers-1/workloads.R"))
ns <- asNamespace("ledgr")
stopifnot(file.exists(file.path(getNamespaceInfo(ns,"path"),"Meta","package.rds")))
targets <- c("strategy_preflight","strategy_source_info","strategy_register","register_strategy_fn",
             "function_fingerprint","strategy_spec","strategy_prepare_definition","strategy_tier1_package",
             "strategy_check","strategy_requirements","strategy_verify_providers","strategy_admit",
             "strategy_build","strategy_digest","strategy_evidence","strategy_recover",
             "strategy_validate_identity","candidate_strategy_check","strategy_check_row",
             "strategy_parse_definition","strategy_identity","strategy_recover_function",
             "strategy_extract_fetch","strategy_signature","strategy_schedule_inner",
             "snapshot_info","snapshot_ensure_verified","snapshot_hash","snapshot_connection",
             "strategy_provenance","store_assert_current","store_read_markers","run_store_open",
             "sweep_storage_candidate_rows","sweep_storage_json","sweep_storage_validate_candidate_identity",
             "sweep_storage_validate_risk_identity","sweep_reconstruct","sweep_reconstruct_risk_identity",
             "sweep_provenance","sweep_candidate_execution","parallel_worker_setup",
             "walk_forward_candidate_key","candidate_reproduction_key","promotion_identity_check",
             "fold_envelope","deparse_one","json_read_nested","json_read_config")
ws87 <- "ledgr_sweep_strategy" %in% getNamespaceExports("ledgr")
if (ws87) targets <- c(targets, "candidate_summary_record", "run_completion_validate",
                        "sweep_strategy_record", "bar_axis", "availability_session_source")
targets <- intersect(paste0("ledgr_",targets),ls(ns,all.names=TRUE))
counts <- setNames(integer(length(targets)),targets)
for (name in targets) {
  hook <- substitute(counts[label] <<- counts[label]+1L,list(label=name))
  invisible(trace(name,hook,where=ns,print=FALSE))
}
measure <- function(op,expr) {
  before <- counts
  force(expr)
  delta <- counts - before
  data.frame(operation=op,fn=names(delta),calls=as.integer(delta))
}
book <- cut45_book(10L,252L)
s <- ledgr_snapshot_from_df(book,snapshot_id="speed",price_basis="split_adjusted",db_path=tempfile(fileext=".duckdb"))
run <- function(id) ledgr_run(ex,params=list(goal=1L),seed=42,run_id=id)
grid <- data.frame(goal=1:8)
folds <- ledgr_folds_rolling("2020-01-01","2020-03-30",train_window="30 days",test_window="30 days")
report <- rbind(
  measure("preflight",ledgr::ledgr_strategy_preflight(cut52_plain)),
  measure("construct",ex <- cut52_make(s,"plain",TRUE)),
  measure("run",close(run("source"))),
  measure("repeat",close(run("source"))),
  measure("inspect",ledgr_run_strategy(s,"source")),
  measure("trust",ledgr_run_strategy(s,"source",trust=TRUE)),
  measure("sweep_single",ledgr_sweep(ex,grid[1,,drop=FALSE],seed=42,stop_on_error=TRUE)),
  measure("sweep1",sw <- ledgr_sweep(ex,grid,seed=42,stop_on_error=TRUE)),
  measure("sweep2",sw2 <- ledgr_sweep(ex,grid,workers=2L,seed=42,stop_on_error=TRUE)),
  measure("save",ledgr_sweep_save(sw,s,sweep_id="saved")),
  measure("open",saved <- ledgr_sweep_open(s,"saved")),
  measure("select",chosen <- ledgr_candidate(saved,1L)),
  measure("promote",close(ledgr_promote(ex,chosen,run_id="promoted"))),
  measure("walk",wf <- ledgr_walk_forward(ex,grid[2:4,,drop=FALSE],folds,ledgr_rule_argmax("annualized_return"))))
invisible(lapply(wf$test_runs, function(run) if (inherits(run, "ledgr_backtest")) close(run)))
if (ws87) {
  report <- rbind(report,
    measure("sweep_inspect", ledgr_sweep_strategy(s, "saved")),
    measure("sweep_trust", ledgr_sweep_strategy(s, "saved", trust = TRUE)),
    measure("promotion_repeat", close(ledgr_promote(ex, chosen, run_id = "promoted"))))
}
# Compare stored UTF-8 bytes for the same eight rows. Exclude database
# allocation, row metadata and unrelated parent fields from this projection.
con <- ledgr:::get_connection(s)
rows <- DBI::dbGetQuery(con, paste("SELECT provenance_json FROM sweep_candidates",
                                  "WHERE sweep_id = 'saved' ORDER BY candidate_row"))
parent <- DBI::dbGetQuery(con, "SELECT * FROM sweeps WHERE sweep_id = 'saved'")
stopifnot(nrow(rows)==8L,nrow(parent)==1L)
bytes <- function(x) sum(nchar(enc2utf8(x),type="bytes"))
fields <- intersect(c("strategy_source","strategy_identity_json"), names(parent))
cat("Stored bytes: provenance",bytes(rows$provenance_json),"parent source and identity",
    sum(vapply(parent[fields],bytes,0)),"fields",length(fields),"\n")
if ("ledgr_strategy_check" %in% targets) {
  calls <- function(op,fn) {
    value <- report$calls[report$operation==op & report$fn==paste0("ledgr_",fn)]
    stopifnot(length(value)==1L)
    value
  }
  if (ws87) {
    stopifnot(calls("sweep_inspect","strategy_parse_definition")==0L,
              calls("sweep_inspect","strategy_requirements")==0L,
              calls("sweep_trust","strategy_parse_definition")==1L,
              calls("sweep_trust","strategy_build")==1L,
              calls("promotion_repeat","candidate_summary_record")==nrow(sw)+1L,
              calls("promotion_repeat","run_completion_validate")==1L,
              calls("promotion_repeat","strategy_check")==1L,
              calls("promotion_repeat","fold_envelope")==0L)
    prior <- read.csv(file.path(folder,"counts-86.csv"))
    shared <- report[report$operation %in% prior$operation & report$fn %in% prior$fn,]
    rownames(shared) <- NULL
    stopifnot(identical(shared, prior))
  }
  stopifnot(length(fields)==2L,calls("construct","strategy_admit")==1L,
            calls("inspect","strategy_parse_definition")==0L,
            calls("trust","strategy_parse_definition")==1L,
            calls("walk","strategy_check")==1L+2L*length(Filter(Negate(is.null), wf$test_runs)),
            calls("save","strategy_check_row")==nrow(sw),
            calls("open","strategy_check_row")==nrow(sw),
            calls("select","candidate_strategy_check")==1L,
            calls("promote","candidate_strategy_check")==1L,
            calls("promote","strategy_check")==1L)
} else stopifnot(!length(fields))
ledgr_snapshot_close(s)
stopifnot(all(sw$status=="DONE"),identical(sw$final_equity,sw2$final_equity),
          counts["ledgr_fold_envelope"]>=10,counts["ledgr_store_assert_current"]>0,
          report$calls[report$fn=="ledgr_strategy_preflight" & report$operation=="preflight"]==1L)
write.csv(report,commandArgs(TRUE)[1],row.names=FALSE)
cat("COUNTS PASS\n")
