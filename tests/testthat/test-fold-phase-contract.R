# ledgr-test-file-profile: review

# LDG-3291 row R043 (amendment_ws48 (3), LR-17, LR-30): the block
# "[LTB-0278] fold state and stop results have one closed typed shape"
# retired whole. Its subjects were the old fold's locked state environment,
# its equity accumulator and ledgr_fold_stop_result(), deleted with the old
# fold; the state and equity refusals retire under LR-17 and LR-30. Each
# stop applying once is witnessed by R172, and the stages' state by the
# rebuilt LTB-0279 below. Claims-registry entry LCL-0276 retires with it.

testthat::test_that("[LTB-0279] fold phase ownership rejects structural boundary drift", {
  # LDG-3291 rows R044 and R196 (amendment_test_inventory (5)): the checker
  # is rebuilt on the lean stages' read and write sets, including writes made
  # through the envelope's helper closures (holistic B H12), with an
  # allowed-writes table per stage and the service-owner rules mapped to the
  # lean call sites. The 13 mutation kinds are lean fixtures: each is the
  # switched envelope (R/fold-loop.R) with one defect, and each is caught.
  repository <- ledgr_test_source_root()
  checker_path <- file.path(repository, "tools", "check-fold-phase-contract.R")
  testthat::expect_true(file.exists(checker_path))
  checker_env <- new.env(parent = baseenv())
  sys.source(checker_path, envir = checker_env)
  testthat::expect_silent(checker_env$ledgr_fold_phase_check(repository))

  paths <- list.files(file.path(repository, "R"), pattern = "\\.R$", full.names = TRUE)
  envelope <- checker_env$ledgr_fold_phase_function_sources(paths)$ledgr_fold_envelope_plain
  testthat::expect_false(is.null(envelope))
  # The check is not vacuous: every stage is present with its read and
  # write sets, and the writes made through helpers are attributed.
  sets <- checker_env$ledgr_fold_phase_stage_sets(paths)
  testthat::expect_identical(sets$stage, checker_env$ledgr_fold_phase_stages)
  writes <- stats::setNames(strsplit(sets$writes, " ", fixed = TRUE), sets$stage)
  testthat::expect_true(all(c("cash", "pos", "book", "position_facts") %in% writes$p1_value))
  testthat::expect_true(all(c("dr", "nd", "szr", "nsz") %in% writes$p2_decide))
  testthat::expect_true(all(c("dr", "nd") %in% writes$p3_plan))
  testthat::expect_true(all(c("dr", "nd", "fl", "nf") %in% writes$p4_apply))
  testthat::expect_true(all(lengths(strsplit(sets$reads, " ", fixed = TRUE)) > 0L))

  check_fixture <- function(fn) {
    path <- tempfile(fileext = ".R")
    on.exit(unlink(path), add = TRUE)
    writeLines(c("ledgr_fold_envelope_plain <-", deparse(fn, width.cutoff = 500L)), path)
    checker_env$ledgr_fold_phase_source_findings(path)
  }
  # The closure `name` of the envelope, edited by f(closure).
  in_closure <- function(fn, name, f) {
    body <- fn[[3L]]
    hit <- 0L
    for (k in seq_along(body)[-1L]) {
      s <- body[[k]]
      if (is.call(s) && identical(s[[1L]], as.name("<-")) && identical(s[[2L]], as.name(name))) {
        body[[k]][[3L]] <- f(s[[3L]])
        hit <- hit + 1L
      }
    }
    stopifnot(hit == 1L)
    fn[[3L]] <- body
    fn
  }
  prepend <- function(fn, name, stmt) {
    in_closure(fn, name, function(cl) {
      cl[[3L]] <- as.call(c(list(as.name("{")), list(stmt), as.list(cl[[3L]])[-1L]))
      cl
    })
  }
  # Every subexpression identical to `old` (exactly one) replaced by `new`.
  replace_expr <- function(fn, old, new) {
    hits <- 0L
    walk <- function(x) {
      if (identical(x, old)) {
        hits <<- hits + 1L
        return(new)
      }
      if (is.call(x)) for (k in seq_along(x)) {
        v <- x[[k]]
        if (!missing(v) && !is.null(v)) x[[k]] <- walk(v)
      }
      x
    }
    out <- walk(fn)
    stopifnot(hits == 1L)
    out
  }
  testthat::expect_identical(check_fixture(envelope), character())
  p4p5 <- ledgr_test_probe_strip(quote({
    n_fill <- p4_apply(i, v1, v2, v3$batch)
    p5_commit(i, v1, v2, v3$batch, n_fill)
  }))
  loop_body <- ledgr_test_probe_strip(quote({
    v1 <- p1_value(i)
    if (v1$stop) break
    v2 <- p2_decide(i, v1)
    if (v2$stop) break
    v3 <- p3_plan(i, v1, v2)
    if (v3$stop) break
    n_fill <- p4_apply(i, v1, v2, v3$batch)
    p5_commit(i, v1, v2, v3$batch, n_fill)
    if (!e_advance()) break
  }))
  edit_loop <- function(stmts) replace_expr(envelope, loop_body, as.call(c(list(as.name("{")), stmts)))
  loop_stmts <- as.list(loop_body)[-1L]
  mutations <- list(
    data_frame_argument = in_closure(envelope, "p2_decide", function(cl) {
      cl[[2L]] <- as.pairlist(alist(i = , v1 = , bars = ))
      cl
    }),
    data_frame_slot = prepend(envelope, "p4_apply", quote(fl <<- data.frame(x = 1))),
    second_mutable_aggregate = prepend(envelope, "p2_decide", quote(state_copy <- new.env())),
    ctx_references_carrier = prepend(envelope, "p2_decide", quote(ctx$private <- live)),
    slot_owner = prepend(envelope, "p2_decide", quote(cash <<- 1)),
    service_owner = prepend(envelope, "p2_decide", quote(ledgr_marks_pulse(provider, marks_state$state, i, pulses_posix[[i]], pos, ids))),
    history_service_owner = prepend(envelope, "p3_plan", quote(history_reader$view(i))),
    substrate_reference = prepend(envelope, "p3_plan", quote(planes <- substrate$bars)),
    duplicated_inline_stage_body = edit_loop(c(loop_stmts[1:3],
      list(quote(ledgr_call_strategy_fn(strategy_fn, NULL, strategy_params, strategy_signature))), loop_stmts[-(1:3)])),
    environment_vector_write = prepend(envelope, "p4_apply", quote(collapse::setv(pos, 1L, 1))),
    returned_data_frame = in_closure(envelope, "p3_plan", function(cl) {
      b <- as.list(cl[[3L]])
      b[[length(b)]] <- quote(list(batch = data.frame(x = 1), stop = FALSE))
      cl[[3L]] <- as.call(b)
      cl
    }),
    stage_call_count = edit_loop(loop_stmts[-8L]),
    stage_call_order = edit_loop(c(loop_stmts[1:6], loop_stmts[[8L]], loop_stmts[[7L]], loop_stmts[-(1:8)])),
    envelope_slot_owner = prepend(envelope, "run_loop", quote(cash <<- 1))
  )
  for (kind in names(mutations)) {
    findings <- check_fixture(mutations[[kind]])
    expected_kind <- if (identical(kind, "history_service_owner")) "service_owner" else kind
    testthat::expect_true(any(startsWith(findings, paste0(expected_kind, ":"))), info = kind)
  }
  # The P4/P5 swap above reaches only the order rule, not the count rule.
  swapped <- check_fixture(mutations$stage_call_order)
  testthat::expect_false(any(startsWith(swapped, "stage_call_count:")))
  testthat::expect_identical(loop_stmts[7:8], as.list(p4p5)[-1L])
  # A write moved into a helper closure stays visible (B H12): cash written
  # in loop_add_sizing is a P2 write outside its allowed writes.
  helper_write <- check_fixture(prepend(envelope, "loop_add_sizing", quote(cash <<- 1)))
  testthat::expect_true("slot_owner:ledgr_fold_envelope_plain/p2_decide:cash" %in% helper_write)
  # The alias form of a second mutable aggregate.
  alias <- check_fixture(prepend(envelope, "p2_decide", quote(state_copy <- live)))
  testthat::expect_true(any(startsWith(alias, "second_mutable_aggregate:")))
  # A stage called twice.
  duplicate_findings <- check_fixture(edit_loop(c(loop_stmts[1:3], loop_stmts[3L], loop_stmts[-(1:3)])))
  testthat::expect_true(any(startsWith(duplicate_findings, "stage_call_count:")))
  # No envelope is a finding, never a pass.
  empty <- tempfile(fileext = ".R")
  on.exit(unlink(empty), add = TRUE)
  writeLines("ledgr_other <- function() NULL", empty)
  testthat::expect_identical(checker_env$ledgr_fold_phase_source_findings(empty), "envelope_missing:ledgr_fold_envelope_plain")
})
