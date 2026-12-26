# Rscript --vanilla runner.R OUT B|C sweep|walk N replicate mode
argv <- commandArgs(TRUE)
here <- dirname(normalizePath(sub("^--file=", "", grep("^--file=", commandArgs(), value = TRUE))))
source(file.path(here, "probe.R"))
out <- argv[1]
arm <- argv[2]
kind <- argv[3]
n <- as.integer(argv[4])
mode <- argv[6]
stopifnot(arm %in% c("B","C"), kind %in% c("sweep","walk"), !ledgr:::.ledgr_debug,
          ledgr:::ledgr_experiment_store_schema_version == if (arm == "B") 133L else 134L)
key <- paste(arm, kind, n, argv[5], mode, sep = "-")
dest <- function(tag) file.path(out, paste0(key, "-", tag, ".csv"))
if (!dir.exists(out)) dir.create(out, recursive = TRUE)
mem <- function() round(ps::ps_memory_info()[c("wset","pagefile","peak_wset","peak_pagefile")] / 1e6, 2)
if (mode != "plain") source(file.path(here, if (mode == "trace") "observe.R" else "counterfactual.R"))
invisible(mem())
gc.time(TRUE)
start <- proc.time()
s <- setup(kind)
before <- proc.time()
g0 <- gc.time()
v <- work(s, kind, n)
after <- proc.time()
gt <- gc.time() - g0
end <- mem()
if (mode != "plain") finish()
g <- gc()
clock <- data.frame(arm, kind, n, rep = argv[5], mode, cold = (after-start)[3],
  warm = (after-before)[3], cpu = sum((after-before)[1:2]), gc_s = gt[3],
  wset = end[1], private = end[2], peak_ws = end[3], peak_private = end[4],
  live_R = round(sum(g[,1] * c(56,8))/1e6, 2))
write.csv(clock, dest("clock"), row.names = FALSE)
print(clock)
if (kind == "walk") {
  z <- v$wf$scores
  z <- z[z$window == "train", ]
  cols <- c("fold_seq","candidate_label","metric_name","status","metric_value","execution_seed")
  facts <- as.data.frame(z[order(z$fold_seq,z$candidate_label,z$metric_name),cols])
  stopifnot(length(unique(facts$fold_seq)) == 2, nrow(facts) == 2*n*length(unique(facts$metric_name)))
} else {
  facts <- as.data.frame(v[,c("candidate_row","status","final_equity","n_trades","execution_seed")])
  stopifnot(nrow(facts) == n)
}
ledgr_snapshot_close(s)
stopifnot(all(facts$status == "DONE"))
write.csv(facts, dest("facts"), row.names = FALSE)
