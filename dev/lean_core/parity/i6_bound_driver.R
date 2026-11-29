# LDG-3292 item 6 driver: the batch-one/normal-bound proofs, the planner
# witnesses, the growth witness and the dispatch witness on the installed
# switched package, debug off and on, each step a fresh Rscript (the mode
# set in the child's LEDGR_INTERNAL_DEBUG and observed in its namespace),
# from a directory outside any ledgr source package.
#
#   Rscript i6_bound_driver.R --lib=<candidate> --pin-extra=<dir> --scratch=<dir> --evidence=<dir>
#     [--modes=0,1] [--steps=...]
#
# Per mode d:
#   batch1      i6_bound.R --bound=1 on the 68 batch-one workloads (LDG-3283's
#               list: loop_freeze.csv mode batch1 plus its adds)
#   normal      i6_bound.R, the normal bound observed, on the 37 workloads of
#               the retired inert mode (loop_freeze.csv mode inert plus adds)
#   bound8      i6_bound.R --bound=8 on the terminal-fault workloads
#   plan        i6_bound.R --plan-count=1 on plan_parity.R's recorded workloads
#   extra       i6_bound.R --plan-count=1 --growth=1 on plan_parity.R's portable
#               shapes and the rejection-heavy witness (no gate record: the
#               pin's outcome is i6_pin_extra.R's)
#   check_*     i6_check_subset.R: each arm's tables against the pin's records
#               under the frozen O1 acceptances (evidence/ldg3292/o1/accepted.csv);
#               extra against the fresh pin records under acceptances built
#               once from the debug-0 extra run (oracle_accept_build.R's fixed
#               catalog) and frozen before any control
#   growth      i6_growth_check.R on extra's rejection record, and its control
#   controls    i6_bound_controls.R
#   dispatch    i6_dispatch.R
local({
  argv <- commandArgs(TRUE)
  a <- function(n, d = NULL) { v <- grep(paste0("^--", n, "="), argv, value = TRUE); if (length(v)) sub(paste0("^--", n, "="), "", v[[1L]]) else d }
  assign("dr", list(lib = a("lib"), pin_extra = a("pin-extra"), scratch = a("scratch"), evidence = a("evidence"),
                    modes = strsplit(a("modes", "0,1"), ",")[[1L]],
                    steps = strsplit(a("steps", "batch1,normal,bound8,plan,extra,check,growth,controls,dispatch"), ",")[[1L]]), globalenv())
})
here <- dirname(normalizePath(sub("^--file=", "", grep("^--file=", commandArgs(FALSE), value = TRUE)[[1L]]), winslash = "/"))
rscript <- file.path(R.home("bin"), "Rscript.exe")
ev <- dr$evidence; sc <- dr$scratch
for (x in c(ev, sc)) dir.create(x, recursive = TRUE, showWarnings = FALSE)
tools <- file.path(sc, "tools")   # oracle_check.R, oracle_accept_build.R, oracle_manifest.R as copied (sha256 in tools.csv)
status_file <- file.path(ev, "bound_driver_status.txt")
say <- function(...) { line <- sprintf(...); cat(format(Sys.time(), "%H:%M:%S"), line, "\n"); cat(line, "\n", file = status_file, append = TRUE); flush.console() }
step <- function(name, script, args, debug = NULL) {
  t0 <- proc.time()[["elapsed"]]
  if (!is.null(debug)) Sys.setenv(LEDGR_INTERNAL_DEBUG = debug) else Sys.unsetenv("LEDGR_INTERNAL_DEBUG")
  log <- file.path(ev, paste0(name, ".log"))
  st <- suppressWarnings(system2(rscript, c(script, args), stdout = log, stderr = log))
  say("%s: status %s, %.0f s; %s", name, st, proc.time()[["elapsed"]] - t0, paste(utils::tail(readLines(log, warn = FALSE), 1L), collapse = ""))
  st
}
wd <- tempfile("i6_driver_wd_"); dir.create(wd); setwd(wd)
rd <- function(f) utils::read.csv(f, stringsAsFactors = FALSE, na.strings = character())
fz <- rd(file.path(here, "loop_freeze.csv")); ch <- rd(file.path(here, "loop_freeze_changes.csv"))
listed <- function(mode) unique(c(fz$workload[fz$mode == mode], ch$workload[ch$mode == mode & ch$action == "add"]))
lists <- list(
  batch1 = listed("batch1"), normal = listed("inert"),
  bound8 = c("crossover_3x40", "reconciliation_stop", "tight_cash"),
  plan = c("dense_cost", "dense_risk_features", "dense_dividend_state", "avail_terminal_resume", "avail_acquisition",
           "avail_incomplete", "walk_forward", "failures", "momentum_40x504", "fill_heavy_500x1260", "prep_fixture",
           "crossover_10x7200", "crossover_500x1260"),
  extra = c("portable_500x1260", "portable_500x2520", "portable_500x5040", "i6_reject_heavy"))
say("lists: batch1 %d, normal %d, bound8 %d, plan %d, extra %d", length(lists$batch1), length(lists$normal), length(lists$bound8),
    length(lists$plan), length(lists$extra))
utils::write.csv(data.frame(arm = rep(names(lists), lengths(lists)), workload = unlist(lists, use.names = FALSE)), file.path(ev, "workload_lists.csv"), row.names = FALSE)
bound_args <- list(batch1 = "--bound=1", normal = character(), bound8 = "--bound=8", plan = "--plan-count=1",
                   extra = c("--plan-count=1", "--growth=1"))
