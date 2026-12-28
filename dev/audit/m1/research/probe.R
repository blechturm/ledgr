# Additional pre-cut evidence. Run in a fresh installed R session from repository root.
library(ledgr)
source("tests/testthat/helper-data.R")
stopifnot(packageVersion("ledgr") == "0.3.0")
s <- ledgr_snapshot_from_df(constant_bars(list(A = c(10,10,12,11,15,14,18,17,20))))
ex <- ledgr_experiment(s, function(ctx,params) c(A=params$n),
  opening=ledgr_opening(1000), cost_model=ledgr_cost_zero())
sw <- ledgr_sweep(ex, ledgr_grid_named(light=list(strategy=list(n=1)),heavy=list(strategy=list(n=40))),
  retain=ledgr_sweep_retention("completed"))
p <- ledgr_sweep_returns_panel(sw)
ledgr_sweep_save(sw,s,sweep_id="m1")
ledgr_snapshot_close(s)
saved <- ledgr_sweep_open(s,"m1")
stopifnot(identical(ledgr_sweep_returns_panel(saved)$panel_hash,p$panel_hash))
cat("panel",p$panel_hash,"saved and live\n")
q <- ledgr_return_panel(-p$matrix,ts=p$ts_utc)
stopifnot(identical(q$labels,p$labels), identical(q$candidate_ids,p$candidate_ids))
user <- ledgr_return_panel(p$matrix, ts=p$ts_utc)
stopifnot(identical(user$panel_hash,p$panel_hash), q$panel_hash != p$panel_hash)
observe <- function(expr) tryCatch({force(expr); "accepted"}, error=function(e) class(e)[1])
for (panel in list(p,user)) {
  reversed <- ledgr_min_track_record(panel, candidates=c("heavy","light"))$summary
  single <- ledgr_min_track_record(panel,candidates="heavy")$summary
  stopifnot(identical(reversed$candidate_id,c("heavy","light")),
            identical(single$observed_sharpe,reversed$observed_sharpe[1]))
  mutations <- list(reversed=rev(panel$candidate_ids), repeated=c("light","light"),
                    missing=c("light",NA_character_), empty=c("light",""), absent=NULL)
  for (case in names(mutations)) {
    bad <- panel
    bad$candidate_ids <- mutations[[case]]
    cat(panel$source,case,observe(ledgr_min_track_record(bad,candidates="light")),"\n")
  }
}
for (family in c("dsr","min")) {
  fun <- if (family == "dsr") function(x) ledgr_dsr(x,effective_trials=2) else ledgr_min_track_record
  x <- fun(p)
  y <- fun(q)
  numeric_field <- if (family == "dsr") "dsr_probability" else "min_track_record_length"
  for (field in c(numeric_field,"status")) {
    limit <- if (field == "status") x$summary$status[2] else if (family == "dsr") 0.5 else 10
    threshold <- function(z) ledgr_objective_diagnostic_threshold(z,field,limit)
    filter_rows <- function(z) tibble::as_tibble(ledgr_sweep_filter(sw,ledgr_business_objective(threshold(z))))
    control <- filter_rows(x)
    from_saved <- tibble::as_tibble(ledgr_sweep_filter(saved,ledgr_business_objective(threshold(x))))
    stopifnot(identical(control$eligible,from_saved$eligible),
              identical(control$observed_value,from_saved$observed_value),control$eligible[2], identical(threshold(x)$evidence_snapshot$source_metadata$panel_hash,p$panel_hash),
              observe(filter_rows(y)) == "ledgr_sweep_filter_diagnostic_source_mismatch")
    mixed <- x
    mixed$summary[2,] <- y$summary[2,]
    result <- observe(tab <- filter_rows(mixed))
    cat(family,field,"control",control$eligible[2],"splice",result,
        if (result == "accepted") tab$eligible[2], "\n")
    relabeled <- y
    relabeled$summary$panel_hash[] <- p$panel_hash
    status <- observe(foreign <- filter_rows(relabeled))
    cat(family,field,"uniform relabel",status,
        if (status == "accepted") foreign$eligible, "\n")
    z <- x
    for (case in c("later","missing","blank","numeric","opaque","empty")) {
      z$summary <- x$summary
      if (case == "empty") z$summary <- z$summary[0,]
      else z$summary$panel_hash <- switch(case,later=c(p$panel_hash,q$panel_hash),missing=c(p$panel_hash,NA_character_),
        blank=c(p$panel_hash," "),numeric=c(1,1),opaque=c("other","other"))
      cat(family,field,case,"threshold",observe(threshold(z)),"filter",observe(filter_rows(z)),"\n")
    }
    cat("source",threshold(x)$params$source_hash,"criterion",threshold(x)$criterion_hash,
        "objective",ledgr_business_objective(threshold(x))$business_objective_hash,"\n")
  }
}
ledgr_snapshot_close(s)
