# Builds the scoped acceptance table oracle_check.R reads (--accepted) for
# LDG-3292 O1, from one unmutated candidate run. Loads no ledgr.
#
#   Rscript oracle_accept_build.R --records=<pin outcomes> --candidate=<dir> --out=<csv>
#
# The transformations are not inferred from the outputs: each is one fixed
# catalog entry below, named by field, with its authority (oracle_check.R's
# registry). The candidate run only decides where an entry applies: for each
# gate table that differs from its record, every catalog entry whose field the
# table has and whose cells differ (a dropped column: present in the record
# only; an environment entry: a candidate cell it normalizes) is listed, and
# the candidate's normalized table digest is recorded. oracle_check.R then
# requires the transformed record to be identical() to the candidate; a table
# the catalog does not explain fails there. The acceptances are frozen once
# built (committed); they are never rebuilt from a mutated run's output.
local({
  argv <- commandArgs(TRUE)
  arg <- function(n) sub(paste0("^--", n, "="), "", grep(paste0("^--", n, "="), argv, value = TRUE)[[1L]])
  assign("ab", list(records = arg("records"), candidate = arg("candidate"), out = arg("out")), globalenv())
})
sha <- function(x) digest::digest(x, algo = "sha256")

# The pin's and the candidate's ledgr_feature_engine_version(), computed
# from the two installed builds (pin-lib-7f65733f; cut28-lib-o1 at 6ea0f21c),
# a0-encoded as the sweep attribute stores them.
fev_pin <- "100eff97cee267e26dcf91215512572115e67af7b4fc5ebec0b6dfd7f29e5e67"
fev_candidate <- "09e7379dc0edb47e0c77a427624d3d467a56653709000494a8ae8419d03ba40d"
a0_chr64 <- function(h) sprintf("A9:character[1](64:%s)", h)

# field, op, arg, authority, description
catalog <- list(
  list("execution_mode", "drop_column", "", "EXECUTION_MODE_REMOVED", "the retired execution_mode column leaves runs and run_telemetry"),
  list("config_json", "json_drop", "checkpoint_every", "IDENTITY_RULE_6", "config drops the retired checkpoint_every member (LR-20)"),
  list("config_json", "json_drop", "execution_mode", "IDENTITY_RULE_6", "config drops the retired execution_mode member (LR-12)"),
  list("config_json", "json_map", "identity_rule_version:5>6", "IDENTITY_RULE_6", "config identity_rule_version 5 becomes 6"),
  list("config_json", "env_tmp", "", "ENV_DB_PATH", "db_path and data.snapshot_db_path: the session temp directory and the runner's work directory name"),
  list("config_json", "wf_prefix", "session", "IDENTITY_RULE_6", "a walk-forward run's config names its run id"),
  list("schema_version", "map", "125>126", "STORE_SCHEMA_126", "the run's store schema version 125 becomes 126"),
  list("config_hash", "bijection", "config_hash", "IDENTITY_RULE_6", "the config hash follows the rule-6 config, consistently per workload"),
  list("value[execution_assumptions]", "a0_drop", "execution_mode", "EXECUTION_MODE_REMOVED", "the sweep's execution assumptions lose their execution_mode element"),
  list("value[identity_rule_version]", "map", "A7:integer[1](1:5)>A7:integer[1](1:6)", "IDENTITY_RULE_6", "the sweep attribute identity_rule_version 5 becomes 6"),
  list("value[feature_engine_version]", "map", paste0(a0_chr64(fev_pin), ">", a0_chr64(fev_candidate)), "FEATURE_ENGINE_VERSION",
       "the sweep attribute feature_engine_version: the pin's value becomes the candidate's ledgr_feature_engine_version()"),
  list("session_id", "bijection", "session", "IDENTITY_RULE_6", "the walk-forward session id follows the rule-6 identity"),
  list("run_id", "wf_prefix", "session", "IDENTITY_RULE_6", "walk-forward run ids carry the session id's first 12 characters"),
  list("event_id", "wf_prefix", "session", "IDENTITY_RULE_6", "event ids carry their run id"),
  list("candidate_label", "wf_prefix", "session", "IDENTITY_RULE_6", "walk-forward candidate labels are run ids"),
  list("test_run_id", "wf_prefix", "session", "IDENTITY_RULE_6", "walk-forward test run ids"),
  list("test_run_ids", "wf_prefix", "session", "IDENTITY_RULE_6", "walk-forward test run id lists"),
  list("summary_hash", "bijection", "summary_hash", "IDENTITY_RULE_6", "the diagnostic summary hash covers the run id"),
  list("selected_at_utc", "env_clock", "", "ENV_WALL_CLOCK", "the walk-forward selection's wall-clock time"))

