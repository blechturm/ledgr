# Cut 29 (WS50 close review round 1, findings 4 and 5): the tools refuse what they must, on small
# synthetic inputs, and accept a well-formed one. Each case runs the real script in a fresh
# Rscript process and checks its exit status and output.
#   Rscript negative_cases.R --work=<empty scratch dir>
argv <- commandArgs(TRUE)
work <- sub("^--work=", "", grep("^--work=", argv, value = TRUE)[[1L]]); dir.create(work, recursive = TRUE, showWarnings = FALSE)
here <- dirname(normalizePath(sub("^--file=", "", grep("^--file=", commandArgs(FALSE), value = TRUE)[[1L]]), winslash = "/"))
rs <- file.path(R.home("bin"), "Rscript.exe")
w <- function(x, f) { utils::write.csv(x, file.path(work, f), row.names = FALSE); file.path(work, f) }
run <- function(script, args) { st <- suppressWarnings(system2(rs, c(file.path(here, script), args), stdout = TRUE, stderr = TRUE)); list(status = attr(st, "status") %||% 0L, out = st) }
res <- list()
case <- function(name, ok_expected, r, extra = TRUE) {
  pass <- (r$status == 0L) == ok_expected && extra
  res[[length(res) + 1L]] <<- data.frame(case = name, expected = if (ok_expected) "accept" else "refuse", exit = r$status, pass = pass)
}

# dispose.R: two blocks; block A is the only detector of fault f; B merges into A.
inv <- data.frame(file = c("t.R", "t.R"), line = c(1L, 10L), title = c("A", "B"), block_id = c("X-1", "X-2"), class = "other",
                  lines = 5L, seconds = 0.1, profile = "fast", scope_fns_entered = 0L, envelope_calls = 0L, worker_starts = 0L)
rev_ <- function(dec, tgt) data.frame(file = inv$file, line = inv$line, decision = dec, target = tgt, reason = "r", protects = "p")
det <- data.frame(file = "t.R", title = "A", fault = "f", n_faults = 1L, error_sensitive = FALSE)
common <- c(paste0("--inventory=", w(inv, "inv.csv")), paste0("--detect=", w(det, "det.csv")))
d_ok <- c(common, paste0("--claude=", w(rev_(c("keep", "merge"), c("", "t.R:1")), "c_ok.csv")), paste0("--codex=", w(rev_(c("keep", "merge"), c("", "t.R:1")), "x_ok.csv")))
case("dispose: well-formed table", TRUE, run("dispose.R", c(d_ok, paste0("--out=", file.path(work, "d_ok")))))
ov <- data.frame(file = "t.R", line = 1L, decision = "delete", target = "", reason = "probe")
case("dispose: override deletes a fault's last detector", FALSE,
     run("dispose.R", c(d_ok, paste0("--overrides=", w(ov, "ov.csv")), paste0("--out=", file.path(work, "d_lost")))),
     !file.exists(file.path(work, "d_lost", "disposition.csv")))
case("dispose: merge into a missing block", FALSE,
     run("dispose.R", c(common, paste0("--claude=", w(rev_(c("keep", "merge"), c("", "missing.R:1")), "c_dang.csv")),
                        paste0("--codex=", w(rev_(c("keep", "merge"), c("", "missing.R:1")), "x_dang.csv")), paste0("--out=", file.path(work, "d_dang")))))
case("dispose: merge cycle A->B, B->A", FALSE,
     run("dispose.R", c(common, paste0("--claude=", w(rev_(c("merge", "merge"), c("t.R:10", "t.R:1")), "c_cyc.csv")),
                        paste0("--codex=", w(rev_(c("merge", "merge"), c("t.R:10", "t.R:1")), "x_cyc.csv")), paste0("--out=", file.path(work, "d_cyc")))))

# claims_disposition.R: a claim whose detector merges into a missing block.
dir.create(file.path(work, "cl"), showWarnings = FALSE)
yaml::write_yaml(list(claims = list(list(id = "LCL-9999", scope = "probe", detecting_blocks = list("X-2")))), file.path(work, "cl", "claims.yml"))
tab <- data.frame(file = inv$file, line = inv$line, title = inv$title, block_id = inv$block_id, proposed = c("keep", "merge"), target = c("", "missing.R:1"))
case("claims: merge into a missing block", FALSE, run("claims_disposition.R", c(paste0("--claims=", file.path(work, "cl", "claims.yml")),
     paste0("--table=", w(tab, "tab.csv")), paste0("--out=", file.path(work, "cl", "out.csv")))))

