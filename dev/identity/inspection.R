# Windows, fresh debug-off installation per arm and shape.
# Rscript --vanilla inspection.R OUTPUT base|candidate single|large|session
library(ledgr)
library(DBI)
arg <- commandArgs(TRUE)
stopifnot(length(arg) == 3L, arg[2] %in% c("base", "candidate"),
          arg[3] %in% c("single", "large", "session"))
old <- arg[2] == "base"
shape <- arg[3]
stopifnot(!ledgr:::.ledgr_debug,
          ledgr:::ledgr_experiment_store_schema_version == if (old) 133L else 134L)
folder <- file.path(arg[1], paste(arg[2], shape, sep = "-"))
stopifnot(dir.create(folder, recursive = TRUE))
root <- dirname(normalizePath(sub("^--file=", "", grep("^--file=", commandArgs(), value = TRUE))))
fixture <- function(name, pin, lines) {
  path <- file.path(root, "../spikes/inspection_cost", paste0(name, ".R"))
  src <- readLines(path, encoding = "UTF-8")
  stopifnot(identical(digest::digest(paste(src, collapse = "\n"), algo = "sha256",
                                     serialize = FALSE), pin))
  eval(parse(text = src[lines]), parent.frame())
}
fixture("fixtures", "a4c5d22798c5216b5b200e6223183839ff4ccf7ce5dcf9344924f88da9e24c7c", 3:42)
clock <- function(label, expr) {
  start <- proc.time()[3]
  value <- force(expr)
  cat(label, "elapsed", proc.time()[3] - start, "\n")
  value
}
heap <- function(g, col = 1L) sum(g[, col] * c(56, 8)) / 1e6
measure <- function(label, expr) {
  before <- heap(gc(reset = TRUE))
  start <- proc.time()[3]
  v <- force(expr)
  elapsed <- proc.time()[3] - start
  g <- gc()
  peaks <- ps::ps_memory_info()[c("peak_wset", "peak_pagefile")] / 1e6
  cat(label, "s", elapsed, "rows", NROW(v), "retained", round(heap(g) - before, 3),
      "high", round(heap(g, 5L) - before, 3), "MB", round(peaks, 1), "\n")
  invisible(NULL)
}
db <- file.path(folder, "input.duckdb")
s <- clock("create", switch(shape, single = book(db, 1L, 10000L),
                            large = book(db, 1000L, 1000L), session = book(db)))
ledgr_snapshot_close(s)
s <- clock("verify", ledgr_snapshot_open(db, verify = TRUE))
if (shape == "session") {
  phases <- Sys.getenv("LEDGR_INSPECTION_PHASES")
  if (phases %in% c("1", "2")) {
    mark <- function(label) {
      m <- ps::ps_memory_info()[c("wset", "pagefile", "peak_wset", "peak_pagefile")]
      cat("process", label, round(m / 1e6, 1), "\n")
    }
    hook <- function(name) {
      f <- get(name, asNamespace("ledgr"))
      body(f) <- substitute({
        MARK(paste(NAME, "enter"))
        on.exit(MARK(paste(NAME, "exit")), add = TRUE, after = TRUE)
        ORIGINAL
      }, list(MARK = mark, NAME = name, ORIGINAL = body(f)))
      assignInNamespace(name, f, ns = "ledgr")
    }
    for (name in c("ledgr_walk_forward_eval_fold", "ledgr_walk_forward_write_session",
                   if (!old) "ledgr_walk_forward_publish_grid")) hook(name)
    if (phases == "2") {
      for (name in c("ledgr_sweep_window", "ledgr_walk_forward_candidate_identities",
                     "ledgr_walk_forward_score_rows", "ledgr_walk_forward_run_or_open"))
        hook(name)
    }
    mark("before trial")
  }
  w <- clock("session", trial(s, 1000L))
  if (exists("mark", inherits = FALSE)) mark("after trial")
  id <- w$wf$session_id
  rm(w)
  ops <- c("open", "scores", if (!old) "grid")
} else {
  bt <- clock("portfolio", portfolio(s))
  close(bt)
  rm(bt)
  ops <- c("point", "history", "trace", if (!old) "cash")
}
con <- ledgr:::get_connection(s)
clock("checkpoint", dbExecute(con, "CHECKPOINT"))
print(dbGetQuery(con, "PRAGMA database_size"))
ledgr_snapshot_close(s)
copy <- file.path(folder, "copy.duckdb")
stopifnot(file.copy(db, copy))
cat("bytes", file.size(copy), "\n")
s <- clock("verify copy", ledgr_snapshot_open(copy, verify = TRUE))
if (shape != "session") bt <- clock("open", ledgr_run_open(s, "case"))
run <- function(op) switch(op,
  open = ledgr_walk_forward_open(s, id),
  grid = ledgr_walk_forward_grid(s, id),
  scores = ledgr_walk_forward_scores(s, id),
  trace = ledgr_results(bt, "diagnostics"),
  point = ledgr_run_explain(bt, "A001", as.POSIXct("2020-01-04 16:00:00", tz = "UTC")),
  history = ledgr_run_explain(bt, "A001"),
  cash = ledgr_results(bt, "reconciliation"))
for (op in ops) for (j in 1:2) measure(paste(op, j), run(op))

# Count warm calls separately. The former completion projection is gone.
fixture("measure", "c2e2592fbba8e9846f5db988c0afd702ed23d868110cc362dcc586348771787b",
        c(73:96, 99:100))
for (op in ops) {
  for (k in ls(counters)) counters[[k]] <- 0L
  ans <- run(op)
  cat(op, "used", if (op == "open") nrow(ans$scores) else NROW(ans), "\n")
  print(unlist(as.list(counters)[setdiff(ls(counters), "score_rows")]))
  if (!op %in% c("trace", "open")) saveRDS(ans, file.path(folder, paste0(op, ".rds")))
  rm(ans)
  invisible(gc())
}
if (shape != "session") close(bt)
ledgr_snapshot_close(s)
