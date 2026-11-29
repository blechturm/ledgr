# LDG-3292 items 3 and 5 in one driver: the positive runner with fold entries,
# worker origins and the no-persistent-write detector (oracle_o1_driver.R,
# with the worker fault controls), then O7 on its outputs (o7_invariants.R in
# each mode and its three corruption controls) and the no-lookahead check
# (o7_lookahead.R in each mode).
#
#   Rscript oracle_block_driver.R --lib=<library> --records=<pin outcomes> --commit=<sha>
#     --work=<dir outside the repository> --evidence=<evidence/ldg3292> [--o7-only=1]
#
# --o7-only=1 reuses the positive runner's outputs under --work (O7 only).
local({
  argv <- commandArgs(TRUE)
  arg <- function(n, d = NULL) { v <- grep(paste0("^--", n, "="), argv, value = TRUE); if (length(v)) sub(paste0("^--", n, "="), "", v[[1L]]) else d }
  here <- dirname(normalizePath(sub("^--file=", "", grep("^--file=", commandArgs(FALSE), value = TRUE)[[1L]]), winslash = "/"))
  assign("bd", list(here = here, lib = arg("lib"), records = arg("records"), commit = arg("commit"), work = arg("work"),
                    evidence = arg("evidence"), o7_only = identical(arg("o7-only", "0"), "1")), globalenv())
})
rscript <- file.path(R.home("bin"), "Rscript.exe")
step <- function(name, args, log, debug = NULL) {
  if (!is.null(debug)) Sys.setenv(LEDGR_INTERNAL_DEBUG = debug)
  on.exit(Sys.unsetenv("LEDGR_INTERNAL_DEBUG"))
  t0 <- Sys.time()
  status <- suppressWarnings(system2(rscript, args, stdout = log, stderr = log))
  cat(sprintf("%s: exit %s, %.1f min\n", name, status, as.numeric(difftime(Sys.time(), t0, units = "mins"))))
  status
}
i5 <- file.path(bd$evidence, "i5"); o7 <- file.path(bd$evidence, "o7")
dir.create(i5, recursive = TRUE, showWarnings = FALSE); dir.create(o7, recursive = TRUE, showWarnings = FALSE)
file.copy(file.path(bd$evidence, "o1", "accepted.csv"), file.path(i5, "accepted.csv"), overwrite = TRUE)
s <- if (bd$o7_only) c(positive = 0L) else c(positive = step("positive runner (O1 driver)", c(file.path(bd$here, "oracle_o1_driver.R"), paste0("--lib=", bd$lib),
  paste0("--records=", bd$records), paste0("--work=", file.path(bd$work, "o1")), paste0("--evidence=", i5),
  paste0("--commit=", bd$commit)), file.path(i5, "o1_driver.log")))
for (d in 0:1) {
  cand <- file.path(bd$work, "o1", sprintf("final_d%d", d))
  s[[sprintf("invariants_d%d", d)]] <- step(sprintf("O7 invariants d%d", d), c(file.path(bd$here, "o7_invariants.R"),
    paste0("--candidate=", cand), paste0("--out=", file.path(o7, sprintf("invariants_d%d.csv", d)))), file.path(o7, sprintf("invariants_d%d.log", d)))
}
for (ctl in c("cash_delta", "fee", "lot_qty")) {
  st <- step(sprintf("O7 invariant control %s", ctl), c(file.path(bd$here, "o7_invariants.R"), paste0("--candidate=", file.path(bd$work, "o1", "final_d0")),
    paste0("--out=", file.path(o7, sprintf("invariants_control_%s.csv", ctl))), paste0("--control=", ctl), "--only=tight_cash,witness_sweep"),
    file.path(o7, sprintf("invariants_control_%s.log", ctl)))
  s[[paste0("control_", ctl)]] <- if (st == 1L) 0L else 1L   # a control must fail
}
for (d in 0:1) {
  s[[sprintf("lookahead_d%d", d)]] <- step(sprintf("O7 no-lookahead d%d", d), c(file.path(bd$here, "o7_lookahead.R"), paste0("--lib=", bd$lib),
    paste0("--out=", file.path(o7, sprintf("lookahead_d%d.csv", d)))), file.path(o7, sprintf("lookahead_d%d.log", d)), debug = as.character(d))
}
utils::write.csv(data.frame(step = names(s), exit = unname(s)), file.path(bd$evidence, "block_summary.csv"), row.names = FALSE)
print(s)
cat(if (all(s == 0)) "BLOCK DRIVER DONE: all steps passed\n" else "BLOCK DRIVER DONE WITH FAILURES\n")
