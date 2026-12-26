# Run in a fresh installed process on the candidate output of store.R.
library(ledgr)
library(DBI)
arg <- commandArgs(TRUE)
input <- file.path(arg[1], "candidate")
path <- tempfile(fileext = ".duckdb")
stopifnot(file.copy(file.path(input, "copy.duckdb"), path))
v <- readRDS(file.path(input, "public.rds"))
id <- unique(v$folds$session_id)
md5 <- function() unname(tools::md5sum(path))
before <- md5()
s <- ledgr_snapshot_open(path, verify = TRUE)
ns <- asNamespace("ledgr")
calls <- new.env(parent = emptyenv())
# A caught error is still a call.
instrument <- function(name) {
  calls[[name]] <- 0L
  f <- get(name, ns)
  body(f) <- substitute({
    assign(NAME, COUNTS[[NAME]] + 1L, envir = COUNTS)
    if (isTRUE(COUNTS$probe)) return(invisible(NULL))
    ORIGINAL
  }, list(COUNTS = calls, NAME = name, ORIGINAL = body(f)))
  assignInNamespace(name, f, ns = "ledgr")
  # Prove the installed hook can fire, even if its caller catches errors.
  calls$probe <- TRUE
  get(name, ns)()
  calls$probe <- NULL
  stopifnot(calls[[name]] == 1L)
  calls[[name]] <- 0L
}
for (name in c("canonical_json", "ledgr_json_read_nested", "ledgr_json_read_config",
               "ledgr_json_write_canonical_v2", "ledgr_json_write_canonical_v2_verbatim",
               "ledgr_json_write_canonical_ndjson", "ledgr_call_strategy_fn")) instrument(name)
bt <- ledgr_run_open(s, "case")
stopifnot(identical(ledgr_results(bt, "diagnostics"), v$diagnostics),
          identical(ledgr_results(bt, "reconciliation"), v$cash),
          identical(ledgr_run_explain(bt, "A001"), v$why),
          identical(ledgr_walk_forward_open(s, id)$scores, v$scores),
          identical(ledgr_walk_forward_scores(s, id), v$scores),
          nrow(ledgr_walk_forward_grid(s, id)) == 4L,
          identical(ledgr_sweep_open(s, "saved")$params, v$saved$params),
          identical(ledgr_run_info(s, "case")$config, bt$config))
close(bt)
ledgr_snapshot_close(s)
stopifnot(identical(md5(), before), file.rename(path, paste0(path, ".closed")))
print(unlist(as.list(calls)))
stopifnot(all(unlist(as.list(calls)) == 0L))
cat("PASS copied read\n")
