# Constructor-only companion to the economic reversal in research/probe.R.
library(ledgr)
x <- c(0, .02, -.01, .04, -.01, .03, -.01, .03)
p <- ledgr_return_panel(cbind(long=x, opposite=-x))
q <- ledgr_return_panel(-p$matrix)
stopifnot(identical(p$labels,q$labels), p$panel_hash != q$panel_hash)
failures <- character()
for (d in list(ledgr_dsr(p), ledgr_dsr(p,effective_trials=2), ledgr_min_track_record(p))) {
  dsr <- inherits(d,"ledgr_dsr")
  clustered <- dsr && !is.null(d$metadata$cluster)
  for (field in c(if (dsr) "dsr_probability" else "min_track_record_length","status")) {
    limit <- if (field == "status") d$summary$status[1] else if (dsr) 0.5 else 10
    threshold <- function(z) ledgr_objective_diagnostic_threshold(z,field,limit)
    valid <- threshold(d)
    stopifnot(identical(valid$evidence_snapshot$source_metadata$panel_hash,p$panel_hash))
    if (clustered) {
      stopifnot(all(d$metadata$cluster$summary$panel_hash == p$panel_hash))
      nested <- d
      nested$metadata$cluster$summary$panel_hash[] <- q$panel_hash
      other <- threshold(nested)
      stopifnot(identical(valid$evidence_snapshot,other$evidence_snapshot),
                identical(valid$criterion_hash,other$criterion_hash),
                identical(ledgr_business_objective(valid)$business_objective_hash,
                          ledgr_business_objective(other)$business_objective_hash))
    }
    for (mutation in c("absent","foreign","partial","malformed","rows","duplicate","matrix","blank","na","number",
                       "no_hash","no_metadata","partial_metadata","partial_panel","duplicate_metadata",
                       "duplicate_panel","bad_metadata","bad_panel")) {
      z <- d
      if (mutation == "rows") z$summary$panel_hash[] <- q$panel_hash
      if (mutation == "absent") z$metadata$panel <- NULL
      if (mutation == "foreign") z$metadata$panel$panel_hash <- q$panel_hash
      if (mutation == "malformed") z$metadata$panel$panel_hash <- rep(p$panel_hash,2)
      if (mutation == "partial") names(z$metadata$panel)[names(z$metadata$panel)=="panel_hash"] <- "panel_hash_other"
      if (mutation == "no_hash") z$metadata$panel$panel_hash <- NULL
      if (mutation == "no_metadata") z$metadata <- NULL
      if (mutation == "partial_metadata") names(z)[names(z)=="metadata"] <- "metadata_other"
      if (mutation == "partial_panel") names(z$metadata)[names(z$metadata)=="panel"] <- "panel_other"
      if (mutation == "duplicate_metadata") z <- structure(c(z,list(metadata=d$metadata)),class=class(d))
      if (mutation == "duplicate_panel") z$metadata <- c(z$metadata,list(panel=d$metadata$panel))
      if (mutation == "bad_metadata") z$metadata <- "invalid"
      if (mutation == "bad_panel") z$metadata$panel <- "invalid"
      if (mutation == "duplicate") z$metadata$panel <- c(z$metadata$panel,list(panel_hash=p$panel_hash))
      if (mutation == "matrix") z$metadata$panel$panel_hash <- matrix(p$panel_hash)
      if (mutation == "blank") z$metadata$panel$panel_hash <- " "
      if (mutation == "na") z$metadata$panel$panel_hash <- NA_character_
      if (mutation == "number") z$metadata$panel$panel_hash <- 1
      status <- tryCatch({
        value <- threshold(z)
        if (identical(value$evidence_snapshot,valid$evidence_snapshot)) "same" else "changed"
      }, error=function(e) {
        if (inherits(e,"ledgr_invalid_args") && inherits(e,"ledgr_invalid_diagnostic_threshold"))
          "ledgr_invalid_diagnostic_threshold" else "unexpected condition"
      })
      cat(class(d)[1],if (clustered) "clustered" else "direct",field,mutation,status,"\n")
      if (status != "ledgr_invalid_diagnostic_threshold") failures <- c(failures,mutation)
    }
  }
}
if ("--require-refusal" %in% commandArgs(TRUE)) stopifnot(!length(failures))
