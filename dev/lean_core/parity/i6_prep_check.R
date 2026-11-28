# LDG-3292 item 6, preparation family: prep_check.R (LDG-3216) rehosted on
# the installed switched package. Runs i6_prep_parity.R for every recorded
# preparation run of LDG-3283's matrix (the fixture at hydration chunk widths
# 8 and 12, the three portable shapes and the three intraday shapes at the
# run width), each in a fresh process per debug mode (LEDGR_INTERNAL_DEBUG set
# for the child, the mode observed in its namespace), and each registered
# hydration mutation in both modes. Every parity run must pass and every
# mutation must fail. Each run is then compared with LDG-3283's recorded
# outcome on the pin's captures (evidence/ldg3283/prep_check_*.csv): the same
# checks, calls, failing checks and verdict, the two retired checks (packet,
# reader_packets: holistic A H5 deleted the bar packet) taken out of the
# recorded failing checks; a mutation recorded only with debug off must be
# caught with debug on too.
#
#   Rscript i6_prep_check.R --lib=<candidate> --pin=<pin library> --caps=<dir>
#     --caps-intraday=<dir> --source=<history-prepare.R> --scratch=<dir> --out=<csv>
#     [--jobs=3] [--sets=fixture,portable,intraday]
local({
  argv <- commandArgs(TRUE)
  a <- function(n, d = NULL) { v <- grep(paste0("^--", n, "="), argv, value = TRUE); if (length(v)) sub(paste0("^--", n, "="), "", v[[1L]]) else d }
  assign("pc", list(lib = a("lib"), pin = a("pin"), caps = a("caps"), caps_intraday = a("caps-intraday"), source = a("source"),
                    scratch = a("scratch"), out = a("out"), jobs = as.integer(a("jobs", "3")),
                    sets = strsplit(a("sets", "fixture,portable,intraday"), ",")[[1L]]), globalenv())
})
here <- dirname(normalizePath(sub("^--file=", "", grep("^--file=", commandArgs(FALSE), value = TRUE)[[1L]]), winslash = "/"))
ev <- file.path(here, "evidence", "ldg3283")
rscript <- file.path(R.home("bin"), "Rscript.exe")
dir.create(pc$scratch, recursive = TRUE, showWarnings = FALSE)
cap_path <- function(name) file.path(ifelse(startsWith(name, "prep_intraday"), pc$caps_intraday, pc$caps), paste0(name, ".rds"))
edge <- c("chunk_edge_bar_dropped", "chunk_edge_bar_fetched_twice", "duplicate_within_chunk_not_refused")
sets <- list(
  fixture = list(captures = "prep_fixture", chunks = c("8", "12"), mutations = list(prep_fixture = edge),
                 recorded = "prep_check_fixture.csv"),
  portable = list(captures = paste0("prep_500x", c(1260, 2520, 5040)), chunks = "run", mutations = list(),
                  recorded = "prep_check_portable.csv"),
  intraday = list(captures = paste0("prep_intraday_", c("1x100k", "5x100k", "20x50k")), chunks = "run",
                  mutations = list(prep_intraday_1x100k = c("axis_last_session_dropped", "duplicate_within_chunk_not_refused"),
                                   prep_intraday_5x100k = c("axis_last_session_dropped", "duplicate_within_chunk_not_refused"),
                                   prep_intraday_20x50k = c("axis_last_session_dropped", edge)),
                  recorded = paste0("prep_check_intraday_", c("1x100k", "5x100k", "20x50k"), ".csv")))
sets <- sets[pc$sets]
captures <- unlist(lapply(sets, `[[`, "captures"), use.names = FALSE)
say <- function(...) { cat(format(Sys.time(), "%H:%M:%S"), sprintf(...), "\n"); flush.console() }
step <- function(log, args) {
  st <- suppressWarnings(system2(rscript, args, stdout = log, stderr = log))
  say("%s: status %s", basename(log), st)
  st
}
# 1. the pin's live parts and the candidate's snapshot rebuilds
live_dir <- file.path(pc$scratch, "pinlive"); snap_dir <- file.path(pc$scratch, "snapshots")
need_live <- captures[!file.exists(file.path(live_dir, paste0(captures, "_pinlive.rds")))]
if (length(need_live)) step(file.path(pc$scratch, "pinlive.log"), c(file.path(here, "i6_prep_pin.R"), paste0("--lib=", pc$pin),
  paste0("--captures=", paste(cap_path(need_live), collapse = ",")), paste0("--out=", live_dir)))
