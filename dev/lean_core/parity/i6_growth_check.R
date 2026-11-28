# LDG-3292 item 6: the rejection-heavy growth witness for the typed
# rejection record (rj / nrj / rcap in R/fold-loop.R; holistic A H9, B H4;
# LDG-3290). Reads the probe's frozen observations of one candidate run of
# i6_reject_heavy (i6_bound.R --growth=1: each growth of the record, and the
# record at publication, as the terminal expansion reads it) and the pin's
# outcome of the same workload (i6_pin_extra.R). Loads no ledgr.
#
#   Rscript i6_growth_check.R --growth=<growth_i6_reject_heavy_debug<d>.rds>
#     --pin=<pin records>/gate/i6_reject_heavy.rds --out=<csv> [--expect-fail=1]
#
# Checks:
# - growth: the record starts at 64 rows and doubles at least three times
#   (each observed capacity twice the last, its columns that long), the last
#   capacity holding the used count;
# - used prefix: at publication every column has the capacity's length, the
#   used count equals the sum of the per-pulse counts (hd_nrej), and every
#   row past it is unused (NA, as growth pads);
# - ordering: the prefix is pulse-ordered, and within each pulse the early
#   rejections (no execution bar, no execution pulse) precede the
#   affordability rejections (insufficient_cash), as the plan lists them;
# - against the pin: the prefix, row by row in order, equals the pin's
#   execution/no_fill diagnostics (in diagnostic_seq order): pulse time,
#   instrument, reason code and reasons, target, quantity (position), price
#   (resolved price), execution time and target before risk.
# --expect-fail=1 (the control rejection_order_swapped_at_growth): exits 0
# only when the pin comparison fails.
local({
  argv <- commandArgs(TRUE)
  a <- function(n, d = NULL) { v <- grep(paste0("^--", n, "="), argv, value = TRUE); if (length(v)) sub(paste0("^--", n, "="), "", v[[1L]]) else d }
  assign("gc_", list(growth = a("growth"), pin = a("pin"), out = a("out"), expect_fail = identical(a("expect-fail", "0"), "1")), globalenv())
})
g <- readRDS(gc_$growth)
pin <- readRDS(gc_$pin)
rows <- list()
note <- function(check, ok, detail) rows[[length(rows) + 1L]] <<- data.frame(check = check, ok = isTRUE(ok), detail = detail, stringsAsFactors = FALSE)
grows <- do.call(rbind, g$grows)
caps <- c(64, grows[, "rcap"])
note("growth", nrow(grows) >= 3L && all(diff(caps) == caps[-length(caps)]) && all(grows[, "length"] == grows[, "rcap"]),
     sprintf("%d growths: %s", nrow(grows), paste(caps, collapse = " > ")))
if (length(g$records) != 1L) stop("expected one publication record, found ", length(g$records), call. = FALSE)
r <- g$records[[1L]]
p <- r$prefix
note("final_capacity", r$rcap == caps[[length(caps)]] && r$nrj <= r$rcap && r$nrj > 64L * 4L,
     sprintf("used %d of %d (initial 64)", r$nrj, r$rcap))
note("used_prefix", all(r$lengths == r$rcap) && all(lengths(p) == r$nrj) && sum(r$hd_nrej) == r$nrj &&
       all(vapply(r$tail_unused, function(v) all(is.na(v)), logical(1L))),
     sprintf("columns %s long, prefix %d, sum(hd_nrej) %d, %d unused rows all NA: %s", paste(unique(r$lengths), collapse = "/"), r$nrj,
             sum(r$hd_nrej), length(r$tail_unused[[1L]]), all(vapply(r$tail_unused, function(v) all(is.na(v)), logical(1L)))))
late <- p$primary == "insufficient_cash"
within <- tapply(late, p$pulse, function(x) !is.unsorted(x))
note("ordering", !is.unsorted(p$pulse) && all(within) && any(!late) && any(late) &&
       all(tabulate(p$pulse, length(r$hd_nrej)) == r$hd_nrej),
     sprintf("pulse-ordered %s; early before affordability in %d of %d pulses; early %d, affordability %d",
             !is.unsorted(p$pulse), sum(within), length(within), sum(!late), sum(late)))
d <- pin$run$run_diagnostics
d <- d[d$outcome == "no_fill", ]
d <- d[order(as.integer(d$diagnostic_seq)), ]
iso <- function(x) ifelse(is.na(x), NA_character_, format(.POSIXct(x, tz = "UTC"), "%Y-%m-%dT%H:%M:%SZ"))
num <- function(cell, v) { x <- suppressWarnings(as.numeric(cell)); (is.na(x) & is.na(v)) | (!is.na(x) & !is.na(v) & x == v) }
same <- nrow(d) == r$nrj
fields <- if (same) list(
  ts_utc = d$ts_utc == r$pulses_iso[p$pulse],
  instrument_id = d$instrument_id == r$ids[p$pos],
  reason_code = d$reason_code == p$primary,
  reasons = d$reasons == p$reasons,
  target = num(d$target, p$target),
  quantity = num(d$quantity, p$position),
  price = num(d$price, p$resolved_price),
  execution_ts_utc = (is.na(d$execution_ts_utc) & is.na(p$exec_ts)) | (!is.na(d$execution_ts_utc) & d$execution_ts_utc == iso(p$exec_ts)),
  target_before_risk = num(d$target_before_risk, p$strategy_target)) else list()
bad <- if (same) names(fields)[!vapply(fields, function(x) all(x %in% TRUE), logical(1L))] else "row count"
first <- if (same && length(bad)) min(which(!fields[[bad[[1L]]]] %in% TRUE)) else NA_integer_
note("against_pin", same && !length(bad),
     sprintf("pin no_fill rows %d, prefix %d; differing fields: %s%s", nrow(d), r$nrj, if (length(bad)) paste(bad, collapse = ", ") else "none",
             if (!is.na(first)) sprintf(" (first at row %d)", first) else ""))
out <- do.call(rbind, rows)
utils::write.csv(out, gc_$out, row.names = FALSE)
print(out, right = FALSE, row.names = FALSE)
if (gc_$expect_fail) {
  ok <- !out$ok[out$check == "against_pin"]
  cat(if (ok) "GROWTH CONTROL CAUGHT\n" else "GROWTH CONTROL MISSED\n")
  quit(save = "no", status = if (ok) 0L else 1L)
}
if (!all(out$ok)) quit(save = "no", status = 1L)
cat("GROWTH WITNESS PASS\n")
