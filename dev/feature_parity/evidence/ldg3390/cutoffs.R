# Rscript --vanilla cutoffs.R <feature-parity-root> <scratch> <base|candidate>
library(ledgr)
ns <- asNamespace("ledgr")
args <- commandArgs(TRUE)
source(file.path(args[1], "corpus.R"))
subs <- fx_substrates()
cases <- fx_read_entry_cases(fx_defs())
bands <- Filter(function(x) x$substrate == "panel_carry5" &&
                  grepl("parameterized_bundle:bbands_(dn|up)", x$name), cases)
stopifnot(length(bands) == 2L)
panel <- subs$panel_carry5
values <- lapply(bands, function(x) lapply(panel$instrument_ids, function(i)
  ns$ledgr_history_feature_planes(panel, i, x$def)))
file <- file.path(args[2], "bands.rds")
if (args[3] == "base") {
  saveRDS(values, file)
} else {
  old <- readRDS(file)
  for (j in 1:2) for (i in seq_along(panel$instrument_ids)) {
    a <- old[[j]][[i]]
    z <- values[[j]][[i]]
    remove <- c("required_input_count", "carried_input_count", "carried_input_share")
    keep <- setdiff(names(a), remove)
    stopifnot(identical(a[keep], z[keep]), all(is.na(z[remove])))
  }
  cat("BBands differs only in bounded-window disclosures\n")
  for (tag in c("hostile_carry2", "hostile_outcarry")) for (id in c("AAA", "CCC")) {
    s <- subs[[tag]]
    def <- ledgr_ind_ttr("SMA", "close", n = 3)
    ix <- which(vapply(seq_along(s$axis), function(i) {
      h <- ns$ledgr_history_feature_planes(s, id, def, cutoff = s$axis[i])
      h$calculation_valid[i]
    }, TRUE))
    cat(tag, id, ix, "\n")
    stopifnot(identical(ix, if (id == "AAA") c(3L, 4L, 5L, 10L) else c(3L, 10L)))
  }
}