# summary.R and combine.R: one fault, one file, two blocks.
mk_runs <- function(dir, fault_status = "ok", fault_rows = 2L, clean_status = "ok") {
  dir.create(dir, recursive = TRUE, showWarnings = FALSE)
  utils::write.csv(data.frame(fault = "f", kind = "product", debug = 0L, bound = 65536L, host = "h", n_files = 1L, files = "test-t.R"), file.path(dir, "selection.csv"), row.names = FALSE)
  utils::write.csv(data.frame(fault = "clean", debug = "0", bound = 65536L, status = clean_status, note = "", installed = "", blocks = 2L), file.path(dir, "clean_d0_b65536_meta.csv"), row.names = FALSE)
  utils::write.csv(data.frame(fault = "clean", file = "test-t.R", title = c("A", "B"), status = "pass", reached = FALSE, setup_reached = FALSE, kinds = "", message = ""), file.path(dir, "clean_d0_b65536.csv"), row.names = FALSE)
  utils::write.csv(data.frame(fault = "f", debug = "0", bound = 65536L, status = fault_status, note = "", installed = "x", blocks = fault_rows), file.path(dir, "fault_f_d0_b65536_meta.csv"), row.names = FALSE)
  utils::write.csv(data.frame(fault = "f", file = "test-t.R", title = c("A", "B")[seq_len(fault_rows)], status = "fail", reached = TRUE, setup_reached = FALSE,
                              kinds = "assertion", message = "x")[seq_len(fault_rows), ], file.path(dir, "fault_f_d0_b65536.csv"), row.names = FALSE)
}
dir.create(file.path(work, "fl"), showWarnings = FALSE)
utils::write.csv(data.frame(fault = "f", registry = "r", kind = "product", signal = ""), file.path(work, "fl", "faults.csv"), row.names = FALSE)
sm <- function(dir) run("summary.R", c(paste0("--runs=", dir), paste0("--faults=", file.path(work, "fl")), paste0("--out=", file.path(dir, "out"))))
mk_runs(file.path(work, "s_ok")); r <- sm(file.path(work, "s_ok"))
case("summary: well-formed run credits its detectors", TRUE, r, file.exists(file.path(work, "s_ok", "out", "block_by_fault.csv")))
mk_runs(file.path(work, "s_abort"), fault_status = "run_aborted"); r <- sm(file.path(work, "s_abort"))
bf <- file.path(work, "s_abort", "out", "block_by_fault.csv")
case("summary: an aborted run credits no detector", TRUE, r, !file.exists(bf) || nrow(utils::read.csv(bf)) == 0L)
mk_runs(file.path(work, "s_miss"), fault_rows = 1L); r <- sm(file.path(work, "s_miss"))
fo <- utils::read.csv(file.path(work, "s_miss", "out", "fault_outcomes.csv"))
case("summary: a missing expected block is harness", TRUE, r, identical(fo$outcome, "harness"))
mk_runs(file.path(work, "s_clean"), clean_status = "run_aborted")
case("summary: a clean run that did not run ok refuses", FALSE, sm(file.path(work, "s_clean")))
mk_runs(file.path(work, "c_a")); dir.create(file.path(work, "c_b"), showWarnings = FALSE)
added <- w(data.frame(fault = "f", kind = "product", debug = 0L, bound = 65536L, host = "h", n_files = 1L, files = "test-u.R"), "added.csv")
case("combine: a missing supplemental record refuses", FALSE, run("combine.R", c(paste0("--a=", file.path(work, "c_a")), paste0("--b=", file.path(work, "c_b")),
     paste0("--selection=", file.path(work, "c_a", "selection.csv")), paste0("--added=", added), paste0("--out=", file.path(work, "c_out")))))

