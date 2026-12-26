ledgr_experiment_store_schema_version <- 134L
ledgr_saved_sweep_schema_version <- 10L
ledgr_sweep_provenance_version <- "ledgr_provenance_v5"
ledgr_candidate_reproduction_key_version <- "ledgr_candidate_reproduction_key_v5"

ledgr_experiment_store_version <- function(con) {
  ledgr_store_assert_current(con)
  ledgr_experiment_store_schema_version
}
