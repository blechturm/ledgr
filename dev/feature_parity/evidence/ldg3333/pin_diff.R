# Lists the observations in which a build's harness record differs from the
# pin's, outside the declared cases. Values are digests or short texts.
#   Rscript pin_diff.R <pin observations.csv> <build observations.csv> <declared_cases.csv>
a <- commandArgs(TRUE)
rd <- function(f) utils::read.csv(f, stringsAsFactors = FALSE, na.strings = character(), colClasses = "character")
p <- rd(a[[1L]]); b <- rd(a[[2L]])
dec <- utils::read.csv(a[[3L]], stringsAsFactors = FALSE, comment.char = "#", colClasses = "character")
cat("declared file columns:", names(dec), "rows", nrow(dec), "\n")
key <- function(d) paste(d$family, d$case, d$component, sep = " | ")
p$key <- key(p); b$key <- key(b)
cat("pin rows", nrow(p), "build rows", nrow(b), "only pin", sum(!p$key %in% b$key), "only build", sum(!b$key %in% p$key), "\n")
extra <- b[!b$key %in% p$key, ]
print(table(extra$family, extra$component))
m <- merge(p[c("key", "family", "case", "component", "value")], b[c("key", "value")], by = "key", suffixes = c(".pin", ".build"))
d <- m[m$value.pin != m$value.build, ]
cat("shared rows differing", nrow(d), "\n")
print(table(d$family, d$component))
e <- d[d$family == "e2e", ]
for (i in seq_len(nrow(e))) cat(e$case[[i]], "|", e$component[[i]], "\n  pin  :", substr(e$value.pin[[i]], 1L, 400L), "\n  build:", substr(e$value.build[[i]], 1L, 400L), "\n")
