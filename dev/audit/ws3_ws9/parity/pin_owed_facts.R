# Usage: Rscript --vanilla pin_owed_facts.R <library> <checkout> <recording-recipes> <records> <fresh-out> <old|new> [workload,...]
# Regenerate original fixture facts with public constructors. Old full recipes
# first reproduce every recorded table; failed digest gates withhold facts.
task <- commandArgs(TRUE)
stopifnot(length(task) %in% 6:7, task[[6L]] %in% c("old", "new"), !dir.exists(task[[5L]]))
entry <- getwd(); support <- file.path(task[[2L]], "dev/audit/ws3_ws9/parity")
kinds <- read.csv(file.path(support, "pin_port_all_40343f75_kinds.csv"))
task_ids <- sub("/.*", "", strsplit(kinds$which[[54L]], "; ", fixed = TRUE)[[1L]])
stopifnot(length(task_ids) == 23L)
if (length(task) == 7L) task_ids <- intersect(task_ids, strsplit(task[[7L]], ",", fixed = TRUE)[[1L]])
if (task[[6L]] == "old") {
  a <- c(task[[1L]], task[[3L]], task[[4L]], task[[5L]], "feasibility", paste(task_ids, collapse = ","))
  for (expr in parse(file.path(support, "pin_capture_probe.R"), keep.source = FALSE)) {
    if (is.call(expr) && identical(expr[[1L]], as.name("<-")) && identical(expr[[2L]], as.name("worker_ids"))) break
    if (is.call(expr) && identical(expr[[1L]], as.name("<-")) && identical(expr[[2L]], as.name("a"))) next
    eval(expr, globalenv())
  }
  for (id in intersect(task_ids, names(a0_workloads))) recipes[[id]] <- local({
    key <- id; function() a0_run_workload(key, work)$tables
  })
  gated <- setNames(rep(FALSE, length(task_ids)), task_ids)
  differences <- list()
  for (id in task_ids) {
    result <- recipes[[id]]()
    recorded <- readRDS(file.path(records, "gate", paste0(id, ".rds")))
    cmp <- list()
    for (p in union(names(recorded), names(result))) for (tab in union(names(recorded[[p]]), names(result[[p]]))) {
      x <- table_digest(recorded[[p]][[tab]], tab); y <- table_digest(result[[p]][[tab]], tab)
      cmp[[length(cmp) + 1L]] <- data.frame(workload = id, path = p, table = tab,
        recorded_digest = x, rerun_digest = y, equal = !is.na(x) && !is.na(y) && identical(x, y))
      if (!identical(x, y)) {
        left <- recorded[[p]][[tab]]; right <- result[[p]][[tab]]
        for (field in union(names(left), names(right))) if (!identical(left[[field]], right[[field]])) {
          only_locators <- FALSE; changed_leaves <- "not decoded"
          if (field == "config_json") {
            decode_config <- function(v) jsonlite::fromJSON(gsub("\\\\", "\\", v, fixed = TRUE), simplifyVector = FALSE)
            l <- lapply(left[[field]], decode_config); r <- lapply(right[[field]], decode_config)
            strip <- function(z) { z$db_path <- NULL; z$data$snapshot_db_path <- NULL; z }
            only_locators <- identical(lapply(l, strip), lapply(r, strip))
            if (only_locators) changed_leaves <- "db_path; data.snapshot_db_path"
          }
          differences[[length(differences) + 1L]] <- data.frame(workload = id, path = p, table = tab,
            field = field, only_db_locators = only_locators, changed_leaves = changed_leaves)
        }
      }
    }
    digests[[id]] <- do.call(rbind, cmp); gated[[id]] <- all(digests[[id]]$equal)
    write.csv(do.call(rbind, digests), file.path(out, "table_digests.csv"), row.names = FALSE)
    if (length(differences)) write.csv(do.call(rbind, differences), file.path(out, "digest_differences.csv"), row.names = FALSE)
    cat(id, "tables", nrow(digests[[id]]), "equal", sum(digests[[id]]$equal), "\n")
  }
  out_dir <- out
} else {
  for (expr in parse(file.path(support, "pin_port_all.R"), keep.source = FALSE)) {
    if (is.call(expr) && identical(expr[[1L]], as.name("for")) && identical(expr[[2L]], as.name("id"))) break
    if (is.call(expr) && identical(expr[[1L]], as.name("<-")) && identical(expr[[2L]], as.name("a"))) next
    a <- c(task[[1L]], task[[2L]], task[[4L]], task[[5L]], paste(task_ids, collapse = ","))
    eval(expr, globalenv())
  }
  gated <- setNames(rep(TRUE, length(task_ids)), task_ids)
}
stopifnot(startsWith(out_dir, "E:/ledgr-tmp/pin-port-all/"))
setwd(work)
# Observe only harness constructor call sites. Pin product bindings and
# constructor inputs remain untouched. Each snapshot is sealed and closed;
# stop immediately afterward so this is fixture regeneration, not a port.
target_names <- ls(globalenv(), all.names = TRUE)
owed_ast <- function(x) {
  if (!is.call(x)) return(x)
  if (identical(x[[1L]], as.name("ledgr_snapshot_from_df")) ||
      identical(x[[1L]], quote(ledgr::ledgr_snapshot_from_df))) x[[1L]] <- as.name("owed_snapshot")
  for (i in seq_along(x)) if (!identical(x[[i]], quote(expr = ))) x[i] <- list(owed_ast(x[[i]]))
  x
}
owed_clone <- function(x) {
  if (is.function(x) && !is.primitive(x) && !isNamespace(environment(x))) body(x) <- owed_ast(body(x))
  else if (is.list(x) && !is.object(x)) x <- lapply(x, owed_clone)
  x
}
for (name in target_names) assign(name, owed_clone(get(name, globalenv())), globalenv())
owed_snapshot <- function(..., facts = NULL) {
  s <- ledgr_snapshot_from_df(..., facts = facts)
  ledgr_snapshot_close(s)
  fact_capture <<- if (is.null(facts)) list() else facts$families
  stop(structure(list(message = "Fixture sealed and captured", call = NULL),
    class = c("owed_fixture_done", "error", "condition")))
}
all_facts <- list(); statuses <- list()
for (id in task_ids) {
  if (!gated[[id]]) next
  fact_capture <- NULL
  err <- tryCatch({ recipes[[id]](); NULL }, error = identity)
  ok <- inherits(err, "owed_fixture_done") && length(fact_capture) > 0L
  statuses[[id]] <- data.frame(workload = id, captured = ok,
    condition = if (ok) "Fixture sealed and captured" else if (is.null(err)) "no snapshot capture" else conditionMessage(err))
  if (ok) all_facts[[id]] <- fact_capture
  cat(id, "fixture captured", ok, "\n")
}
saveRDS(all_facts, file.path(out_dir, "regenerated_facts.rds"))
write.csv(do.call(rbind, statuses), file.path(out_dir, "fixture_status.csv"), row.names = FALSE)
setwd(entry)
if (task[[6L]] == "new") on.exit_cleanup()
