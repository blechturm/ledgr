# Run against WS92, before any provider changes. Build a disposable
# expectation from the frozen pin, the reviewed native delta and five
# declaration-only changes. No candidate observation supplies a value.
library(ledgr)
args <- commandArgs(TRUE)
root <- args[1]
ns <- asNamespace("ledgr")
stopifnot(startsWith(ns$ledgr_feature_engine_version(), "e8677360"))
pin <- read.csv(file.path(root, "emitted_pin_expected.csv"), colClasses = "character")
native <- read.csv(file.path(root, "evidence/ldg3387/emitted.csv"))
ix <- match(native$component, pin$name)
stopifnot(length(ix) == 12, identical(pin$value[ix], native$base))
pin$value[ix] <- native$candidate
forms <- list(ttr_atr_sma = ledgr_ind_ttr("ATR", "hlc", output = "atr", n = 20, maType = "SMA"),
              ttr_mfi = ledgr_ind_ttr("MFI", "hlcv", n = 14),
              param_ttr_sma_7 = ledgr_ind_ttr("SMA", "close", n = 7L))
for (id in names(forms)) {
  ind <- forms[[id]]
  stopifnot(ind$history_class == "bounded")
  def <- ns$ledgr_precompute_feature_def_from_indicator(ind)
  get_values <- function(d) c(active_fingerprint = ns$ledgr_active_feature_fingerprint(d),
    declarations = digest::digest(ns$ledgr_feature_def_declarations(d), algo = "sha256"))
  before <- get_values(def)
  def$history_class <- "history_dependent"
  def$gap_contract <- NULL
  after <- get_values(def)
  use <- if (id == "param_ttr_sma_7") 1L else 1:2
  at <- match(paste(names(before)[use], id, sep = ":"), pin$name)
  stopifnot(all(pin$value[at] == before[use]), all(after[use] != before[use]))
  pin$value[at] <- after[use]
}
stopifnot(dir.create(args[2]))
file.copy(file.path(root, c("emitted_pin.R", "emitted_pin_controls.R")), args[2])
write.csv(pin, file.path(args[2], "emitted_pin_expected.csv"), row.names = FALSE)
