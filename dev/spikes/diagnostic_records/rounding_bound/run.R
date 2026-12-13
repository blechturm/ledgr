# WS17 rounding bound (diagnostic-records synthesis, Section 2.3): does a
# stored position anchor equal the previous anchor plus the ledger's position
# deltas within a bound that never refuses a valid run?
#
# The product's lot kernel plays each case for one instrument; the check is
# then evaluated in DuckDB, in the grouped form a validation would use. Three
# bounds are compared on every boundary:
#   local    gamma(8 (h + 1)) * max(1, |previous|, sum |delta|, |anchor|)
#            (the synthesis's candidate)
#   running  gamma(8 (h + 1)) * running max of max(1, |anchor|, sum |delta|)
#            (derivation.md)
#   no_h     gamma(8) * the running scale (the event count gutted)
# with gamma(k) = k eps / (1 - k eps), eps = 2^-52, and h the instrument's
# position-affecting ledger events through the boundary.
#   Rscript dev/spikes/diagnostic_records/rounding_bound/run.R <library> <output dir>
a <- commandArgs(trailingOnly = TRUE)
stopifnot(length(a) == 2L)
Sys.setenv(LEDGR_INTERNAL_DEBUG = "1")
suppressPackageStartupMessages(library(ledgr, lib.loc = a[[1L]]))
ns <- asNamespace("ledgr")
out_dir <- a[[2L]]
dir.create(out_dir, recursive = TRUE, showWarnings = FALSE)
eps <- 2^-52
gam <- function(k) k * eps / (1 - k * eps)

# One instrument through the kernel. `ev`: b (boundary), op, delta (signed
# quantity; a disposition takes the book's own net, as the product does).
play <- function(ev) {
  book <- ns$ledgr_lot_book(1L)
  ev$net <- NA_real_
  for (i in seq_len(nrow(ev))) {
    d <- ev$delta[[i]]
    res <- switch(ev$op[[i]],
      open = ns$ledgr_lot_opening(book, 1L, d, 10),
      fill = ns$ledgr_lot_fill(book, 1L, if (d > 0) 1L else -1L, abs(d), 10, 0),
      dispose = {
        before <- book$net_by_inst[[1L]]
        ev$delta[[i]] <- -before
        ns$ledgr_lot_disposition(book, 1L, if (before > 0) -1L else 1L, abs(before), 10)
      })
    book <- res$book
    ev$net[[i]] <- res$applied$position_after
  }
  ev
}

con <- DBI::dbConnect(duckdb::duckdb())
DBI::dbExecute(con, "PRAGMA threads=1")
check_sql <- paste(
  "WITH g AS (SELECT id, b, SUM(delta) delta, SUM(ABS(delta)) magnitude, COUNT(*) n,",
  "arg_max(net, seq) net FROM ev GROUP BY id, b),",
  "w AS (SELECT *, LAG(net, 1, 0) OVER o prev,",
  "SUM(n) OVER (o ROWS UNBOUNDED PRECEDING) h,",
  "MAX(GREATEST(1, ABS(net), magnitude)) OVER (o ROWS UNBOUNDED PRECEDING) running",
  "FROM g WINDOW o AS (PARTITION BY id ORDER BY b))",
  "SELECT id, b, h, net, prev, delta, ABS(net - (prev + delta)) err,",
  "GREATEST(1, ABS(prev), magnitude, ABS(net)) local, running FROM w ORDER BY id, b"
)
# Every boundary of every sequence in `evs` (a list of played event frames).
boundaries <- function(evs) {
  all <- do.call(rbind, lapply(seq_along(evs), function(i) {
    cbind(id = i, seq = seq_len(nrow(evs[[i]])), evs[[i]][c("b", "delta", "net")])
  }))
  DBI::dbWriteTable(con, "ev", all, overwrite = TRUE)
  z <- DBI::dbGetQuery(con, check_sql)
  z$bound_local <- gam(8 * (z$h + 1)) * z$local
  z$bound_running <- gam(8 * (z$h + 1)) * z$running
  z$bound_no_h <- gam(8) * z$running
  z
}
summarise <- function(name, evs, refused = 0L) {
  z <- boundaries(evs)
  damaged <- abs((z$net + 0.125) - (z$prev + z$delta)) > z$bound_running
  data.frame(
    case = name, sequences = length(evs), events = sum(vapply(evs, nrow, 1L)),
    boundaries = nrow(z), kernel_refused = refused,
    max_err = trimws(formatC(max(z$err), digits = 6, format = "g")),
    exceed_local = sum(z$err > z$bound_local),
    exceed_running = sum(z$err > z$bound_running),
    exceed_no_h = sum(z$err > z$bound_no_h),
    max_ratio_running = trimws(formatC(max(z$err / z$bound_running), digits = 4, format = "g")),
    damage_0125_refused = paste0(sum(damaged), "/", nrow(z)),
    stringsAsFactors = FALSE
  )
}
ev <- function(op, delta, b = seq_along(delta)) {
  data.frame(b = b, op = rep_len(op, length(delta)), delta = delta, stringsAsFactors = FALSE)
}

