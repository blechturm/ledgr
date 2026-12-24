# Resolve an ordinary catalogue definition under each build. Compare
# the economic fingerprints with the class-only and width changes apart.
library(ledgr)
args <- commandArgs(TRUE)
src <- parse(file.path(args[1], "tests/testthat/test-context-ttr-adapter.R"))
for (expr in src) if (is.call(expr) && identical(expr[[1]], quote(`<-`))) eval(expr)
bars <- ttr_bars()
cases <- ttr_cases()
for (n in 1:2) cases <- c(cases, list(list(fn = "WMA", input = "close", output = NULL, args = list(n = n))))
for (z in ttr_cases()) if (z$fn == "MACD" && is.null(z$args$percent)) {
  z$args$nFast <- 26
  z$args$nSlow <- 12
  cases <- c(cases, list(z))
}
compare <- function(case) {
  x <- ttr_indicator(case)
  def <- ledgr:::ledgr_precompute_feature_def_from_indicator(x)
  data.frame(id = x$id, width = x$requires_bars, history = x$history_class, carry = x$input_carry,
             base = def$fingerprint, active = ledgr:::ledgr_active_feature_fingerprint(def),
             raw = digest::digest(x$series_fn(bars), algo = "sha256"))
}
tab <- do.call(rbind, lapply(cases, compare))
write.csv(tab, args[2], row.names = FALSE)
if (length(args) == 3L) {
  old <- read.csv(args[3])
  stopifnot(identical(old$id, tab$id), identical(old$carry, tab$carry), identical(old$raw, tab$raw))
  width <- old$width != tab$width
  history <- old$history != tab$history
  stopifnot(sum(width) == 6L, sum(history & !width) == 15L,
            all(old$width[width] == 20L), all(tab$width[width] == 34L),
            identical(old$base != tab$base, width), identical(old$active != tab$active, width | history))
  print(table(width, history))
}