env_tmp_re <- "Rtmp[A-Za-z0-9]+(/|\\\\+)(loop_parity|oracle_candidate)(/|\\\\+)"
cells <- function(t, field) {
  kv <- regmatches(field, regexec("^value\\[(.+)\\]$", field))[[1L]]
  if (length(kv)) { if (!"value" %in% names(t)) return(NULL); return(t$value[as.character(t[[1L]]) == kv[[2L]]]) }
  if (!field %in% names(t)) return(NULL)
  t[[field]]
}
rows <- list()
for (f in sort(list.files(file.path(ab$candidate, "gate"), pattern = "_lean[.]rds$"))) {
  id <- sub("_lean[.]rds$", "", f)
  a <- readRDS(file.path(ab$records, "gate", paste0(id, ".rds"))); b <- readRDS(file.path(ab$candidate, "gate", f))
  if (identical(names(b), "escaped") && !is.null(b$escaped$error)) next   # the runner's escape: nothing to accept
  for (p in intersect(names(a), names(b))) for (t in intersect(names(a[[p]]), names(b[[p]]))) {
    x <- a[[p]][[t]]; y <- b[[p]][[t]]
    if (identical(x, y) || !is.data.frame(x) || !is.data.frame(y)) next
    items <- character(); desc <- character(); auth <- character(); ny <- y
    for (e in catalog) {
      field <- e[[1L]]; op <- e[[2L]]
      cx <- cells(x, field); cy <- cells(y, field)
      use <- if (op == "drop_column") !is.null(cx) && is.null(cy) else if (is.null(cx) || is.null(cy)) FALSE else
        if (op == "env_tmp") any(grepl(env_tmp_re, cy, perl = TRUE)) else
        if (op %in% c("json_drop", "json_map")) any(grepl(sprintf('"%s":', sub(":.*$", "", e[[3L]])), cx, fixed = TRUE)) else
        if (op == "wf_prefix") any(grepl("wf_[0-9a-f]{12}_", cx)) && !identical(cx, cy) else
        !identical(cx, cy)
      if (!use) next
      items <- c(items, paste(field, op, e[[3L]], e[[4L]], sep = "|"))
      desc <- c(desc, e[[5L]]); auth <- c(auth, e[[4L]])
      if (op == "env_tmp") ny[[field]] <- gsub(env_tmp_re, "<SESSION_TMP>/", ny[[field]], perl = TRUE)
      if (op == "env_clock") ny[[field]][grepl("^[0-9]{4}-[0-9]{2}-[0-9]{2}T[0-9]{2}:[0-9]{2}:[0-9]{2}Z$", ny[[field]])] <- "<WALL_CLOCK>"
    }
    if (!length(items)) next   # no catalog entry: oracle_check.R reports it unaccepted
    rows[[length(rows) + 1L]] <- data.frame(kind = "gate", key = id, path = p, table = t,
      authority = paste(sort(unique(auth)), collapse = "+"), candidate_sha256 = sha(ny),
      rules = paste(items, collapse = ";"), description = paste(unique(desc), collapse = "; "), stringsAsFactors = FALSE)
  }
}
out <- do.call(rbind, rows)
utils::write.csv(out, ab$out, row.names = FALSE)
cat(sprintf("%d scoped acceptances over %d workloads\n", nrow(out), length(unique(out$key))))
print(table(out$table))
print(table(out$authority))
