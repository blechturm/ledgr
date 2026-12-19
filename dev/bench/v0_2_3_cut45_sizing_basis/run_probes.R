# Cut 45, LDG-3354: rerun the sizing-basis RFC probes on an installed build.
# Usage: Rscript run_probes.R <library> <checkout root>
# The probes are dev/spikes/portfolio-sizing-basis/probe.R and
# response_review_probe.R, unchanged. Case 1 of probe.R calls NMOF::minvar;
# NMOF is not a ledgr dependency. When it is not installed, plain_minvar is
# replaced by the same long-only minimum-variance problem solved with
# quadprog (in Suggests), and the substitution is printed (Cut 45 decision
# (11)). Synthetic data and temporary stores only.
args <- commandArgs(trailingOnly = TRUE)
stopifnot(length(args) == 2L)
.libPaths(c(args[[1L]], .libPaths()))
setwd(args[[2L]])
suppressPackageStartupMessages(library(ledgr))
cat("ledgr", format(utils::packageVersion("ledgr")), "from", find.package("ledgr"), "\n")

e <- new.env()
forms <- parse("dev/spikes/portfolio-sizing-basis/probe.R")
for (i in seq_len(length(forms) - 1L)) eval(forms[[i]], e)
if (requireNamespace("NMOF", quietly = TRUE)) {
  cat("Case 1 solver: NMOF::minvar as written\n")
} else {
  cat("Case 1 solver: NMOF not installed; quadprog long-only minimum variance substituted\n")
  e$plain_minvar <- function(ctx, params) {
    returns <- ledgr_history_matrix(
      ctx, feature = "return_1", lookback = params$lookback, min_instruments = 2L
    )
    if (!ledgr_passed_warmup(returns)) return(ctx$hold())
    n <- ncol(returns)
    solution <- quadprog::solve.QP(
      Dmat = 2 * stats::cov(returns), dvec = rep(0, n),
      Amat = cbind(rep(1, n), diag(n)), bvec = c(1, rep(0, n)), meq = 1L
    )$solution
    weights <- ledgr_align_weights(pmax(solution, 0), returns)
    ledgr_target_rebalance(ctx, weights = weights, invest_fraction = params$invested)
  }
  environment(e$plain_minvar) <- e
}
e$main()

source("dev/spikes/portfolio-sizing-basis/response_review_probe.R", echo = FALSE)
