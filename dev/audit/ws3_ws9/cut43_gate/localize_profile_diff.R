# Compares two profiles of localize.R, function by function, scaled to wall
# seconds per read. The sampler on this host records about a third of the
# wall time, evenly, so each profile is scaled by reads' wall time over its
# sampled time.
#   Rscript localize_profile_diff.R <a rprof.out> <b rprof.out> <a seconds per read> <b seconds per read> <reads> [rows]
a <- commandArgs(TRUE)
reads <- as.numeric(a[[5L]])
rows <- if (length(a) > 5L) as.integer(a[[6L]]) else 45L
one <- function(path, per_read) {
  s <- summaryRprof(path)
  scale <- per_read * reads / s$sampling.time
  t <- s$by.total
  data.frame(fn = gsub("\"", "", rownames(t)), total = t$total.time * scale / reads, self = t$self.time * scale / reads,
    stringsAsFactors = FALSE)
}
x <- one(a[[1L]], as.numeric(a[[3L]]))
y <- one(a[[2L]], as.numeric(a[[4L]]))
m <- merge(x, y, by = "fn", all = TRUE, suffixes = c("_a", "_b"))
m[is.na(m)] <- 0
m$total_change <- m$total_b - m$total_a
m$self_change <- m$self_b - m$self_a
options(width = 200)
fmt <- function(d) { d[-1L] <- lapply(d[-1L], round, 3); d }
cat("Largest changes in total time per read (seconds, b minus a):\n")
print(fmt(utils::head(m[order(-abs(m$total_change)), ], rows)), row.names = FALSE)
cat("\nLargest changes in self time per read (seconds, b minus a):\n")
print(fmt(utils::head(m[order(-abs(m$self_change)), c("fn", "self_a", "self_b", "self_change")], rows)), row.names = FALSE)
cat(sprintf("\nsum of self changes %.3f s per read\n", sum(m$self_change)))
