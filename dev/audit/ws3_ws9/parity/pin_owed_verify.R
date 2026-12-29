# Usage: Rscript --vanilla pin_owed_verify.R <checkout> <prep15-output> <fresh-verification-output>
# Validate audit evidence and scan serialized captures for personal locators.
a <- commandArgs(TRUE)
stopifnot(length(a) == 3L, !dir.exists(a[[3L]]), startsWith(a[[3L]], "E:/ledgr-tmp/pin-port-all/"))
read <- function(path) read.csv(file.path(a[[2L]], path), stringsAsFactors = FALSE)
seeds <- read("records/seed_checks.csv"); captures <- read("records/capture_checks.csv")
gate <- read("captures/table_digests.csv"); fact_gate <- read("facts-old-diagnosis/table_digests.csv")
fact_diff <- read("facts-old-diagnosis/digest_differences.csv")
facts <- read("fact-joins-final/fact_id_joins.csv"); fact_paths <- read("fact-joins-final/fact_path_checks.csv")
mapping <- read.csv(file.path(a[[1L]], "dev/audit/ws3_ws9/parity/internal_workload_map.csv"))
folds <- read("paths-final/fold_constructor_checks.csv"); invariant <- read("paths-final/fold_invariants.csv")
workers <- read("surfaces/worker_trace_scope.csv")
stopifnot(nrow(seeds) == 162L, all(seeds$own_rule_equal),
  length(unique(paste(seeds$workload, seeds$path))) == 44L,
  nrow(captures) == 127L, all(captures$equal), length(unique(captures$workload)) == 6L,
  nrow(gate) == 60L, all(gate$equal), nrow(fact_gate) == 388L, sum(fact_gate$equal) == 367L,
  nrow(fact_diff) == 21L, all(fact_diff$only_db_locators), all(fact_diff$field == "config_json"),
  nrow(fact_paths) == 23L, sum(fact_paths$pin_digest_gate) == 2L,
  all(fact_paths$economic_fact_multiset_equal[fact_paths$pin_digest_gate]),
  sum(facts$arm == "now" & facts$regenerated) == 54L,
  sum(facts$arm == "oracle" & facts$regenerated) == 4L,
  sum(facts$arm == "oracle" & !facts$regenerated) == 50L,
  nrow(mapping) == 63L, !anyDuplicated(mapping$workload),
  sum(mapping$coverage == "partly covered") == 17L, sum(mapping$coverage == "uncovered") == 46L,
  all(folds$equal[folds$maker == "explicit_single"]),
  all(invariant$recorded_gap_seconds == 86400), all(invariant$rolling_gap_seconds == 1),
  all(invariant$anchored_gap_seconds == 1), nrow(workers) == 5L, !any(workers$compared_full_worker_trace))
personal <- function(x) {
  if (is.character(x)) return(any(grepl("[A-Za-z]:[/\\\\]+[Uu]sers[/\\\\]+", x), na.rm = TRUE))
  if (is.list(x)) return(any(vapply(x, personal, TRUE)))
  FALSE
}
rds <- list.files(a[[2L]], pattern = "[.]rds$", recursive = TRUE, full.names = TRUE)
stopifnot(!any(vapply(rds, function(path) personal(readRDS(path)), TRUE)))
dir.create(a[[3L]], recursive = TRUE)
summary <- data.frame(item = c("seed_records", "seed_formula_evaluations", "capture_value_pairs", "capture_pin_table_digests",
  "fact_pin_table_digests", "fact_pin_matching_digests", "fact_current_joined_references", "fact_pin_joined_references",
  "fact_pin_withheld_references", "internal_covered", "internal_partly_covered", "internal_uncovered", "worker_trace_scope_rows",
  "serialized_captures_scanned"),
  count = c(162L, 324L, 127L, 60L, 388L, 367L, 54L, 4L, 50L, 0L, 17L, 46L, 5L, length(rds)))
write.csv(summary, file.path(a[[3L]], "evidence_summary.csv"), row.names = FALSE)
cat("Audit evidence reconciled; serialized captures contain no personal locators.\n")
