# Workstream 58 Type 1 close review

**Verdict: CHANGES_REQUIRED.** Independent clean-context Claude CLI, Type 1,
at `0c87e5e0` (base `d1ce7ce1`). This is the review record, not maintainer
acceptance. The reviewer read the implementation, tests, and existing scratch
records. The reviewer could not run R independently; the runtime probes cited
at this review point were run by the implementer.

## Findings

1. **Blocking, LDG-3317, `R/output-handler.R:99-106`.** The transaction
   handler could overwrite the constraint with a second error raised by the
   native append's own cleanup, while the initial witness only exercised
   DBI's outer rollback. Keep the first error and test a second native
   `ledger_events` append inside the same transaction, as well as an outer
   rollback failure. In both cases failure must leave no committed rows.
2. **Medium, LDG-3315, `R/parallel-workers.R:352`.** An unqualified
   `library(ledgr)` after verification can switch to an earlier library's
   different-version package. Attach from the qualified library and verify
   the namespace afterward. The initial alternate-checkout witness did
   not put a different installed version first in the library search path.
3. **Low, LDG-3315, `test-event-staging-and-parallel-sweeps.R`.** The
   installed-parent case must not silently test an unrelated installation
   when launched from `load_all()`. Separate the contexts explicitly.
4. **Low, LDG-3315, `R/parallel-workers.R:210`.** Collecting the return from
   `mirai::everywhere()` relies on its map result. Declare a version that
   supports that result and the already-used `.min` argument.
5. **Low, LDG-3321, `R/run-store.R` run-list print.** A subset with no flag
   column must not trigger tibble's unknown-column warning.
6. **Record, WS58.** Record the whole-suite and R CMD check outcomes when
   complete. The tickets were still planned at the review point. Completion
   and workstream acceptance remain subject to the maintainer's disposition.

## Clean on source and existing evidence

LDG-3316 uses a preparation bound independent of truncated observations;
declared-session and continuation handling match the prepared calendars.
LDG-3318 qualifies real marker storage and reads identity keys exactly.
LDG-3319 marks existing UTF-8 bytes and does not add a per-row writer.
LDG-3320 introduces exactly the two required timestamp fields and the two
version bindings; previous store and sweep formats refuse, and default
retention no longer loses the scoring range. The 12 catalogue additions and
unchanged non-column digests match the evidence. Feature-engine identity
changes independently via LDG-3316's preparation seam. LDG-3321 catches only
row-local schedule errors and preserves store refusal and field order.
LDG-3322's existing refusal matches the contract. The seven-shape walk
found no new growing fold/data loop; the history guard removes a calendar
rebuild, and listing reuses in-memory inventory columns. Worker error
collection and teardown are present before candidate dispatch.
