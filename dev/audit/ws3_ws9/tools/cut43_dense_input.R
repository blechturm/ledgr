# Cut 43 measurement readiness: rebuild the dense input of the Cut 43 and
# Cut 36 timing protocols at the loaded build's store schema, and write its
# local registry row.
#
# The schema-128 dense store those protocols registered has no committed
# producer. By the release coordinator's direction (2026-12-29) this uses the
# nearest committed recipe, dev/bench/cut57/build-public.R, "dense":
# ledgr_sim_bars(100L, 756L, seed = 420L), sealed with price basis
# split_adjusted. The store is therefore REBUILT, NOT REPRODUCED: nothing
# shows it equals the earlier registered store.
#
# Usage: Rscript dev/audit/ws3_ws9/tools/cut43_dense_input.R <ledgr library> <new store path> <registry row csv> <out dir>
#
# <new store path> and <registry row csv> are local and private to the
# machine; neither may exist. The registry row has the columns the protocols
# read (schema, fixture, path, id, root, universe, source). <out dir> gets
# cut43_dense_input_<build>.csv with the sealed root and counts, which holds
# no local path.

a <- commandArgs(trailingOnly = TRUE)
stopifnot(length(a) == 4L)
lib <- normalizePath(a[[1L]], winslash = "/")
store <- a[[2L]]
row <- a[[3L]]
out_dir <- a[[4L]]
if (!dir.exists(dirname(store))) dir.create(dirname(store), recursive = TRUE)
stopifnot(!file.exists(store), !file.exists(row), dir.exists(out_dir))
suppressPackageStartupMessages(library(ledgr, lib.loc = lib))
build <- substr(trimws(readLines(file.path(lib, "SOURCE_COMMIT.txt"), warn = FALSE)[[1L]]), 1L, 8L)
schema <- get("ledgr_experiment_store_schema_version", envir = asNamespace("ledgr"))

snapshot <- ledgr_snapshot_from_df(ledgr_sim_bars(100L, 756L, seed = 420L), db_path = store,
                                   snapshot_id = "dense", price_basis = "split_adjusted")
sealed <- ledgr_snapshot_info(snapshot)
ledgr_snapshot_close(snapshot)
snapshot <- ledgr_snapshot_open(store, "dense", verify = TRUE)
info <- ledgr_snapshot_info(snapshot)
ledgr_snapshot_close(snapshot)
stopifnot(identical(info$snapshot_hash[[1L]], sealed$snapshot_hash[[1L]]), identical(info$status[[1L]], "SEALED"))

source <- "sim_100x756_seed420"
utils::write.csv(data.frame(schema = schema, fixture = "dense",
  path = normalizePath(store, winslash = "/"), id = "dense", root = info$snapshot_hash[[1L]],
  universe = "", source = source, stringsAsFactors = FALSE), row, row.names = FALSE)
record <- data.frame(
  measure = c("ledgr build", "store schema", "duckdb", "recipe", "source label", "status",
              "hash rule", "sealed root", "bars", "instruments", "relation to the earlier registered store"),
  value = c(build, schema, as.character(utils::packageVersion("duckdb")),
            "dev/bench/cut57/build-public.R, dense: ledgr_sim_bars(100L, 756L, seed = 420L), price basis split_adjusted",
            source, info$status[[1L]], info$hash_rule_version[[1L]], info$snapshot_hash[[1L]],
            info$bar_count[[1L]], info$instrument_count[[1L]], "rebuilt, not reproduced"),
  stringsAsFactors = FALSE)
utils::write.csv(record, file.path(out_dir, sprintf("cut43_dense_input_%s.csv", build)), row.names = FALSE)
print(record, row.names = FALSE, right = FALSE)
