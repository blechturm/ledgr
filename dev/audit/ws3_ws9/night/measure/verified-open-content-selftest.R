# Usage: Rscript --vanilla <this script> <new output directory> [after]
# Rebuilt candidate stores only; no private data or host changes.
a <- commandArgs(TRUE); out <- a[[1L]]
stopifnot(!file.exists(out)); dir.create(out, recursive = TRUE); dir.create(file.path(out, "obs"))
.libPaths(c("../ws3-ws9-env/lib-5bec69a3", .libPaths()))
suppressPackageStartupMessages(library(ledgr))
draft <- "dev/audit/ws3_ws9/protocol_draft/ws9-verified-open-1/workloads.R"
old <- if (length(a) == 1L) {
  gitdir <- sub("^gitdir: ", "", readLines(".git"))
  system2("git", c(shQuote(paste0("--git-dir=", gitdir)), "show", paste0("3a4b741d5:", draft)), stdout = TRUE)
} else NULL
x <- read.csv("E:/ledgr-tmp/night-prep/30/inputs.csv", colClasses = c(universe = "character"))
results <- list()
for (case in c("knowledge", "instrument", "window", "volume")) {
  bars <- ledgr_sim_bars(2L, 64L, seed = 420L)
  if (case == "instrument") bars <- bars[bars$instrument_id == bars$instrument_id[1L], ]
  if (case == "window") bars$ts_utc <- bars$ts_utc + 7 * 86400
  if (case == "volume") bars$volume[1L] <- bars$volume[1L] + 1
  days_open <- unique(as.Date(bars$ts_utc)); days <- seq(min(days_open), max(days_open), by = "day")
  open <- days %in% days_open
  bars$ts_utc <- as.POSIXct(as.Date(bars$ts_utc), tz = "UTC") + 16 * 3600
  sessions <- data.frame(session_date = days, status = ifelse(open, "open", "closed"),
    session_open = ifelse(open, "09:30:00", NA_character_), session_close = ifelse(open, "16:00:00", NA_character_),
    knowledge_time = as.POSIXct(days, tz = "UTC") - 1)
  if (case == "knowledge") sessions$knowledge_time[1L] <- sessions$knowledge_time[1L] - 1
  path <- file.path(out, paste0(case, ".duckdb"))
  s <- ledgr_snapshot_from_df(bars, facts = ledgr_facts(ledgr_facts_sessions(sessions, venue_id = "CUT33", timezone = "UTC")),
    db_path = path, snapshot_id = "tiny_facts", price_basis = "split_adjusted")
  root <- ledgr_snapshot_info(s)$snapshot_hash; ledgr_snapshot_close(s)
  y <- x; at <- y$schema == 137L & y$fixture == "tiny_facts"
  y$path[at] <- normalizePath(path, winslash = "/"); y$root[at] <- root
  registry <- file.path(out, paste0(case, ".csv"))
  e <- new.env()
  if (length(a) == 1L) eval(parse(text = old), e) else sys.source(draft, e)
  if (length(a) == 2L) {
    repo <- normalizePath(".", winslash = "/")
    registry <- file.path(normalizePath(out, winslash = "/"), basename(registry))
    issue <- function(rows) {
      write.csv(rows, registry, row.names = FALSE)
      tryCatch(e$verified_open_issue_receipt(registry, file.path(repo, dirname(draft)),
        "comparison", file.path(dirname(registry), "comparison"), repo), error = conditionMessage)
    }
    stopifnot(identical(issue(y), "Verified-open content digest is stale: tiny_facts"))
    y$content_digest[at] <- e$verified_open_content(path, "tiny_facts")
    answer <- issue(y)
    stopifnot(identical(answer, "Verified-open common content differs across arms: tiny_facts"))
    results[[case]] <- data.frame(case = case, label = answer)
    cat(case, "stale and recomputed digests refused\n")
    next
  }
  write.csv(y, registry, row.names = FALSE)
  Sys.setenv(CUT33_INPUTS = registry, CUT33_OBSERVATIONS = file.path(out, "obs"))
  e$commandArgs <- function(...) c(paste0("--slot=", case), "--cell=tiny_facts", "--arm=candidate")
  answer <- tryCatch(e$cut33_snapshot(list(fixture = "tiny_facts", threads = "default"), out)$work,
    error = function(err) paste("REFUSED", conditionMessage(err)))
  stopifnot(answer == "tiny_facts:tiny_facts")
  results[[case]] <- data.frame(case = case, label = answer)
  cat(case, answer, "\n")
}
write.csv(do.call(rbind, results), file.path(out, "results.csv"), row.names = FALSE)
