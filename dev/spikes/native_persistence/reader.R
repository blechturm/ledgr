# New process. Read only the request keys and closed copies for each layout.
args <- commandArgs(TRUE)
here <- dirname(normalizePath(sub("^--file=", "", grep("^--file=", commandArgs(), value = TRUE))))
source(file.path(here, "projection.R"))
scratch <- args[1L]
requests <- read.csv(file.path(scratch, "keys.csv"), colClasses = "character")
read_copy <- function(arm, layout) {
  path <- file.path(scratch, paste0(arm, "-", layout, "-copy.duckdb"))
  db <- DBI::dbConnect(duckdb::duckdb(), path, read_only = TRUE, shared_home = FALSE)
  on.exit(DBI::dbDisconnect(db, shutdown = TRUE))
  read <- function(s, id = NULL) fetch(db, arm, s, id, "gut" %in% args)
  point <- Map(read, requests$sweep, requests$id)
  repeated <- Map(read, requests$sweep, requests$id)
  groups <- unique(requests$sweep)
  full <- setNames(lapply(groups, read), groups)
  absent <- read(groups[1L], "missing")
  stopifnot(!length(absent$values), absent$rows == 0L)
  if ("profile" %in% args && layout == "reverse") {
    for (mode in c("point", "full")) {
      sample <- function() {
        for (i in seq_len(nrow(requests))) {
          if (mode == "point") read(requests$sweep[i], requests$id[i]) else read(requests$sweep[i])
        }
      }
      sample()
      batches <- replicate(5L, {
        t <- Sys.time()
        sample()
        as.numeric(difftime(Sys.time(), t, units = "secs")) * 1e3 / nrow(requests)
      })
      cat(arm, mode, "median ms per query", median(batches), "\n")
    }
  }
  list(point = point, repeated = repeated, full = full)
}
for (arm in c("json", "typed")) {
  result <- list(forward = read_copy(arm, "forward"), reverse = read_copy(arm, "reverse"))
  # Transport the observed R results to the parent for equality and economic
  # comparisons only. No R object is stored in either DuckDB file.
  saveRDS(result, file.path(scratch, paste0(arm, "-result.rds")))
}
