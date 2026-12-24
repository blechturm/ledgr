# Rscript --vanilla verify.R [candidate-runner-dir [independent-reference-dir]]
# Without arguments, audit the archived record against both older records.
args <- commandArgs(TRUE)
here <- dirname(normalizePath(sub("^--file=", "", grep("^--file=", commandArgs(FALSE), value = TRUE))))
read <- function(dir, name = "observations.csv") {
  read.csv(file.path(dir, name), colClasses = "character", na.strings = character())
}
key <- function(x) paste(x$family, x$case, x$component, sep = " | ")
base <- read(file.path(here, "../ldg3386"))
native <- read(file.path(here, "../ldg3387"), "delta.csv")
changes <- read(here, "delta.csv")
k <- key(base)
i <- match(key(native), k)
j <- match(key(changes), k)
stopifnot(length(k) == 12051L, !anyDuplicated(k), length(i) == 165L, !anyDuplicated(i),
          length(j) == 319L, !anyDuplicated(j), !anyNA(c(i,j)), all(i %in% j),
          identical(base$value[i], native$base), identical(base$value[j], changes$base))
want <- base$value
want[i] <- native$candidate
stopifnot(identical(want[j], changes$native), sum(changes$native != changes$reference) == 209L,
          all(changes$base != changes$reference), identical(changes$reference, changes$candidate))
want[j] <- changes$reference
verify <- function(d) {
  x <- read(d)
  stopifnot(!anyDuplicated(key(x)), setequal(k, key(x)), identical(x$value[match(k, key(x))], want))
}
verify(here)
for (d in args) verify(d)
# Every changed component is necessary. A reverted cell differs on that key.
stopifnot(all(want[j] != base$value[j]))
old <- read(here, "oldforms.csv")
new <- read(here, "forms.csv")
stopifnot(identical(old$id, new$id), identical(old$clock, new$clock),
          identical(old$snapshot, new$snapshot), all(new$status == "DONE"),
          all(new$version_config != new$config))
ids <- c("sma_20", "runmean_20", "cci_20", "cmf_20", "mfi_14", "wma_1", "rsi_14_sma",
         "atr_20_sma_atr", paste0("macd_12_26_9_sma_", c("macd", "signal", "histogram")),
         paste0("bbands_20_", c("dn", "mavg", "up", "pctb")))
moved <- new$id %in% paste0("ttr_", ids)
width <- startsWith(new$id, "ttr_macd_26_12_9_")
stopifnot(sum(moved) == 30L, sum(width) == 12L, all(old$width[width] == "20"),
          all(new$width[width] == "34"), identical(old$width != new$width, width),
          identical(old$history != new$history, moved | (width & grepl("_sma_", new$id))),
          identical(old$values[!width], new$values[!width]))
for (field in c("fingerprint", "set", "config")) {
  stopifnot(identical(old[[field]] != new[[field]], width | (moved & new$clock == "sessions")))
}
gap <- read(here, "candidate-gap.csv")
prior <- read(here, "base-gap.csv")
stopifnot(identical(gap$id, prior$id), identical(gap$values != prior$values, gap$id %in% paste0("ttr_", ids)),
          gap$first_ready[gap$id == "ttr_wma_1"] == "43", gap$first_valid[gap$id == "ttr_wma_1"] == "44")
saved <- read(file.path(here, "../ldg3386"), "returns.csv")
current <- read(here, "returns.csv")
stopifnot(identical(saved[names(saved) != "engine"], current[names(current) != "engine"]),
          all(saved$engine != current$engine))
paths <- read(here, "paths.csv")
stopifnot(nrow(paths) == 42L, all(as.numeric(paths$fills) == 2 * as.numeric(paths$target)),
          identical(paths$series[paths$clock == "bars"], paths$series[paths$clock == "sessions"]))
cat("Verified all observations, keyed deltas, identities, lifetime effects, returns and sealed path records.\n")
