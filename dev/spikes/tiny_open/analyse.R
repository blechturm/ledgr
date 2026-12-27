# Rscript --vanilla analyse.R opens.csv OUTPUT_DIR
a <- commandArgs(TRUE)
x <- read.csv(a[1])
fixtures <- c("tiny_bars", "tiny_facts")
arms <- c("base", "initial", "fixed")
stopifnot(nrow(x) == 12 * 2 * 3 * 21, !anyNA(x), all(is.finite(x$open_ms) & x$open_ms > 0),
          all(is.finite(x$batch_wall_ms)), setequal(x$build, arms), setequal(x$fixture, fixtures),
          all(x$schema == ifelse(x$build == "base", 134L, 135L)),
          all(grepl("^[0-9a-f]{64}$", x$root)),
          nrow(unique(x[c("fixture", "schema", "root")])) == 4L)
groups <- split(x, interaction(x$block, x$fixture, x$build))
z <- do.call(rbind, lapply(groups, function(g) {
  stopifnot(identical(g$call, 1:21), length(unique(g$position)) == 1L,
            length(unique(g$batch_wall_ms)) == 1L, g$batch_wall_ms[1] >= sum(g$open_ms[-1]))
  data.frame(g[1, c("block","fixture","build","position")], first = g$open_ms[1],
             batch = mean(g$open_ms[-1]), cycle = g$batch_wall_ms[1] / 20)
}))
stopifnot(setequal(z$block, 1:12), setequal(z$position, 1:3),
          all(with(z, table(block,fixture,position)) == 1L),
          all(with(z, table(fixture,build,position)) == 4L))
stats <- changes <- list()
for (f in fixtures) {
  g <- z[z$fixture == f, ]
  orderings <- tapply(g$build[order(g$position)], g$block[order(g$position)], paste, collapse = "-")
  stopifnot(length(unique(orderings)) == 6L, all(table(orderings) == 2L))
  for (metric in c("first", "batch", "cycle")) {
    m <- sapply(arms, function(k) {
      rows <- g[g$build == k, ]
      rows[[metric]][match(1:12, rows$block)]
    })
    for (arm in arms) {
      v <- m[, arm]
      stats[[length(stats)+1L]] <- data.frame(fixture=f, metric=metric, build=arm,
        median_ms=median(v), q25_ms=unname(quantile(v,.25)), q75_ms=unname(quantile(v,.75)))
    }
    for (comparison in list(c("initial","base"), c("fixed","initial"), c("fixed","base"))) {
      d <- m[,comparison[1]] - m[,comparison[2]]
      positions <- function(k) {
        rows <- g[g$build == k, ]
        rows$position[match(1:12, rows$block)]
      }
      before <- positions(comparison[1]) < positions(comparison[2])
      stopifnot(sum(before) == 6L)
      changes[[length(changes)+1L]] <- data.frame(fixture=f, metric=metric,
        delta=paste(comparison, collapse="-"), median_ms=median(d),
        third_ms=sort(d)[3], tenth_ms=sort(d)[10], faster=sum(d < 0), slower=sum(d > 0),
        before_ms=median(d[before]), after_ms=median(d[!before]))
    }
  }
}
save_table <- function(lst, name) {
  v <- do.call(rbind, lst)
  v[endsWith(names(v), "_ms")] <- lapply(v[endsWith(names(v), "_ms")], round, 3)
  write.csv(v, file.path(a[2],name), row.names = FALSE)
}
save_table(stats, "levels.csv")
save_table(changes, "changes.csv")
