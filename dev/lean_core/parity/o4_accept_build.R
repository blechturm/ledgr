# Builds the cut18 acceptance table for the O4 rerun (LDG-3292; Cut 28
# amendment_ws49b (2)): the four R1 risk refusals whose condition call field
# names ledgr_apply_risk_plan() instead of the merged helpers, accepted in
# each debug mode, scoped to error/fields/call. Loads no ledgr and reads no
# candidate output: each row's old value is the helper the decision names,
# checked against the pin's record here, and the digest is that of the
# transformed record (a candidate passes the scoped comparison only when it
# is identical to it).
#
#   Rscript o4_accept_build.R --records=<pin outcomes dir> --out=<csv>
argv <- commandArgs(TRUE)
arg <- function(n) sub(paste0("^--", n, "="), "", grep(paste0("^--", n, "="), argv, value = TRUE)[[1L]])
pin <- readRDS(file.path(arg("records"), "cut18", "cut18_pin.rds"))
cases <- c("R1|max_weight_equity_negative" = "ledgr_risk_context_equity",
           "R1|max_weight_equity_na" = "ledgr_risk_context_equity",
           "R1|max_weight_price_zero_on_target" = "ledgr_apply_risk_step_max_weight",
           "R1|order_max_weight_first_bad_price" = "ledgr_apply_risk_step_max_weight")
merged <- "ledgr_apply_risk_plan"
rows <- list()
for (k in names(cases)) {
  rec <- pin[[k]]
  if (!identical(rec$error$fields$call, cases[[k]])) stop("the record's call for ", k, " is not ", cases[[k]], call. = FALSE)
  t <- rec
  t$error$fields$call <- merged
  for (d in c("d0", "d1")) {
    rows[[length(rows) + 1L]] <- data.frame(kind = "cut18", key = d, path = k, table = "", authority = "RISK_MERGE_CALL",
      candidate_sha256 = digest::digest(t, algo = "sha256"),
      rules = sprintf("error/fields/call|path_map|%s>%s|RISK_MERGE_CALL", cases[[k]], merged),
      description = sprintf("the refusal's condition call names %s() instead of the merged %s (deletion-readiness seed v2 Section 4.3; amendment_ws49b (2)); class, message, payload and parent unchanged",
                            merged, cases[[k]]), stringsAsFactors = FALSE)
  }
}
out <- do.call(rbind, rows)
utils::write.csv(out, arg("out"), row.names = FALSE)
cat(nrow(out), "cut18 acceptances\n")
