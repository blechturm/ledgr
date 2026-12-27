# Supplement to the private H1 reader. Compare saved results only. The
# untimed key witness saves unclass(ledgr_candidate_reproduction_key(...))
# before the original sweep ID removal and snapshot substitution.
root <- commandArgs(TRUE)[1]
pinned <- c(base = "b0d3b4d750cb9df76a6000770d101638973ac49edce7438bfdc005de02c4b122",
            candidate = "feeb7db59739d7d56ecc00c227252aa9e586b8f60747d170beae0a348b3bef00")
read_arm <- function(arm) {
  path <- file.path(root, "supplement", paste0(arm, "-sweep"))
  read <- function(mode) readRDS(file.path(path, paste0(mode, ".rds")))
  x <- read("sequential")
  st <- jsonlite::read_json(file.path(root, arm, "w1/build-state.json"), simplifyVector = TRUE)
  stopifnot(identical(x, read("staged")), identical(x, read("current")),
            identical(x$candidate_id, c("strategy_e667f2a8c254", "strategy_332b12b41ab1")),
            identical(x$execution_seed, c("873540420", "110837657")),
            all(x$status == "DONE"), all(x$snapshot_hash == st$snapshot_hash))
  x$snapshot_hash <- st$canonical_fingerprint
  keys <- lapply(1:2, function(i) {
    key <- readRDS(file.path(root, paste0("key-", arm), paste0("key", i, ".rds")))
    stopifnot(identical(key$snapshot$snapshot_id, st$snapshot_id),
              identical(key$snapshot$snapshot_hash, st$snapshot_hash),
              identical(key$engine$feature_engine_version, pinned[[arm]]))
    key$source_sweep$sweep_id <- NULL
    key$snapshot <- list(source = st$canonical_fingerprint)
    stopifnot(identical(digest::digest(key, algo = "sha256"), x$reproduction_key_hash[i]))
    key$engine$feature_engine_version <- NULL
    key
  })
  x$reproduction_key_hash <- NULL
  windows <- read.csv(file.path(root, "supplement", paste0(arm, "-read"), "windows.csv"), header = FALSE)
  list(keys = keys, data = x, windows = windows[c(1, 4)])
}
stopifnot(identical(read_arm("base"), read_arm("candidate"), num.eq = FALSE))
message("All original key digests reproduced. Only the pinned engine changed after source mapping.")