# Named cases. Each exists because a bound or the kernel can fail on it.
tiny <- 2^-33 * (1 + 2^-20)      # just over half an ulp of 2^20: every buy rounds up
cases <- list(
  plain4 = ev("fill", c(1000, 0.1, -1000, -0.1)),
  big4 = ev("fill", c(1e9, 0.1, -1e9, -0.1)),
  drift200 = ev("fill", c(2^20, rep(tiny, 200L), -2^20, -sum(rep(tiny, 200L)))),
  deep1000 = ev("fill", c(rep(0.1, 1000L), -sum(rep(0.1, 1000L)))),
  dust_snap = ev("fill", c(0.1, 0.1, 0.1, -0.3)),
  flip = ev("fill", c(0.7, -1.1, 0.4, 1.5, -4.25, 2.75)),
  carried_lots = ev(c("open", "open", "open", "open", "fill", "fill", "fill"),
                    c(1e9, 0.1, 0.2, 3e-7, -1e9, -0.25, -0.05), b = c(1L, 1L, 1L, 1L, 2L, 3L, 4L)),
  opposed_lots = ev(c("open", "open", "fill", "fill"), c(1e9, -1e9, -0.3, 0.3), b = c(1L, 1L, 2L, 3L)),
  dispose_clean = ev(c("open", "fill", "fill", "dispose"), c(100.5, 1.5, 2.25, 0), b = c(1L, 2L, 2L, 3L)),
  # Not a bound case: the kernel refuses to dispose a net that rounding has
  # moved away from its lots (0.10000000000002274 held against a 0.1 lot).
  dispose_after_drift = ev(c("fill", "fill", "fill", "dispose"), c(1000, 0.1, -1000, 0))
)
rows <- lapply(names(cases), function(name) {
  played <- tryCatch(play(cases[[name]]), error = function(e) e)
  if (inherits(played, "error")) {
    return(data.frame(case = name, sequences = 1L, events = nrow(cases[[name]]), boundaries = NA,
      kernel_refused = 1L, max_err = NA, exceed_local = NA, exceed_running = NA, exceed_no_h = NA,
      max_ratio_running = NA, damage_0125_refused = class(played)[[1L]], stringsAsFactors = FALSE))
  }
  summarise(name, list(played))
})

# Random search: mixed magnitudes, exact and near-exact closes, flips, and
# random grouping of consecutive events into boundaries.
set.seed(20261213L)
generate <- function(n) {
  delta <- numeric(n)
  lots <- numeric()                      # steers the generator only
  for (i in seq_len(n)) {
    kind <- sample.int(6L, 1L)
    pos <- sum(lots)
    q <- if (kind == 1L && length(lots)) {
      -lots[[1L]]
    } else if (kind == 2L && pos != 0) {
      -pos
    } else if (kind == 3L && pos != 0) {
      -pos * (1 + sample(c(-1, 1), 1L) * 2^-sample(40:52, 1L))
    } else if (kind == 4L && pos != 0) {
      -pos * runif(1L, 0.1, 2.5)
    } else {
      sample(c(-1, 1), 1L) * signif(runif(1L, 0.1, 9.9), sample.int(7L, 1L)) * 10^sample(-8:9, 1L)
    }
    if (!is.finite(q) || q == 0) q <- 0.1
    delta[[i]] <- q
    rem <- q
    while (length(lots) && rem != 0 && sign(lots[[1L]]) != sign(rem)) {
      take <- min(abs(lots[[1L]]), abs(rem))
      lots[[1L]] <- lots[[1L]] + sign(rem) * take
      rem <- rem - sign(rem) * take
      if (abs(lots[[1L]]) <= eps * max(1, abs(q))) lots <- lots[-1L]
      if (abs(rem) <= eps * max(1, abs(q))) rem <- 0
    }
    if (rem != 0) lots <- c(lots, rem)
  }
  ev("fill", delta, b = cumsum(c(TRUE, runif(n - 1L) < 0.7)))
}
played <- list()
refused <- 0L
for (s in seq_len(3000L)) {
  one <- tryCatch(play(generate(sample(c(8L, 30L, 120L), 1L))), error = function(e) NULL)
  if (is.null(one)) refused <- refused + 1L else played[[length(played) + 1L]] <- one
}
rows[[length(rows) + 1L]] <- summarise("random3000", played, refused)

DBI::dbDisconnect(con, shutdown = TRUE)
utils::write.csv(do.call(rbind, rows), file.path(out_dir, "cases.csv"), row.names = FALSE, na = "")
