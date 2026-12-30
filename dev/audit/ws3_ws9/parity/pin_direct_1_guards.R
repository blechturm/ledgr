# Usage: Rscript --vanilla pin_direct_1_guards.R <current-lib> <checkout> <records> <fresh-out>
# Run the comparator's own loop on scratch copies after its read-only checks.
args <- commandArgs(TRUE)
script <- parse(file.path(args[2], "dev/audit/ws3_ws9/parity/pin_direct_1_stored.R"))
at <- which(vapply(script, function(x) is.call(x) && identical(x[[1]], as.name("for")) &&
  identical(x[[3]], quote(seq_len(nrow(om)))), TRUE))
stopifnot(length(at) == 1L)
eval(script[seq_len(at - 1L)])
base_out <- out
om <- subset(om, kind == "K1" & case == "s2_cost_chain/run")
stopifnot(nrow(om) == 1L)
original <- get_current("s2_cost_chain")$run$equity_curve
rules <- pnl
target <- which(rules[[1]]$realized_pnl != rules[[2]]$realized_pnl)[1]
id <- paste(rules[[2]]$run_id[target], rules[[2]]$ts_utc[target], sep = ";")
j <- match(id, key(canonical(original, "equity_curve"), "equity_curve"))
stopifnot(!is.na(j))
observed <- list()
for (probe in c("current_value", "rule_value", "removed", "duplicate")) {
  out <- file.path(base_out, probe)
  dir.create(out)
  d <- original
  pnl <- rules
  if (probe == "current_value") d$realized_pnl[j] <- d$realized_pnl[j] + 1
  if (probe == "rule_value") pnl[[2]]$realized_pnl[target] <- pnl[[2]]$realized_pnl[target] + 1
  if (probe == "removed") d <- d[-j, ]
  if (probe == "duplicate") d <- rbind(d, d[j, ])
  cache$s2_cost_chain$run$equity_curve <- d
  schema <- rows <- digests <- counts <- list()
  msg <- tryCatch({eval(script[[at]]); emit(); "completed"}, error = conditionMessage)
  if (probe == "duplicate") {
    if (!msg %in% c("Duplicated stored-table key", "a0: key (run_id,ts_utc) is not unique in equity_curve")) stop(msg)
  } else {
    z <- do.call(rbind, rows)
    hit <- z[z$key == id, ]
    stopifnot(nrow(hit) == 1L, hit$owner == "")
    if (probe == "removed") {
      stopifnot(msg == "completed", hit$state == "unavailable evidence",
                sum(z$state == "unavailable evidence") == 1L)
    } else stopifnot(startsWith(msg, "possible behavioural difference"),
                     hit$state == "possible behavioural difference",
                     sum(z$state == hit$state) == 1L)
  }
  observed[[probe]] <- data.frame(synthetic = probe, key = id, response = msg,
    result = if (probe == "duplicate") "refused" else hit$state)
}
out <- base_out
write(do.call(rbind, observed), "guard_observations.csv")
