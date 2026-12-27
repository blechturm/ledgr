# Use a fresh temporary comparison file. Record once on Cut 59, compare on Cut 60.
args <- commandArgs(TRUE)
stopifnot(length(args)==2L,args[1] %in% c("record","compare"))
out <- args[2]
if (args[1]=="record") stopifnot(!file.exists(out)) else stopifnot(file.exists(out))
source("dev/audit/m1/research/probe.R")
valid <- list()
for (fun in list(function(x) ledgr_dsr(x,effective_trials=2),ledgr_min_track_record)) {
  for (candidate in list(p,user,ledgr_sweep_returns_panel(saved))) {
    d <- fun(candidate)
    dsr <- inherits(d,"ledgr_dsr")
    for (column in c(if (dsr) "dsr_probability" else "min_track_record_length","status")) {
      limit <- if (column=="status") d$summary$status[2] else if (dsr) .5 else 10
      step <- ledgr_objective_diagnostic_threshold(d,column,limit)
      obj <- ledgr_business_objective(step)
      rows <- tibble::as_tibble(ledgr_sweep_filter(saved,obj))
      valid[[length(valid)+1L]] <- list(snapshot=step$evidence_snapshot,
        criterion=step$criterion_hash,objective=obj$business_objective_hash,
        values=d$summary[[column]],observed=rows$observed_value,eligible=rows$eligible)
    }
  }
}
for(i in c(1L,2L,7L,8L)) stopifnot(identical(valid[[i]],valid[[i+2]]),identical(valid[[i]],valid[[i+4]]))
if (args[1]=="record") saveRDS(valid,out) else stopifnot(identical(valid,readRDS(out)))
cat("valid snapshots, identities, scores and eligibility match across 12 controls\n")
