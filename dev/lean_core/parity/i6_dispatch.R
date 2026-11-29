# LDG-3292 item 6, dispatch witness: loop_dispatch.R (Cut 15 decision 2)
# rehosted on the installed switched package, one debug mode per process
# (LEDGR_INTERNAL_DEBUG, observed). The lean state view (lean_strategy_view)
# merged into the package's ledgr_strategy_state_view (name map; deletion-
# readiness addendum 1 rule 2): its fast side is the `if` branch, its other
# side the copying `structure(lapply(...))`. Which side runs is counted by a
# function probe (helper-fold-probe.R, ledgr_test_fn_probe: a mark after
# each side's statement, the anchors read from the installed body), against
# the side loop_dispatch.R established independently; the pin side is the
# pin's own values (i6_pin_extra.R --dispatch=1, its fills and its
# ledgr_strategy_state_view on the same inputs).
#
#   LEDGR_INTERNAL_DEBUG=0|1 Rscript i6_dispatch.R --lib=<candidate> --pin=<dispatch_pin.rds> --out=<csv>
#
# Not rehosted: the outside-guarantee cases' debug refusal ("Lean state view
# differs from the pin's"): the debug comparison with the pin's view was
# deleted with the merge (lean_debug_same, name map `delete`); no row of
# ldg3285/dispositions.csv covers it. The cases still show the fast side
# taken and its value differing from the pin's copy (debug_refused NA).
here <- dirname(normalizePath(sub("^--file=", "", grep("^--file=", commandArgs(FALSE), value = TRUE)[[1L]]), winslash = "/"))
arg <- function(name) sub(paste0("^--", name, "="), "", grep(paste0("^--", name, "="), commandArgs(TRUE), value = TRUE)[[1L]])
lib <- normalizePath(arg("lib"), winslash = "/", mustWork = TRUE)
.libPaths(c(lib, .libPaths()))
suppressPackageStartupMessages(library(ledgr))
ns <- asNamespace("ledgr")
origin <- normalizePath(getNamespaceInfo("ledgr", "path"), winslash = "/")
if (!identical(origin, normalizePath(file.path(lib, "ledgr"), winslash = "/"))) stop("ledgr loaded from ", origin, call. = FALSE)
debug <- isTRUE(get(".ledgr_debug", envir = ns))
cat(sprintf("candidate %s, observed debug %s\n", origin, debug))
repo <- normalizePath(file.path(here, "..", "..", ".."), winslash = "/")
sys.source(file.path(repo, "tests/testthat/helper-fold-probe.R"), envir = globalenv())
source(file.path(here, "i6_dispatch_cases.R"))
pin <- readRDS(arg("pin"))
wd <- tempfile("i6_dispatch_wd_"); dir.create(wd); setwd(wd)
db <- tempfile(fileext = ".duckdb")
ledgr::ledgr_snapshot_close(ledgr::ledgr_snapshot_from_df(i6d_bars(), db_path = db, snapshot_id = "dispatch"))

view_body <- body(get("ledgr_strategy_state_view", envir = ns))
fast_anchor <- view_body[[2L]][[3L]][[2L]]   # class(values) <- c("ledgr_strategy_state_view", "list")
slow_anchor <- view_body[[3L]]               # structure(lapply(values, ...), class = ...)
stopifnot(identical(fast_anchor, quote(class(values) <- c("ledgr_strategy_state_view", "list"))),
          identical(slow_anchor[[1L]], as.name("structure")))
branches <- c("state_view:fast", "state_view:pin")
check <- function() {
  rec <- ledgr_test_fn_probe("ledgr_strategy_state_view", mark = list(
    list(id = "fast", after = fast_anchor), list(id = "pin", after = slow_anchor)), .env = environment())
  tally <- function(from) {
    evs <- rec$events[seq_len(length(rec$events) - from) + from]
    c(sum(vapply(evs, function(ev) ev$site == "fast" && ev$phase == "mark", logical(1L))),
      sum(vapply(evs, function(ev) ev$site == "pin" && ev$phase == "mark", logical(1L))))
  }
  view <- get("ledgr_strategy_state_view", envir = ns)
  rows <- list()
  for (id in names(i6d_workloads)) {
    w <- i6d_workloads[[id]]
    from <- length(rec$events)
    fills <- i6d_run(db, id, w)
    rows[[id]] <- data.frame(case = id, branch = branches, calls = tally(from), expected = w$expect,
                             matches_pin = identical(fills, pin$fills[[id]]), debug_refused = NA, stringsAsFactors = FALSE)
  }
  for (id in names(i6d_direct)) {
    from <- length(rec$events)
    got <- i6d_caught(view(i6d_direct[[id]]))
    rows[[paste0("direct_", id)]] <- data.frame(case = paste0("direct_", id), branch = branches, calls = tally(from),
      expected = c(i6d_expect_fast[[id]], !i6d_expect_fast[[id]]), matches_pin = identical(got, pin$direct[[id]]),
      debug_refused = NA, stringsAsFactors = FALSE)
  }
  for (id in names(i6d_outside)) {
    from <- length(rec$events)
    got <- i6d_caught(view(i6d_outside[[id]]))
    rows[[paste0("outside_", id)]] <- data.frame(case = paste0("outside_guarantee_", id), branch = branches, calls = tally(from),
      expected = c(TRUE, FALSE), matches_pin = identical(got, pin$outside[[id]]), debug_refused = NA, stringsAsFactors = FALSE)
  }
  do.call(rbind, rows)
}
out <- check()
out$debug <- as.integer(debug)
inside <- !startsWith(out$case, "outside_guarantee_")
out$ok <- (out$calls > 0L) == out$expected & ifelse(inside, out$matches_pin, !out$matches_pin)
recorded <- utils::read.csv(file.path(here, "evidence", "ldg3283", "loop_dispatch.csv"), stringsAsFactors = FALSE)
key <- paste(out$case, out$branch)
rk <- paste(recorded$case, recorded$branch)
out$recorded_calls <- recorded$calls[match(key, rk)]
out$recorded_matches_pin <- recorded$matches_pin[match(key, rk)]
out$recorded_debug_refused <- recorded$debug_refused[match(key, rk)]
out$same_side_as_record <- (out$calls > 0L) == (out$recorded_calls > 0L) & out$matches_pin == out$recorded_matches_pin
utils::write.csv(out, arg("out"), row.names = FALSE)
print(out, row.names = FALSE)
if (!all(out$ok) || !all(out$same_side_as_record)) quit(save = "no", status = 1L)
cat("DISPATCH OK\n")
