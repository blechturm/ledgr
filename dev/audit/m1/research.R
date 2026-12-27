source("dev/audit/m1/common.R")
s <- ledgr_snapshot_from_df(constant_bars(list(A = c(10,10,12,11,15,14,18,17,20))))
ex <- experiment(s, function(ctx, params) c(A = params$n))
sw <- ledgr_sweep(ex, ledgr_grid_named(light = list(strategy = list(n = 1)),
  heavy = list(strategy = list(n = 40))), retain = ledgr_sweep_retention("completed"))
p <- ledgr_sweep_returns_panel(sw)
q <- ledgr_return_panel(-p$matrix)
stopifnot(!identical(p$panel_hash, q$panel_hash))
bad <- p
bad$candidate_ids <- rev(p$candidate_ids)
dsr <- function(x, ...) ledgr_dsr(x, effective_trials = 2, ...)
diagnostics <- list(dsr, ledgr_min_track_record, ledgr_effective_trials,
                    function(x, ...) ledgr_k_ratio(x, 252, ...),
                    function(x, ...) ledgr_pbo(x, S = 4, ...))
check <- "--require-refusal" %in% commandArgs(TRUE)
refused <- function(x) tryCatch({force(x); "accepted"}, error = function(e) class(e)[1])
errors <- character()
for (fun in diagnostics) {
  a <- fun(p)
  r <- fun(p, candidates = rev(p$candidate_ids))
  stopifnot(identical(a$metadata$panel$candidate_ids, colnames(p$matrix)),
            identical(r$metadata$panel$candidate_ids, rev(p$candidate_ids)),
            !identical(r$metadata$panel$panel_hash, p$panel_hash))
  result <- refused(b <- fun(bad))
  cat(class(a)[1], "reversed field", result)
  if (result == "accepted") {
    cat(" metadata", b$metadata$panel$candidate_ids, "summary unchanged",
        identical(a$summary, b$summary))
    if ("candidate_ids" %in% names(b$summary)) cat("summary ids", b$summary$candidate_ids[[1]])
    if ("candidate_id" %in% names(b$summary)) cat("row ids", b$summary$candidate_id)
    if (!is.null(a$cases)) cat("cases unchanged", identical(a$cases, b$cases))
  }
  cat("\n")
  if (check && result != "ledgr_invalid_return_panel") errors <- c(errors, class(a)[1])
}
stopifnot(identical(ledgr_min_track_record(p, candidates = "heavy")$summary$candidate_id, "heavy"))
for (field in c("dsr_probability", "min_track_record_length")) {
  is_dsr <- field == "dsr_probability"
  fun <- if (is_dsr) dsr else ledgr_min_track_record
  threshold <- if (is_dsr) 0.5 else 10
  a <- fun(p)
  b <- fun(q)
  print(a$summary[c("candidate_id", field)])
  for (case in c("control","foreign","later","laterNA","laterBlank","firstNA","allBlank",
                 "absent","splice","allForeign")) {
    z <- a
    if (case == "foreign") z <- b
    if (case == "later") z$summary$panel_hash[2] <- q$panel_hash
    if (case == "laterNA") z$summary$panel_hash[2] <- NA_character_
    if (case == "laterBlank") z$summary$panel_hash[2] <- ""
    if (case == "firstNA") z$summary$panel_hash[1] <- NA_character_
    if (case == "allBlank") z$summary$panel_hash[] <- ""
    if (case == "absent") z$summary$panel_hash <- NULL
    if (case == "splice") z$summary[2,] <- b$summary[2,]
    if (case == "allForeign") z$summary$panel_hash[] <- q$panel_hash
    status <- refused(step <- ledgr_objective_diagnostic_threshold(z, field, threshold))
    cat(field, case, status)
    if (status == "accepted") {
      cat(" source", substr(step$evidence_snapshot$source_metadata$panel_hash, 1, 8))
      status2 <- refused(rows <- tibble::as_tibble(ledgr_sweep_filter(sw, ledgr_business_objective(step))))
      cat(" filter", status2)
      if (status2 == "accepted") cat(" heavy", rows$observed_value[2], rows$eligible[2])
      if (case == "control") stopifnot(status2 == "accepted", rows$eligible[2])
      if (case == "foreign") stopifnot(status2 == "ledgr_sweep_filter_diagnostic_source_mismatch")
    }
    cat("\n")
    if (case %in% c("control","foreign")) stopifnot(status == "accepted")
    if (check && !case %in% c("control","foreign","allForeign") &&
        status != "ledgr_invalid_diagnostic_threshold") errors <- c(errors, paste(field, case))
  }
}
ledgr_snapshot_close(s)
if (length(errors)) stop(paste(errors, collapse = ", "))
