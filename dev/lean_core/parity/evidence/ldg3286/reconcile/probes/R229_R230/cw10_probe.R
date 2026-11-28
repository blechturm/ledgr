# R229 and R230 (correction round 1, review F1): the two CW-10 replacement witnesses of
# LDG-3285 dispositions.csv (read_fast_path, state_view_fast). Preparatory evidence on the
# installed pin plus the candidate lean core: the literal expected outcomes hold on the pin,
# on the candidate's fast paths, and each registered fault is rejected. The final run is on
# the merged $.ledgr_pulse_context and ledgr_strategy_state_view (Cut 28 gate).
#   Rscript cw10_probe.R <repo> <pin library> <out dir>
a <- commandArgs(TRUE)
repo <- a[[1L]]; lib <- a[[2L]]; out <- a[[3L]]
source(file.path(repo, "dev", "lean_core", "load.R"))
lean <- lean_core_load(lib, debug = FALSE)
ns <- asNamespace("ledgr")
pin_dollar <- get("$.ledgr_pulse_context", envir = ns)
ts <- as.POSIXct("2020-01-02", tz = "UTC")
ctx <- ns$ledgr_pulse_context("cw10", ts, c("AAA", "BBB"),
  data.frame(instrument_id = c("AAA", "BBB"), ts_utc = ts, open = 1, high = 1, low = 1, close = c(10, 20), volume = 1),
  cash = 100, equity = 100)

# Expected outcomes (R229), written literally: first condition class and message (R 4.6.1).
# A first guess of the classes (an earlier run of this probe) was wrong for every invalid
# name; these are the pin method's outcomes, which the merged method keeps as its
# fallback (addendum 1 rule 1). Three are base-R errors.
expected <- list(
  na = c("ledgr_unknown_context_field", "Unknown pulse context field `NA`."),
  empty = c("simpleError", "invalid first argument"),
  two = c("simpleError", "'length = 2' in coercion to 'logical(1)'"),
  number = c("simpleError", "invalid first argument"))
names_in <- list(na = NA_character_, empty = "", two = c("cash", "equity"), number = 1)
outcome <- function(f, nm) tryCatch({ f(ctx, nm); "value" }, error = function(e) c(class(e)[[1L]], conditionMessage(e)))
# Replaces the one statement of fn's body (searched recursively) identical to `old`.
mutate <- function(fn, old, new) {
  old <- str2lang(old); new <- str2lang(new); hits <- 0L
  swap <- function(e) {
    if (identical(e, old)) { hits <<- hits + 1L; return(new) }
    if (is.call(e)) for (i in seq_along(e)) if (!identical(e[[i]], quote(expr = ))) e[[i]] <- swap(e[[i]])
    e
  }
  b <- swap(body(fn))
  stopifnot(hits == 1L)
  g <- fn
  body(g) <- b
  g
}
narrowed <- mutate(lean$lean_ctx_dollar,
  "if (!is.character(name) || length(name) != 1L || is.na(name) || !nzchar(name)) return(lean_pin_ctx_dollar(x, name))",
  "if (identical(name, \"\")) return(lean_pin_ctx_dollar(x, name))")
rows <- lapply(names(names_in), function(k) data.frame(case = k,
  expected = paste(expected[[k]], collapse = " "),
  pin = paste(outcome(pin_dollar, names_in[[k]]), collapse = " "),
  candidate = paste(outcome(lean$lean_ctx_dollar, names_in[[k]]), collapse = " "),
  narrowed_fault = paste(outcome(narrowed, names_in[[k]]), collapse = " ")))
r229 <- do.call(rbind, rows)
# R230: the shared-view path keeps the list class.
state <- list(month = "2026-10", count = 2L)
cls_expected <- c("ledgr_strategy_state_view", "list")
view_fault <- mutate(lean$lean_strategy_view,
  "class(view) <- c(\"ledgr_strategy_state_view\", \"list\")", "class(view) <- \"ledgr_strategy_state_view\"")
r230 <- data.frame(case = "named state list",
  expected = paste(cls_expected, collapse = " "),
  pin = paste(class(ns$ledgr_strategy_state_view(state)), collapse = " "),
  candidate = paste(class(lean$lean_strategy_view(state)), collapse = " "),
  narrowed_fault = paste(class(view_fault(state)), collapse = " "))
res <- rbind(cbind(row = "R229", r229), cbind(row = "R230", r230))
dir.create(out, showWarnings = FALSE, recursive = TRUE)
utils::write.csv(res, file.path(out, "cw10_probe.csv"), row.names = FALSE)
print(res, right = FALSE)
stopifnot(all(res$pin == res$expected), all(res$candidate == res$expected),
  any(r229$narrowed_fault != r229$expected), r230$narrowed_fault != r230$expected)
cat("CW-10 PASS: expected outcomes hold on the pin and the candidate; both faults are rejected\n")
