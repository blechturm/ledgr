# Scratch for the reading pass: per-call cost of single expressions at the
# measured sizes (run axis 1166, decision axis 503, 10 holdings). Synthetic
# identifiers; no data. Unpinned, so read these as orders of magnitude.
set.seed(1)
n <- 1166L; m <- 503L; h <- 10L
key <- unique(vapply(seq_len(3000L), function(i) paste(sample(LETTERS, sample(2:5, 1L), TRUE), collapse = ""), ""))[seq_len(n)]
ctx_pos <- sort(sample.int(n, m)); axis <- key[ctx_pos]
members <- axis[seq_len(m - 2L)]; extra <- axis[(m - 1L):m]
held_ids <- axis[sample.int(m, h)]
u <- stats::setNames(runif(m), axis); attr(u, "sizing_evidence") <- list(1)
axis_attr <- list(names = axis)
held_named <- stats::setNames(axis %in% held_ids, axis)
row_by_id <- stats::setNames(seq_len(n), key)
mat <- matrix(runif(n * 50L), n, 50L)
winner <- sample(0:5, m, TRUE); fact_ids <- paste0("f", 1:5)
cash <- 1e6 + 0.1; cash2 <- cash + 1e-10
pos <- numeric(n); pos[sample.int(n, h)] <- 100
pp <- as.POSIXct("2024-01-02 21:00:00", tz = "UTC"); pv <- rep(pp, 10L)
off <- cumsum(c(1L, rep(3L, n - 1L))); limit <- off + 3L; cur <- off; bound <- rep(c(-Inf, 1e9, 2e9), n)
counts <- new.env(); lookup <- list2env(list(build_counts = counts, cache = new.env()))
q10 <- runif(h); m10 <- runif(h); qm <- numeric(m); qm[1:10] <- 5; mm <- runif(m)
gross <- function(q, m) { v <- abs(q * m); v[which(q == 0)] <- 0; if (anyNA(v) || !all(is.finite(v))) NA_real_ else sum(v) }
t <- function(label, expr, reps = 20000L) {
  e <- substitute(expr); env <- parent.frame()
  best <- Inf
  for (k in 1:5) {
    t0 <- proc.time()[["elapsed"]]
    for (i in seq_len(reps)) eval(e, env)
    best <- min(best, (proc.time()[["elapsed"]] - t0) / reps)
  }
  base <- Inf
  for (k in 1:5) {
    t0 <- proc.time()[["elapsed"]]
    for (i in seq_len(reps)) eval(quote(NULL), env)
    base <- min(base, (proc.time()[["elapsed"]] - t0) / reps)
  }
  cat(sprintf("%8.2f us  %s\n", (best - base) * 1e6, label))
}
t("targets: u[universe] (m names)", u[axis])
t("targets: attributes(u) <- axis_attr", { v <- u; attributes(v) <- axis_attr; v })
t("isTRUE(all.equal(a, b, tolerance))", isTRUE(all.equal(as.numeric(cash), as.numeric(cash2), tolerance = 1e-8)))
t("abs(a - b) <= tol * abs(a)", abs(cash - cash2) <= 1e-8 * abs(cash))
t("ifelse(winner > 0, ids[pmax(winner, 1)], '') (m)", ifelse(winner > 0L, fact_ids[pmax(winner, 1L)], ""))
t("indexed fill of the same (m)", { o <- character(m); w <- winner > 0L; o[w] <- fact_ids[winner[w]]; o })
t("match(axis, key) (m in n)", match(axis, key))
t("match(held, key) (10 in n)", match(held_ids, key))
t("unname(row_by_id[axis]) (m in n)", unname(row_by_id[axis]))
t("as.logical(view$held[axis]) (m)", as.logical(held_named[axis]))
t("unname(view$held) (m)", unname(held_named))
t("unique(c(members, extra)) (m)", unique(c(members, extra)))
t("c(members, extra) (m)", c(members, extra))
t("axis %in% members (m)", axis %in% members)
t("axis %in% held (m, 10)", axis %in% held_ids)
t("held[!held %in% members] (10 in m)", held_ids[!held_ids %in% members])
t("anyNA + nzchar + anyDuplicated (m)", anyNA(axis) || any(!nzchar(axis)) || anyDuplicated(axis))
t("stats::setNames(x, axis) (m)", stats::setNames(winner, axis))
t("four as.numeric(mat[ctx_pos, col]) (m of n)", { as.numeric(mat[ctx_pos, 7L]); as.numeric(mat[ctx_pos, 8L]); as.numeric(mat[ctx_pos, 9L]); as.numeric(mat[ctx_pos, 10L]) })
t("four as.numeric(mat[TRUE, col]) (n)", { as.numeric(mat[TRUE, 7L]); as.numeric(mat[TRUE, 8L]); as.numeric(mat[TRUE, 9L]); as.numeric(mat[TRUE, 10L]) })
t("id_to_idx: setNames(seq_along(u), u) (m)", stats::setNames(as.integer(seq_along(axis)), as.character(axis)))
t("mat[, col] (n)", mat[, 7L])
t("is.finite(close) (n)", is.finite(pos))
t("which(abs(tq - pos) > tol) (m)", which(abs(qm - qm) > 1e-8))
t("marked gross, 10 holdings", gross(q10, m10))
t("marked gross, m with 10 nonzero", gross(qm, mm))
t("as.POSIXct(POSIXct, tz)", as.POSIXct(pp, tz = "UTC"))
t(".POSIXct(num, tz)", .POSIXct(1.7e9, tz = "UTC"))
t("pulses_posix[[i]]", pv[[3L]])
t("cursor seek with nothing to advance (n)", { nxt <- cur + 1L; can <- nxt < limit; adv <- can; adv[can] <- bound[nxt[can]] <= 5e8; any(adv) })
t("build_counts increment", { count <- lookup$build_counts[["close"]] %||% 0L; lookup$build_counts[["close"]] <- as.integer(count + 1L) })
t("inherits(NULL, a); inherits(NULL, b); is.null", { inherits(NULL, "ledgr_strategy_state_reset"); inherits(NULL, "ledgr_strategy_state_patch"); !is.null(NULL) })
t("stats::setNames(pos, ids) (n)", stats::setNames(pos, key))
t("pos != 0; any; sum (n)", { a <- pos != 0; if (any(a)) sum(pos[a] * pos[a]) })
