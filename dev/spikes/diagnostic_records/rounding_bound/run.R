# WS17 rounding bound (diagnostic-records synthesis, Section 2.3): does a
# stored position anchor equal the previous anchor plus the ledger's position
# deltas within a bound that never refuses a valid run?
#
# The product's lot kernel plays each case for one instrument; the check is
# then evaluated in DuckDB over the two things a validation has, the ledger's
# position deltas and the stored anchors. The rule of derivation.md:
#   - the chain starts at 0 and compares at every anchor except the opening
#     anchor; the opening postings count with the instrument's next boundary;
#   - |anchor - (previous + sum(delta))| <= gamma(8 (h + 1)) * running scale,
#     running scale = the largest of 1, |anchor| and sum |delta| so far;
#   - a value that is not finite refuses.
# with gamma(k) = k eps / (1 - k eps), eps = 2^-52, and h the instrument's
# position-affecting ledger events through the boundary. Each column below
# guts one part of it:
#   local            the scale of the boundary alone (the synthesis's candidate)
#   no_h             gamma(8), the event count dropped
#   through_opening  the chain run through the opening anchor (round 1)
#   no_guard         the comparison without the finite guard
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
# quantity), price. Opening lots sit in boundary 1. `imported` is the opening
# position the run was handed; the product shows it until the instrument's
# first later event and shows the book's net from then on. A disposition takes
# the shown position, as the product does (R/terminal-outcomes.R:151-175).
play <- function(ev, imported = NULL) {
  book <- ns$ledgr_lot_book(1L)
  ev$net <- NA_real_
  shown <- NULL
  for (i in seq_len(nrow(ev))) {
    d <- ev$delta[[i]]
    res <- switch(ev$op[[i]],
      open = ns$ledgr_lot_opening(book, 1L, d, ev$price[[i]]),
      fill = ns$ledgr_lot_fill(book, 1L, if (d > 0) 1L else -1L, abs(d), ev$price[[i]], 0),
      dispose = {
        ev$delta[[i]] <- -shown
        ns$ledgr_lot_disposition(book, 1L, if (shown > 0) -1L else 1L, abs(shown), ev$price[[i]])
      })
    book <- res$book
    ev$net[[i]] <- res$applied$position_after
    shown <- if (ev$op[[i]] == "open" && !is.null(imported)) imported else ev$net[[i]]
  }
  last <- !duplicated(ev$b, fromLast = TRUE)
  anc <- data.frame(b = ev$b[last], anchor = ev$net[last], opening = ev$op[last] == "open")
  if (!is.null(imported)) anc$anchor[anc$opening] <- imported
  list(ev = ev, anc = anc, lots = ns$ledgr_lot_book_live(book)$qty, net = book$net_by_inst[[1L]])
}

con <- DBI::dbConnect(duckdb::duckdb())
DBI::dbExecute(con, "PRAGMA threads=1")
check_sql <- function(through_opening) paste(
  "WITH e AS (SELECT ev.id, ev.delta,",
  if (through_opening) "ev.b cb" else paste(
    "CASE WHEN a.opening THEN MIN(CASE WHEN NOT a.opening THEN ev.b END) OVER (PARTITION BY ev.id)",
    "ELSE ev.b END cb"),
  "FROM ev JOIN anc a ON a.id = ev.id AND a.b = ev.b),",
  "g AS (SELECT id, cb b, SUM(delta) delta, SUM(ABS(delta)) magnitude, COUNT(*) n",
  "FROM e WHERE cb IS NOT NULL GROUP BY id, cb),",
  "w AS (SELECT g.*, a.anchor net, LAG(a.anchor, 1, 0) OVER o prev,",
  "SUM(g.n) OVER (o ROWS UNBOUNDED PRECEDING) h,",
  "MAX(GREATEST(1, ABS(a.anchor), g.magnitude)) OVER (o ROWS UNBOUNDED PRECEDING) running",
  "FROM g JOIN anc a ON a.id = g.id AND a.b = g.b WINDOW o AS (PARTITION BY g.id ORDER BY g.b))",
  "SELECT id, b, h, net, prev, delta, ABS(net - (prev + delta)) err,",
  "GREATEST(1, ABS(prev), magnitude, ABS(net)) local, running FROM w ORDER BY id, b"
)
exceeds <- function(err, bound) sum(is.finite(err) & is.finite(bound) & err > bound)
summarise <- function(name, played, refused = 0L) {
  stack <- function(part, cols) do.call(rbind, lapply(seq_along(played), function(i) {
    x <- played[[i]][[part]]
    cbind(id = rep(i, nrow(x)), x[cols])
  }))
  DBI::dbWriteTable(con, "ev", stack("ev", c("b", "delta")), overwrite = TRUE)
  DBI::dbWriteTable(con, "anc", stack("anc", c("b", "anchor", "opening")), overwrite = TRUE)
  z <- DBI::dbGetQuery(con, check_sql(FALSE))
  t <- DBI::dbGetQuery(con, check_sql(TRUE))
  bound <- gam(8 * (z$h + 1)) * z$running
  nonfinite <- !is.finite(z$err) | !is.finite(bound)
  damaged <- abs((z$net + 0.125) - (z$prev + z$delta))
  data.frame(
    case = name, sequences = length(played), events = sum(vapply(played, function(p) nrow(p$ev), 1L)),
    compared = nrow(z), kernel_refused = refused,
    max_err = trimws(formatC(max(z$err), digits = 6, format = "g")),
    exceed = exceeds(z$err, bound),
    nonfinite = sum(nonfinite),
    exceed_local = exceeds(z$err, gam(8 * (z$h + 1)) * z$local),
    exceed_no_h = exceeds(z$err, gam(8) * z$running),
    exceed_through_opening = exceeds(t$err, gam(8 * (t$h + 1)) * t$running),
    max_ratio = trimws(formatC(max((z$err / bound)[!nonfinite], 0), digits = 4, format = "g")),
    damage_0125_refused = paste0(sum(nonfinite | damaged > bound), "/", nrow(z)),
    damage_0125_refused_no_guard = paste0(exceeds(damaged, bound), "/", nrow(z)),
    stringsAsFactors = FALSE
  )
}
ev <- function(op, delta, b = seq_along(delta), price = 10) {
  data.frame(b = b, op = rep_len(op, length(delta)), delta = delta, price = price, stringsAsFactors = FALSE)
}

