# Parameterized feature map routes: direct run and promoted feature-grid candidate.
# Usage: Rscript --vanilla make3.R <db_path>
suppressPackageStartupMessages(library(ledgr))
Sys.setenv(TZ = "UTC")
db <- commandArgs(TRUE)[1]
s <- ledgr_snapshot_open(db, "main")
st <- function(ctx, params) { t <- ctx$flat(); t[] <- 1; t }
exp <- ledgr_experiment(s, st,
  features = ledgr_feature_map(signal = ledgr_ind_sma(ledgr_param("n")),
                               band = ledgr_ind_ttr("BBands", "close", output = "dn", n = 4)),
  opening = ledgr_opening(10000), cost_model = ledgr_cost_zero())
r <- tryCatch({ close(ledgr_run(exp, feature_params = list(n = 2L), run_id = "i_param_map")); "returned" },
              error = function(e) conditionMessage(e))
cat("i_param_map:", r, "\n")
grid <- ledgr_grid_named(two = list(strategy = list(), feature = list(n = 2L)),
                         four = list(strategy = list(), feature = list(n = 4L)))
sw <- ledgr_sweep(exp, grid)
cand <- ledgr_candidate(sw, 2L)
r <- tryCatch({ close(ledgr_promote(exp, cand, run_id = "i_promoted_param")); "returned" },
              error = function(e) conditionMessage(e))
cat("i_promoted_param:", r, "\n")
for (id in c("i_param_map", "i_promoted_param")) {
  info <- ledgr_run_info(s, id)
  cat(id, "defs:", paste(vapply(info$config$features$defs, `[[`, "", "id"), collapse = ","),
      " alias_map:", paste(deparse(info$config$alias_map), collapse = " "),
      " feature_params:", paste(deparse(info$config$feature_params), collapse = " "), "\n")
}
ledgr_snapshot_close(s)
