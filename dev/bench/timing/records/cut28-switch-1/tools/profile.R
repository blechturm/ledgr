# LDG-3292 item 9 step 3: per-stage profile of one committed run (untimed by
# the harness; Rprof attribution plus direct wall clocks). One fresh process
# per arm and shape, the cut28-switch-1 crossover workload.
# Usage: Rscript profile.R <lib> <arm label> <shape> <out dir>
a <- commandArgs(trailingOnly = TRUE)
lib <- a[[1]]; arm <- a[[2]]; shape <- a[[3]]; out <- a[[4]]
dir.create(out, showWarnings = FALSE, recursive = TRUE)
suppressPackageStartupMessages(library(ledgr, lib.loc = lib))
ns <- asNamespace("ledgr")
w <- new.env()
sys.source("C:/Users/maxth/ledgr-wt/cut28-switch/dev/bench/timing/protocols/cut28-switch-1/workloads.R", envir = w)
ov <- "C:/Users/maxth/ledgr-wt/cut28-arms/ov-plain"
defs <- new.env(parent = ns)
sys.source(file.path(ov, "dev/spikes/r_floor/fixture.R"), envir = defs, keep.source = FALSE)
sys.source(file.path(ov, "dev/bench/v0_2_3_lean_tuning_profile/descriptors.R"), envir = defs, keep.source = FALSE)
v023 <- exists("ledgr_strategy_result", envir = ns, inherits = FALSE)
desc <- defs$bench_descriptor(shape)
bars <- desc$bars()   # outside every clock and the profile, as in the timing workload
work <- tempfile("prof_"); dir.create(work)
store <- file.path(work, "store.duckdb")
now <- function() as.numeric(Sys.time())
clk <- new.env(); clk$fold <- 0
inner <- get("ledgr_fold_envelope", envir = ns)
unlockBinding("ledgr_fold_envelope", ns)
assign("ledgr_fold_envelope", function(execution, output_handler) {
  t0 <- now(); on.exit(clk$fold <- clk$fold + (now() - t0)); inner(execution, output_handler)
}, envir = ns)
lockBinding("ledgr_fold_envelope", ns)
prof <- file.path(out, sprintf("rprof_%s_%s.out", arm, shape))
Rprof(prof, interval = 0.002)
t <- numeric()
t0 <- now()
ledgr_snapshot_close(ledgr_snapshot_from_df(bars, db_path = store, snapshot_id = "prof", price_basis = "split_adjusted"))
t[["snapshot_create"]] <- now() - t0; t0 <- now()
snap <- ledgr_snapshot_open(store, "prof", verify = TRUE)
t[["snapshot_open_verify"]] <- now() - t0; t0 <- now()
exp <- if (v023) desc$experiment(snap) else ledgr_experiment(snap, w$cut28_v022_transition,
  features = ledgr_feature_map(fast = ledgr_ind_ttr("SMA", input = "close", id = "fast", n = 5L),
    slow = ledgr_ind_ttr("SMA", input = "close", id = "slow", n = 10L)),
  opening = ledgr_opening(cash = 1e7), cost_model = ledgr_cost_zero(), risk_chain = ledgr_risk_none())
t[["experiment"]] <- now() - t0; t0 <- now()
bt <- suppressWarnings(ledgr_run(exp, run_id = "prof", seed = 20260530L))
t[["run"]] <- now() - t0; t0 <- now()
fills <- as.data.frame(ledgr_results(bt, "fills"))
eq <- ledgr_results(bt, "equity")
t[["results"]] <- now() - t0
Rprof(NULL)
t[["fold"]] <- clk$fold
bench <- as.data.frame(ledgr_backtest_bench(bt))
close(bt); ledgr_snapshot_close(snap)
work_string <- paste(shape, nrow(fills), format(eq$equity[nrow(eq)], digits = 17), sep = "|")

# Attribution. Samples are chronological; a sample's stack is innermost first.
lines <- readLines(prof)
lines <- lines[!grepl("^sample.interval=", lines)]
interval <- 0.002
stacks <- lapply(strsplit(lines, " ", fixed = TRUE), function(s) gsub('"', "", s))
has <- function(s, x) any(s %in% x)
db_re <- "^(db[A-Z]|duckdb|rapi_|DBI::)"
feat_re <- "feature|^SMA$|^runMean$|^runSum$|TTR|indicator"
in_fold <- vapply(stacks, has, NA, x = c("ledgr_fold_envelope", "ledgr_fold_envelope_plain"))
in_run <- vapply(stacks, has, NA, x = "ledgr_run")
first_fold <- if (any(in_fold)) min(which(in_fold)) else Inf
last_fold <- if (any(in_fold)) max(which(in_fold)) else -Inf
stage <- character(length(stacks))
for (i in seq_along(stacks)) {
  s <- stacks[[i]]
  db <- any(grepl(db_re, s))
  stage[[i]] <- if (has(s, "ledgr_snapshot_from_df")) "snapshot create and seal" else
    if (has(s, "ledgr_snapshot_open")) "snapshot open and verify" else
    if (has(s, "ledgr_experiment")) "experiment" else
    if (has(s, "ledgr_results")) "result reading" else
    if (in_run[[i]]) {
      if (in_fold[[i]]) {
        if (db) "store writes (in fold)" else
        if (has(s, "loop_publish")) "fold: post-loop record expansion" else
        if (has(s, "p1_value")) "fold: P1" else if (has(s, "p2_decide")) "fold: P2 (incl. strategy)" else
        if (has(s, "p3_plan")) "fold: P3" else if (has(s, "p4_apply")) "fold: P4" else
        if (has(s, "p5_commit")) "fold: P5" else if (has(s, "e_advance")) "fold: E" else
        if (any(grepl(feat_re, s))) "features (in fold)" else "fold: other"
      } else if (db) {
        if (i < first_fold) "store writes (setup)" else "store writes (finalisation)"
      } else if (any(grepl(feat_re, s))) "features" else
        if (i < first_fold) "run setup (other)" else "finalisation (other)"
    } else "outside ledgr calls"
}
tab <- tapply(rep(interval, length(stage)), stage, sum)
res <- data.frame(arm = arm, shape = shape, kind = "rprof_seconds", name = names(tab), seconds = as.numeric(tab),
  stringsAsFactors = FALSE)
res <- rbind(res, data.frame(arm = arm, shape = shape, kind = "wall_clock", name = names(t), seconds = unname(t)))
res <- rbind(res, data.frame(arm = arm, shape = shape, kind = "ledgr_backtest_bench_mean", name = bench$component,
  seconds = bench$mean))
res$work <- work_string
utils::write.csv(res, file.path(out, sprintf("profile_%s_%s.csv", arm, shape)), row.names = FALSE)
print(res[, c("kind", "name", "seconds")], row.names = FALSE)
unlink(work, recursive = TRUE)