# Named cases. Each exists because a bound or the kernel can fail on it.
tiny <- 2^-33 * (1 + 2^-20)      # just over half an ulp of 2^20: every buy rounds up
drifted <- (1000 + 0.1) - 1000   # the net a book shows after buy 1000, buy 0.1, sell 1000
cases <- list(
  plain4 = list(ev("fill", c(1000, 0.1, -1000, -0.1))),
  drift200 = list(ev("fill", c(2^20, rep(tiny, 200L), -2^20, -sum(rep(tiny, 200L))))),
  deep1000 = list(ev("fill", c(rep(0.1, 1000L), -sum(rep(0.1, 1000L))))),
  dust_snap = list(ev("fill", c(0.1, 0.1, 0.1, -0.3))),
  opposed_lots = list(ev(c("open", "open", "fill", "fill"), c(1e9, -1e9, -0.3, 0.3), b = c(1L, 1L, 2L, 3L))),
  dispose_clean = list(ev(c("open", "fill", "fill", "dispose"), c(100.5, 1.5, 2.25, 0), b = c(1L, 2L, 2L, 3L))),
  # A carried window: the lot is 0.1, the position handed over is the
  # predecessor's drifted net.
  carried_imported = list(ev(c("open", "fill", "fill"), c(0.1, 0.2, -0.3)), drifted),
  # Disposed before its first trade: the quantity is the handed-over position,
  # one ulp (2^-46) above the lot, which the kernel's dust tolerance absorbs.
  carried_dispose = list(ev(c("open", "dispose"), c(100.5, 0)), 100.5 + 2^-46),
  # The kernel accepts; the check's own turnover sum overflows.
  overflow = list(ev("fill", c(1e308, -1e308), b = c(1L, 1L), price = 1e-8)),
  # Not a bound case: the kernel refuses to dispose a net that rounding has
  # moved away from its lots (0.10000000000002274 held against a 0.1 lot).
  dispose_after_drift = list(ev(c("fill", "fill", "fill", "dispose"), c(1000, 0.1, -1000, 0)))
)
rows <- lapply(names(cases), function(name) {
  played <- tryCatch(do.call(play, unname(cases[[name]])), error = function(e) e)
  if (inherits(played, "error")) {
    return(data.frame(case = name, sequences = 1L, events = nrow(cases[[name]][[1L]]), compared = NA,
      kernel_refused = 1L, max_err = NA, exceed = NA, nonfinite = NA, exceed_local = NA, exceed_no_h = NA,
      exceed_through_opening = NA, max_ratio = NA, damage_0125_refused = class(played)[[1L]],
      damage_0125_refused_no_guard = NA, stringsAsFactors = FALSE))
  }
  summarise(name, list(played))
})

# Random search: mixed magnitudes, exact and near-exact closes, flips, and
# random grouping of consecutive events into boundaries. Every third sequence
# is a carried window: it opens with the lots and the cached net that an
# earlier random sequence ended with.
set.seed(20261213L)
generate <- function(n, lots = numeric()) {
  carried <- lots
  delta <- numeric(n)
  for (i in seq_len(n)) {              # `lots` steers the generator only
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
  fills <- ev("fill", delta, b = cumsum(c(TRUE, runif(n - 1L) < 0.7)))
  if (!length(carried)) return(fills)
  fills$b <- fills$b + 1L
  rbind(ev("open", carried, b = 1L), fills)
}
played <- list()
refused <- 0L
carried_windows <- 0L
for (s in seq_len(3000L)) {
  before <- NULL
  if (s %% 3L == 0L) {
    before <- tryCatch(play(generate(sample(c(8L, 30L), 1L))), error = function(e) NULL)
    if (!length(before$lots)) before <- NULL
  }
  one <- tryCatch(play(generate(sample(c(8L, 30L, 120L), 1L), before$lots), before$net),
                  error = function(e) NULL)
  if (is.null(one)) {
    refused <- refused + 1L
  } else {
    played[[length(played) + 1L]] <- one
    carried_windows <- carried_windows + !is.null(before)
  }
}
rows[[length(rows) + 1L]] <- summarise(sprintf("random3000 (%d carried)", carried_windows), played, refused)

DBI::dbDisconnect(con, shutdown = TRUE)
utils::write.csv(do.call(rbind, rows), file.path(out_dir, "cases.csv"), row.names = FALSE, na = "")