# Re-review 1 (R2, R3, R4).
mk_runs(file.path(work, "s_short"), fault_rows = 1L)
cl_short <- file.path(work, "s_short", "clean_d0_b65536.csv")
utils::write.csv(utils::read.csv(cl_short)[1L, ], cl_short, row.names = FALSE)   # block B gone from the clean record too
case("summary: a clean record shorter than its metadata refuses", FALSE, sm(file.path(work, "s_short")))
mk_runs(file.path(work, "c2_a")); dir.create(file.path(work, "c2_b"), showWarnings = FALSE)
utils::write.csv(data.frame(fault = "f", debug = "0", bound = 65536L, status = "ok", note = "", installed = "x", blocks = 1L), file.path(work, "c2_b", "fault_f_d0_b65536_meta.csv"), row.names = FALSE)
utils::write.csv(data.frame(fault = "clean", debug = "0", bound = 65536L, status = "ok", note = "", installed = "", blocks = 1L), file.path(work, "c2_b", "clean_d0_b65536_meta.csv"), row.names = FALSE)
case("combine: supplemental metadata without its raw records refuses", FALSE, run("combine.R", c(paste0("--a=", file.path(work, "c2_a")), paste0("--b=", file.path(work, "c2_b")),
     paste0("--selection=", file.path(work, "c2_a", "selection.csv")), paste0("--added=", added), paste0("--out=", file.path(work, "c2_out")))))
tab_c <- data.frame(file = inv$file, line = inv$line, title = inv$title, block_id = inv$block_id, proposed = c("keep", "conflict"), target = c("", ""))
case("claims: an undecided (conflict) row refuses", FALSE, run("claims_disposition.R", c(paste0("--claims=", file.path(work, "cl", "claims.yml")),
     paste0("--table=", w(tab_c, "tab_c.csv")), paste0("--out=", file.path(work, "cl", "out_c.csv")))))
gate <- function(dir, bound) {
  dir.create(dir, showWarnings = FALSE); o <- file.path(dir, sprintf("clean_d0_b%d.csv", bound))
  writeLines(paste0("x --out=", o, " y"), file.path(dir, "jobs_clean.txt"))
  utils::write.csv(data.frame(fault = "clean", debug = "0", bound = bound, status = "ok", note = "", installed = if (bound == 65536L) "" else "ledgr_fold_envelope_plain", blocks = 1L),
                   sub("[.]csv$", "_meta.csv", o), row.names = FALSE)
  utils::write.csv(data.frame(fault = "clean", file = "test-ws4a-carrier.R", title = "[WS4a D2] the pulse staging is typed, drained whole and never retained across pulses",
                              status = "fail", reached = FALSE, setup_reached = FALSE, kinds = "assertion", message = "x"), o, row.names = FALSE)
  run("check_clean.R", paste0("--runs=", dir))
}
case("check_clean: a listed bound-8 failure passes", TRUE, gate(file.path(work, "g8"), 8L))
case("check_clean: the same block failing at the default bound refuses", FALSE, gate(file.path(work, "g65536"), 65536L))

# fault_run.R: the file's own code reaches the fault before two blocks; both blocks record setup
# reach (needs --lib=<installed build> and --repo=<worktree>).
lib <- sub("^--lib=", "", grep("^--lib=", argv, value = TRUE)); repo <- sub("^--repo=", "", grep("^--repo=", argv, value = TRUE))
if (length(lib) && length(repo)) {
  td <- file.path(work, "tests_setup"); dir.create(td, showWarnings = FALSE)
  writeLines(c('base::assign(".o6_reached", TRUE, envir = .GlobalEnv)',
               'testthat::test_that("first", testthat::expect_true(TRUE))',
               'testthat::test_that("second", testthat::expect_true(TRUE))'), file.path(td, "test-setup-reach.R"))
  writeLines("test-setup-reach.R", file.path(work, "files_setup.txt"))
  out_csv <- file.path(work, "setup_reach.csv")
  r <- run("fault_run.R", c(paste0("--lib=", lib), paste0("--repo=", repo), "--commit=HEAD", paste0("--tests=", td),
           paste0("--files=", file.path(work, "files_setup.txt")), "--sites=none.csv", "--fault=clean", "--bound=65536", paste0("--out=", out_csv)))
  sr <- if (file.exists(out_csv)) utils::read.csv(out_csv)$setup_reached else NA
  case("fault_run: file setup reach is kept for every later block", TRUE, r, identical(as.logical(sr), c(TRUE, TRUE)))
}

res <- do.call(rbind, res); print(res, row.names = FALSE)
utils::write.csv(res, file.path(work, "negative_cases.csv"), row.names = FALSE)
if (!all(res$pass)) quit(status = 1L)
