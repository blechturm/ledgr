# Usage: Rscript --vanilla pin_owed_facts.R <library> <checkout> <recording-recipes> <records> <fresh-out> <old|new> [workload,...]
# Optional after workloads: recorded-locations [absent-location-probe.csv]
# Regenerate original fixture facts with public constructors. Old full recipes
# first reproduce every recorded table; failed digest gates withhold facts.
task <- commandArgs(TRUE)
# Usage: Rscript --vanilla pin_owed_facts.R --locations <records> <fresh-out>
# Inspect and try to recreate only absent recorded fixture directories. Never
# overwrite an existing store. Personal locators stay in memory, not outputs.
if (length(task) == 3L && task[[1L]] == "--locations") {
  stopifnot(!dir.exists(task[[3L]]), startsWith(task[[3L]], "E:/ledgr-tmp/pin-port-all/"))
  dir.create(task[[3L]], recursive = TRUE)
  report <- list()
  script_path <- sub("^--file=", "", grep("^--file=", commandArgs(FALSE), value = TRUE)[[1L]])
  k <- read.csv(file.path(dirname(script_path), "pin_port_all_40343f75_kinds.csv"))
  wanted <- c(sub("/.*", "", strsplit(k$which[[54L]], "; ", fixed = TRUE)[[1L]]),
    "ovf_delta_then_lot", "ovf_hold_1.9", "ovf_lot_then_delta", "ovf_sell_1.9", "ovf_sell_10")
  for (f in list.files(file.path(task[[2L]], "gate"), pattern = "[.]rds$", full.names = TRUE)) {
    w <- sub("[.]rds$", "", basename(f))
    if (!w %in% wanted) next
    d <- readRDS(f)
    for (p in names(d)) if (is.data.frame(d[[p]]$runs)) for (i in seq_len(nrow(d[[p]]$runs))) {
      conf <- tryCatch(jsonlite::fromJSON(gsub("\\\\", "\\", d[[p]]$runs$config_json[[i]], fixed = TRUE), simplifyVector = FALSE), error = function(e) NULL)
      if (is.null(conf)) next
      for (field in c("db_path", "data.snapshot_db_path")) {
        loc <- if (field == "db_path") conf$db_path else conf$data$snapshot_db_path
        if (is.null(loc) || length(loc) != 1L || !grepl("^[A-Za-z]:[/\\\\]", loc)) next
        parent <- dirname(loc); ancestor <- parent; depth <- 0L
        while (!dir.exists(ancestor) && dirname(ancestor) != ancestor) { ancestor <- dirname(ancestor); depth <- depth + 1L }
        # This is the necessary directory-creation probe authorized by item 7.
        # Its diagnostics are deliberately not printed (they contain locators).
        created <- if (dir.exists(parent)) TRUE else suppressWarnings(tryCatch(dir.create(parent, recursive = TRUE), error = function(e) FALSE))
        report[[length(report) + 1L]] <- data.frame(workload = w, path = p, row = i, field = field,
          location = paste0("<recorded location>/", basename(loc)), store_exists = file.exists(loc),
          missing_parent_levels = depth, nearest_existing_parent_writable = file.access(ancestor, 2L) == 0L,
          parent_recreated = created,
          reason = if (!created) "Directory creation denied at recorded location by filesystem permissions" else
            if (file.exists(loc)) "Existing recorded-location store; overwrite prohibited pending identification" else "Recorded parent recreated; literal-location rerun still required")
      }
    }
  }
  write.csv(do.call(rbind, report), file.path(task[[3L]], "recorded_locations.csv"), row.names = FALSE)
  quit()
}
stopifnot(length(task) %in% 6:9, task[[6L]] %in% c("old", "new"), !dir.exists(task[[5L]]))
entry <- getwd(); support <- file.path(task[[2L]], "dev/audit/ws3_ws9/parity")
kinds <- read.csv(file.path(support, "pin_port_all_40343f75_kinds.csv"))
task_ids <- sub("/.*", "", strsplit(kinds$which[[54L]], "; ", fixed = TRUE)[[1L]])
stopifnot(length(task_ids) == 23L)
if (length(task) >= 7L) task_ids <- intersect(task_ids, strsplit(task[[7L]], ",", fixed = TRUE)[[1L]])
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
  scratch_work <- work
  differences <- list()
  for (id in task_ids) {
    if (length(task) >= 8L && task[[8L]] == "recorded-locations") {
      recorded <- readRDS(file.path(records, "gate", paste0(id, ".rds")))
      configs <- unlist(lapply(recorded, function(p) if (is.data.frame(p$runs)) p$runs$config_json else character()))
      configs <- lapply(configs, function(v) jsonlite::fromJSON(gsub("\\\\", "\\", v, fixed = TRUE), simplifyVector = FALSE))
      locators <- unique(unlist(lapply(configs, function(z) c(z$db_path, z$data$snapshot_db_path))))
      locators <- locators[grepl("^[A-Za-z]:[/\\\\]", locators)]
      work <- scratch_work
      if (length(locators)) {
        stopifnot(length(locators) == 1L, dir.exists(dirname(locators)))
        if (file.exists(locators)) {
          stopifnot(length(task) == 9L)
          baseline <- read.csv(task[[9L]])
          absent <- baseline[baseline$workload == id & baseline$field == "db_path", ]
          stopifnot(nrow(absent) == 1L, !absent$store_exists, absent$parent_recreated)
        }
        work <- substr(locators, 1L, nchar(locators) - nchar(basename(locators)) - 1L); setwd(work)
      }
    }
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
  if (task[[6L]] == "old" && length(task) >= 8L && task[[8L]] == "recorded-locations") {
    recorded <- readRDS(file.path(records, "gate", paste0(id, ".rds")))
    configs <- unlist(lapply(recorded, function(p) if (is.data.frame(p$runs)) p$runs$config_json else character()))
    configs <- lapply(configs, function(v) jsonlite::fromJSON(gsub("\\\\", "\\", v, fixed = TRUE), simplifyVector = FALSE))
    locators <- unique(unlist(lapply(configs, function(z) c(z$db_path, z$data$snapshot_db_path))))
    locators <- locators[grepl("^[A-Za-z]:[/\\\\]", locators)]
    work <- scratch_work
    if (length(locators)) { work <- substr(locators[[1L]], 1L, nchar(locators[[1L]]) - nchar(basename(locators[[1L]])) - 1L); setwd(work) }
  }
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