need_snap <- captures[!file.exists(file.path(snap_dir, paste0(captures, ".duckdb")))]
if (length(need_snap)) {
  st <- step(file.path(pc$scratch, paste0("snapshots_", paste(need_snap, collapse = "_"), ".log")), c(file.path(here, "i6_prep_snapshots.R"),
    paste0("--lib=", pc$lib), paste0("--captures=", paste(cap_path(need_snap), collapse = ",")), paste0("--out=", snap_dir)))
  if (!identical(as.integer(st), 0L)) stop("snapshot rebuild failed", call. = FALSE)
}
# 2. the parity jobs
jobs <- list()
for (s in sets) for (cap in s$captures) for (w in s$chunks) {
  for (d in c("0", "1")) jobs[[length(jobs) + 1L]] <- list(cap = cap, chunk = w, debug = d, mutation = "none")
  for (m in s$mutations[[cap]]) for (d in c("0", "1")) jobs[[length(jobs) + 1L]] <- list(cap = cap, chunk = w, debug = d, mutation = m)
}
csv <- function(j) file.path(pc$scratch, "runs", sprintf("%s_c%s_d%s_%s.csv", j$cap, j$chunk, j$debug, j$mutation))
dir.create(file.path(pc$scratch, "runs"), showWarnings = FALSE)
heavy <- function(j) j$cap %in% c("prep_500x5040", "prep_500x2520")
launch <- function(j) {
  f <- csv(j)
  for (x in paste0(f, c(".exit", ".log"))) if (file.exists(x)) file.remove(x)
  args <- c(file.path(here, "i6_prep_parity.R"), paste0("--lib=", pc$lib), paste0("--capture=", cap_path(j$cap)),
            paste0("--pinlive=", file.path(live_dir, paste0(j$cap, "_pinlive.rds"))), paste0("--snapshots=", snap_dir),
            paste0("--source=", pc$source), paste0("--chunk=", j$chunk), paste0("--mutation=", j$mutation), paste0("--out=", f))
  cmd <- sprintf("\"%s\" %s > \"%s.log\" 2>&1 && echo 0 > \"%s.exit\" || echo 1 > \"%s.exit\"", normalizePath(rscript, winslash = "\\"),
                 paste(sprintf("\"%s\"", args), collapse = " "), f, f, f)
  Sys.setenv(LEDGR_INTERNAL_DEBUG = j$debug)   # inherited by the child at launch
  system2("cmd", c("/s", "/c", paste0("\"", cmd, "\"")), wait = FALSE)
  say("launched %s", basename(f))
}
done <- function(j) file.exists(paste0(csv(j), ".exit"))
pending <- jobs; running <- list(); t0 <- proc.time()[["elapsed"]]
while (length(pending) || length(running)) {
  running <- Filter(Negate(done), running)
  while (length(pending) && length(running) < pc$jobs) {
    k <- 1L
    if (any(vapply(running, heavy, logical(1L)))) {
      light <- which(!vapply(pending, heavy, logical(1L)))
      if (!length(light)) break
      k <- light[[1L]]
    }
    launch(pending[[k]]); running[[length(running) + 1L]] <- pending[[k]]; pending <- pending[-k]
  }
  Sys.sleep(2)
}
# 3. results, against the recorded outcomes
retired <- c("packet", "reader_packets")
recorded <- do.call(rbind, lapply(unlist(lapply(sets, `[[`, "recorded")), function(f) utils::read.csv(file.path(ev, f),
  stringsAsFactors = FALSE, colClasses = c(chunk = "character", debug = "character", failing_checks = "character"))))
recorded$capture <- sub("[.]rds$", "", recorded$capture)
rows <- lapply(jobs, function(j) {
  status <- suppressWarnings(as.integer(trimws(readLines(paste0(csv(j), ".exit"), warn = FALSE)[[1L]])))
  res <- if (file.exists(csv(j))) utils::read.csv(csv(j), stringsAsFactors = FALSE, colClasses = c(first_difference = "character")) else NULL
  checked <- if (is.null(res)) logical() else res$status == "checked"
  failed <- if (is.null(res)) NA_character_ else paste(res$check[checked][res$pass[checked] < res$n[checked]], collapse = ";")
  observed_debug <- if (is.null(res)) NA_integer_ else res$debug[[1L]]
  verdict <- if (j$mutation == "none") {
    if (identical(status, 0L) && !is.null(res) && !nzchar(failed)) "pass" else "FAIL"
  } else if (!is.null(res) && nzchar(failed)) "caught" else if (is.null(res)) "caught (error)" else "MISSED"
  r <- recorded[recorded$capture == j$cap & recorded$chunk == j$chunk & recorded$mutation == j$mutation, , drop = FALSE]
  r_same_mode <- r[r$debug == j$debug, , drop = FALSE]
  if (nrow(r_same_mode)) r <- r_same_mode
  expect_failed <- if (nrow(r)) paste(setdiff(strsplit(r$failing_checks[[1L]], ";")[[1L]], retired), collapse = ";") else NA_character_
  same <- nrow(r) == 1L && !is.null(res) && identical(as.integer(nrow(res)), as.integer(r$checks)) &&
    identical(as.integer(sum(res$n)), as.integer(r$calls)) && identical(failed, expect_failed) && identical(verdict, r$verdict)
  data.frame(capture = j$cap, chunk = j$chunk, debug = j$debug, observed_debug = observed_debug, mutation = j$mutation,
             exit = status, checks = if (is.null(res)) NA_integer_ else nrow(res), calls = if (is.null(res)) NA_integer_ else sum(res$n),
             retired_checks = if (is.null(res)) "" else paste(res$check[!checked], collapse = ";"),
             failing_checks = failed, verdict = verdict,
             recorded = if (nrow(r)) sprintf("%s d%s: %d checks, %d calls, [%s], %s", basename(r$capture[[1L]]), r$debug[[1L]], r$checks[[1L]],
                                             r$calls[[1L]], r$failing_checks[[1L]], r$verdict[[1L]]) else "",
             matches_record = same, stringsAsFactors = FALSE)
})
out <- do.call(rbind, rows)
out$ok <- out$matches_record & as.character(out$observed_debug) == out$debug & out$verdict %in% c("pass", "caught")
print(out[, c("capture", "chunk", "debug", "observed_debug", "mutation", "checks", "calls", "failing_checks", "verdict", "matches_record", "ok")],
      right = FALSE, row.names = FALSE)
utils::write.csv(out, pc$out, row.names = FALSE)
say("%d runs in %.0f s; %d ok", nrow(out), proc.time()[["elapsed"]] - t0, sum(out$ok))
if (!all(out$ok)) quit(save = "no", status = 1L)
cat("PREP CHECK PASS\n")
