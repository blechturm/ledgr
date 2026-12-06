PASS_WITH_PATCHES

Type 1 close re-review 1 of WS55 at `b791813195fcdbf269027485bd4c96c8276df3fa`, against round 1 at `d3b431e4`. Apply P1 below. All other reviewed repairs and consolidation are accepted as-is; no further correction round is requested for them. The C-locale disposition was checked as stated and is not reopened.

Whole-suite runs used Windows R 4.6.1 and the frozen `C:/Users/maxth/ledgr-wt/cut30-shared/lib`, setting LC_CTYPE before sourcing the prescribed `run_tests.R`. No installation or `load_all()`.

| LC_CTYPE | Debug | Tests / result entries | Failed / errors / warnings | Skips | Elapsed |
| --- | ---: | ---: | ---: | ---: | ---: |
| English_United States.utf8 | 0 | 510 / 6646 | 0 / 0 / 0 | 2 | 585.4 s |
| English_United States.utf8 | 1 | 510 / 6646 | 0 / 0 / 0 | 2 | 581.9 s |
| C | 0 | 510 / 6643 | 0 / 0 / 0 | 3 | 571.3 s |

P1: `tests/testthat/test-result-reads-and-explanations.R:200`, remaining warmup-summary route from round-1 finding 4. The test checks the producer's required/available counts and the displayed feature/instrument, but permits incorrect displayed counts. A wrapper around `ledgr_print_warmup_diagnostics()` that changes only the displayed `available_bars` from 10 to 20 fires once and leaves the unchanged receiving test green (7 expectations, zero failures/errors). The archived warmup-summary case explicitly checked both displayed counts. Keep that consequential behavior, without pinning a full print transcript.

Replace lines 199-201 exactly with:

```r
  out <- capture.output(summary(bt))
  line <- grep("sma_20.*AAA", out, value = TRUE)
  expect_length(line, 1L)
  expect_identical(as.integer(sub(".*required bars[[:space:]]+([0-9]+).*", "\\1", line)), 20L)
  expect_identical(as.integer(sub(".*available bars[[:space:]]+([0-9]+).*", "\\1", line)), 10L)
  expect_length(grep("BBB|sma_5", out), 0L)
```

This exact replacement passes in scratch against the unchanged product (9 expectations), and the same print fault then fails the available-bars assertion: actual 20, expected 10, zero errors. No repository patch was applied in this read-only review. Authority: `contracts.md#contract-result-read-surfaces`, the received warmup-summary route, and `tests/README.md`'s consequential-value rule.

Checked:

- Round-1 findings 1-3: the isolated non-UTF-8 skip preserves the saved-row oracle; LTB-0215's in-place state replacement and its LDG-3306 receiver are restored; reversed real alias declarations now test alias/config identity. The original alias-order hash, extra `execution_mode` column and stored-built-in probes each fail an assertion. The empty rebuilt-definition probe also produces a subsequent subscript error after its failing length assertion.
- Finding 4: twenty separately applied faults detect the intended route tests, covering state replacement/refusals; alias/history/built-in identity; warmup producer counts; comparison columns; walk-forward seed markers; durable and walk-forward anchors; entitlement reconstruction/composition; non-fill growth/order/conservation/causality; producer-stage labels; terminal effects; split-store corruption; and INCOMPLETE marker refusal. LTB-0021's existing 65,792-fill receiver is recorded. P1 is the only remaining route correction.
- Consolidation: all eight terminal cases and unique semantic assertions survive. Settlement source/basis/status, policy economics/identity, missing-label/mark prefixes, freeze/resume/non-queueing and fallback precedence are retained; reservation moved intact to targets, mixed-status reads to diagnostic gates, and all 22 memory/reopen/restart assertions remain. Every pre-existing expectation call remains in the other 22 changed topic files. Builder probes give identical sealed roots and stored bars/sessions/instruments for print/result/persistence constructors, including a nondefault start; terminal fact objects are identical. Explicit venue, session instants and knowledge times are preserved.
- Finding 6: exact pin-fixture calls and arguments are covered, including entitlement windows/carried chains and the three sweep refusals. The comparator prints `DEBUG_COMPARISON_IDENTICAL: 11 workloads, 48 compared outputs, debug off and on`.
- Finding 5/output: activation acquires 11 connections and leaves zero valid; acquisition-failure controls also leave zero open. Plotting uses a temporary device; no `tests/testthat/Rplots.pdf` exists after verification. Completed suite logs contain no parser carets. Skips are exactly the named dispositions, with only the saved-row locale disposition added in C.
- Remaining diff and `tests/README.md`: no new execution workloads at file level, asserted-result mocks, incidental hash pins or unexplained tolerances/skips. Product files and fixture values are unchanged; the risk provenance path is corrected; unread fixtures confer no coverage and are described accordingly. Ticket YAML parses, the diff has no whitespace errors, and the checkout remains unchanged.

Scratch scripts, copies, fault results and complete logs: `%TEMP%/ws55-rr1-abcb38b6cc89473e9e26442199907e29`. Only this review report is written persistently.