records <- "C:/Users/maxth/ledgr-wt/pin-outcomes-7f65733f"
manifest <- file.path(here, "evidence", "ldg3282")
o1_accepted <- file.path(here, "evidence", "ldg3292", "o1", "accepted.csv")
extra_records <- file.path(dr$pin_extra, "records")
extra_manifest <- file.path(ev, "extra_manifest")
extra_accepted <- file.path(ev, "extra_accepted.csv")
for (d in dr$modes) {
  for (arm in intersect(names(lists), dr$steps)) {
    out <- file.path(sc, sprintf("%s_d%s", arm, d))
    step(sprintf("%s_d%s", arm, d), file.path(here, "i6_bound.R"), c(paste0("--lib=", dr$lib), paste0("--out=", out),
      paste0("--workloads=", paste(lists[[arm]], collapse = ",")), paste0("--tag=", arm), bound_args[[arm]]), debug = d)
    f <- file.path(out, sprintf("points_%s_debug%s.csv", arm, d))
    if (file.exists(f)) file.copy(f, file.path(ev, basename(f)), overwrite = TRUE)
  }
  if ("check" %in% dr$steps) {
    for (arm in c("batch1", "normal", "bound8", "plan")) {
      out <- file.path(sc, sprintf("%s_d%s", arm, d))
      if (!dir.exists(file.path(out, "gate"))) next
      step(sprintf("check_%s_d%s", arm, d), file.path(here, "i6_check_subset.R"), c(paste0("--checker=", file.path(tools, "oracle_check.R")),
        paste0("--records=", records), paste0("--manifest=", manifest), paste0("--accepted=", o1_accepted), paste0("--candidate=", out),
        paste0("--scratch=", file.path(sc, sprintf("check_%s_d%s", arm, d))), paste0("--out=", file.path(ev, sprintf("check_%s_d%s.csv", arm, d)))))
    }
    out <- file.path(sc, sprintf("extra_d%s", d))
    if (dir.exists(file.path(out, "gate"))) {
      if (!file.exists(file.path(extra_manifest, "oracle_records.csv"))) {
        step("extra_manifest", file.path(tools, "oracle_manifest.R"), c(paste0("--records=", extra_records), paste0("--out=", extra_manifest)))
      }
      if (!file.exists(extra_accepted)) {
        if (!identical(d, "0")) stop("the extra acceptances are built from the debug-0 run only", call. = FALSE)
        step("extra_accept_build", file.path(tools, "oracle_accept_build.R"), c(paste0("--records=", extra_records),
          paste0("--candidate=", out), paste0("--out=", extra_accepted)))
      }
      step(sprintf("check_extra_d%s", d), file.path(tools, "oracle_check.R"), c(paste0("--records=", extra_records),
        paste0("--manifest=", extra_manifest), paste0("--candidate=", out), paste0("--accepted=", extra_accepted),
        paste0("--out=", file.path(ev, sprintf("check_extra_d%s.csv", d)))))
    }
  }
  if ("growth" %in% dr$steps) {
    step(sprintf("growth_d%s", d), file.path(here, "i6_growth_check.R"), c(
      paste0("--growth=", file.path(sc, sprintf("extra_d%s", d), sprintf("growth_i6_reject_heavy_debug%s.rds", d))),
      paste0("--pin=", file.path(extra_records, "gate", "i6_reject_heavy.rds")), paste0("--out=", file.path(ev, sprintf("growth_d%s.csv", d)))))
    ctl <- file.path(sc, sprintf("growth_control_d%s", d))
    step(sprintf("growth_control_run_d%s", d), file.path(here, "i6_bound.R"), c(paste0("--lib=", dr$lib), paste0("--out=", ctl),
      "--workloads=i6_reject_heavy", "--growth=1", "--mutate=rejection_order_swapped_at_growth", "--tag=growth_control"), debug = d)
    f <- file.path(ctl, sprintf("points_growth_control_debug%s.csv", d))
    if (file.exists(f)) file.copy(f, file.path(ev, basename(f)), overwrite = TRUE)
    step(sprintf("growth_control_d%s", d), file.path(here, "i6_growth_check.R"), c(
      paste0("--growth=", file.path(ctl, sprintf("growth_i6_reject_heavy_debug%s.rds", d))),
      paste0("--pin=", file.path(extra_records, "gate", "i6_reject_heavy.rds")), paste0("--out=", file.path(ev, sprintf("growth_control_d%s.csv", d))),
      "--expect-fail=1"))
    # the control's tables must also fail the oracle comparison (same frozen acceptances)
    step(sprintf("growth_control_oracle_d%s", d), file.path(here, "i6_check_subset.R"), c(paste0("--checker=", file.path(tools, "oracle_check.R")),
      paste0("--records=", extra_records), paste0("--manifest=", extra_manifest), paste0("--accepted=", extra_accepted), paste0("--candidate=", ctl),
      paste0("--scratch=", file.path(sc, sprintf("growth_control_check_d%s", d))), paste0("--out=", file.path(ev, sprintf("growth_control_oracle_d%s.csv", d)))))
  }
  if ("controls" %in% dr$steps) {
    step(sprintf("controls_d%s", d), file.path(here, "i6_bound_controls.R"), c(paste0("--lib=", dr$lib), paste0("--positive=", sc),
      paste0("--scratch=", file.path(sc, sprintf("controls_d%s", d))), paste0("--out=", file.path(ev, sprintf("controls_d%s.csv", d)))), debug = d)
  }
  if ("dispatch" %in% dr$steps) {
    step(sprintf("dispatch_d%s", d), file.path(here, "i6_dispatch.R"), c(paste0("--lib=", dr$lib),
      paste0("--pin=", file.path(dr$pin_extra, "dispatch_pin.rds")), paste0("--out=", file.path(ev, sprintf("dispatch_d%s.csv", d)))), debug = d)
  }
}
say("BOUND DRIVER DONE")
