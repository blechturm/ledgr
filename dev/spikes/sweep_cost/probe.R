# Fresh Rscript process per installation and workload. All stores are disposable.
library(ledgr)
argv <- commandArgs(TRUE)
here <- dirname(normalizePath(sub("^--file=", "", grep("^--file=", commandArgs(), value = TRUE))))
fixture <- function(file, lines) eval(parse(text = readLines(file.path(here, "..", file))[lines]), parent.frame())
fixture("inspection_cost/fixtures.R", 3:33)
fixture("native_persistence/probe.R", 4:11)
work <- function(s, kind, n) {
  if (kind == "walk") return(trial(s, n))
  fixture("native_layout/cost.R", 8:12)
  g <- ledgr_strategy_grid(n = seq_len(n))
  ledgr_sweep(ex, g, seed = 12L)
}
setup <- function(kind) {
  path <- tempfile(fileext = ".duckdb")
  s <- if (kind == "walk") book(path) else make_book(path)
  ledgr_snapshot_close(s)
  ledgr_snapshot_open(path, verify = TRUE)
}
probe <- function(path, kind, n) {
  stopifnot(!ledgr:::.ledgr_debug)
  s <- setup(kind)
  on.exit(ledgr_snapshot_close(s))
  cat("schema", ledgr:::ledgr_experiment_store_schema_version, kind, n, "\n")
  mark <- function(label) {
    mem <- ps::ps_memory_info()[c("wset", "pagefile", "peak_wset", "peak_pagefile")]
    cat(label, proc.time()[3], round(mem / 1e6, 2), gc.time()[3], "\n")
  }
  gc.time(TRUE)
  for (name in c("ledgr_sweep_window", "ledgr_sweep_candidate_tasks")) {
    f <- get(name, asNamespace("ledgr"))
    body(f) <- substitute({
      MARK(paste(NAME, "enter"))
      on.exit(MARK(paste(NAME, "exit")), add = TRUE, after = TRUE)
      ORIGINAL
    }, list(MARK = mark, NAME = name, ORIGINAL = body(f)))
    assignInNamespace(name, f, ns = "ledgr")
  }
  mark("start")
  Rprofmem(paste0(path, ".mem"), threshold = 50000)
  Rprof(paste0(path, ".prof"), gc.profiling = TRUE, memory.profiling = TRUE, interval = .01)
  v <- work(s, kind, n)
  Rprof(NULL)
  Rprofmem(NULL)
  mark("done")
  print(gc())
  mark("retained")
  print(head(summaryRprof(paste0(path, ".prof"))$by.self, 14))
}
if (sys.nframe() == 0L) probe(argv[1], argv[2], as.integer(argv[3]))
