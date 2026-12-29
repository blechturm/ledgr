# Cut 67 · WS129 · LDG-3454 · Type 1 close review

Reviewed `71da5312` against its base `65ac3a8d`. Authority: `43d4463b:dev/audit/ws11b/cuts/cut67.md`, coverage review findings 3 and 5 with their dispositions, maintainer acceptance §1 P1 and `contract-promotion-commit`.

## Verdict

**PASS_AFTER_PATCHES.** The production change is correct and complete, and every new witness can fail. One test patch is required (finding 1). Findings 2 and 3 are optional. Nothing needs Type 2.

## Coverage

| Cut bullet | Where | Status |
| --- | --- | --- |
| Resolve in the experiment snapshot with the existing row lookup, archived runs included, before the audit read | `R/promotion-context.R:431-438` | Done. It uses `ledgr_run_store_fetch(con, include_archived = TRUE, run_id, snapshot_id)` and the same `nrow != 1` refusal as `ledgr_run_info()` (`R/run-store.R:993-1002`). |
| Refuse unknown, foreign-snapshot and orphaned IDs with `ledgr_run_not_found` | same | Done. |
| Keep the selective read, with no full run verification | same | Done. The lookup is the discovery projection. It reads no configuration, parameters or metrics. Then the existing `ledgr_fetch_promotion_context()` runs. |
| Keep valid-owner malformed and incompatible refusals | unchanged parse path | Done. The witness is green on both base and candidate. |
| Keep committed runs after a failed audit write, with no backfill or marker. Keep compact encoding, retry equality and identity | no writer change | Done. The retry evidence was reproduced (see below). |
| `NULL` help on all three readers | `R/promotion-context.R:270,408-417`, `R/run-store.R:958-961`, three `man/` pages | Done. Wording is paraphrased (finding 2). |
| Contract sentence | `inst/design/contracts.md:1185-1188` | Done. There is one sentence under the shipped promotion-commit rules. |
| NEWS line | `NEWS.md:44` | Done. |
| Identity, store format and snapshot | none touched | Done. |
| Witnesses, planted fault, selectivity, replay, retry | `tests/testthat/test-promotion-commit-and-audit.R:81-185`, `dev/audit/ws129/evidence/` | Done. See Witnesses. |
| Package build and check evidence (finding 5) | `implementation.md`, Verification scope | Partly done. `R CMD build` is recorded. Check, the full debug suite and the debug comparison are deferred to the final round, as the cut allows. They remain open obligations, together with the revalidation after Cuts 63-65. |

Nothing outside scope changed. The `R/run-store.R` hunk is roxygen only. The `tickets.yml` change moves WS129 and LDG-3454 to `in_progress`.

The regenerated Rd matches roxygen2 8.1.1 output from the installed candidate, apart from the trailing blank line the implementer removed.

## Witnesses (re-run by this review)

The candidate topic file was run against each installed library, with debug on.

| Library | Result |
| --- | --- |
| base `65ac3a8d` | FAIL 3 / PASS 196. The failures are lines 108 (unknown) and 109 (foreign), plus an error at 110: the orphan gives `ledgr_parameter_evidence_invalid`. |
| candidate `71da5312` | FAIL 0 / PASS 199. |
| fault A: lookup and refusal deleted | FAIL 3 at 108, 109 and 110. This matches the implementer's planted fault. |
| fault B: reader delegates to `ledgr_run_info(exp$snapshot, run_id)$promotion_context` | FAIL 1. It is the selectivity witness at 182 (`ledgr_invalid_run`). All refusal witnesses stay green, so only this block detects full verification. |
| fault C: `snapshot_id` filter dropped | FAIL 1 at 109 (foreign). |
| fault D: `include_archived = FALSE` | FAIL 1 at 103 (archived owner). |

Each predicate of the lookup is witnessed independently. The orphan assertion requires the exact class, so it is red on the base, where a generic error assertion would pass (coverage review finding 3).

**Selectivity.** In the witness, damaging only `runs.feature_set_hash` leaves the intact audit identical through the scoped reader, while `ledgr_run_info()` refuses `ledgr_invalid_run`.

**Retry equality.** `dev/audit/ws129/evidence/retry136.R` was re-run in two steps: `create` on the base library, then `retry` on the candidate library. The output reproduces the implementer's `retry136.txt`:
- Both runs are schema 136.
- Both promotions show one fold execution on create and zero on retry.
- The three readers are identical.
- On retry, the `identical(result, before)` check covers the full decoded audits. It therefore covers the first `promoted_at_utc`, the reproduction key, and the native tables: runs, ledger events, audit, members with their bindings, and parameter owners and nodes.
- The changed note refuses `ledgr_selection_conflict` on both promotion types, and late evidence refuses `ledgr_invalid_sweep_candidate_input`. Neither refusal changes native rows or the execution count.
- The bindings are `fe66030c…` (seeded) and `1a40db1b…` (unseeded), identical to the committed evidence.

**Scope probe replay.** `43d4463b:dev/audit/ws11b/promotion_context/probe.R` was replayed:
- On the base, the output equals the original `probe.csv`, apart from line endings.
- On the candidate, the output equals `evidence/scope-candidate.csv`.
- Base and candidate differ only in the three new `ledgr_run_not_found` rows: case 4, case 5a and the 5c by-ID reader.

## Findings

### 1. The new `NULL` block duplicates two existing cases (required)

`tests/testthat/test-promotion-commit-and-audit.R:113-140` builds a new store, a direct run and a mocked audit-insert failure. Existing cases already have both fixtures:
- the direct run at lines 41-44, which already asserts `NULL` through two readers;
- "a promotion-context database failure warns and leaves the committed run DONE" at lines 275-311, which already asserts the warning class, DONE, equity 1002 and `ledgr_promotion_context(run)` `NULL`.

The block adds only three assertions. AGENTS.md (Ticket Workflow step 2) and `tests/README.md` say to extend a suitable topic case rather than add per-ticket fixtures. The block also passes on the base, so it is a preservation witness, but its defect line describes the refusal defect.

Patch:
- Delete lines 113-141, from the comment `# LDG-3454: An unresolved ID was indistinguishable…` through the closing `})`.
- After line 44 (`expect_null(ledgr::ledgr_run_promotion_context(exp, "direct"))`) insert:

  ```r
    # LDG-3454: NULL means no stored audit; it is also what a failed audit write leaves.
    expect_null(ledgr::ledgr_run_info(snapshot, "direct")$promotion_context)
  ```

- In "a promotion-context database failure warns…", after the first `expect_null(ledgr::ledgr_promotion_context(run))`, insert:

  ```r
    # LDG-3454: the by-ID readers report the same absent audit as for a direct run.
    expect_null(ledgr::ledgr_run_promotion_context(exp, "audit-failure"))
    expect_null(ledgr::ledgr_run_info(snapshot, "audit-failure")$promotion_context)
  ```

This review applied the patch to a scratch copy and ran it on the installed candidate: FAIL 0 / PASS 191, which is 199 - 11 + 3. Line references in `implementation.md` shift by about 29 lines after the patch. Update them in the same change.

### 2. The help paraphrases the cut's prescribed sentence (optional)

`cut67.md` gives this text: "`NULL` means no promotion audit is stored. It cannot establish a direct run, because a failed audit write also leaves `NULL`." The three entries say `NULL` "when no promotion audit is stored", and say it includes direct runs and promotions where `ledgr_promote()` warned with `ledgr_promotion_context_write_failed`. The meaning is carried, but the consequence is left implicit.

Optional patch: append the following to each of the three entries (`R/promotion-context.R:272`, `R/promotion-context.R:411`, `R/run-store.R:961`), then regenerate the Rd:

> `NULL` alone does not establish a direct run.

### 3. `evidence/topics.txt` is a condensed summary, not runner output (optional)

`evidence/topic.R` prints a per-block data frame. `topics.txt` instead holds hand-condensed counts and failure lines. The counts agree with this review's independent re-run. For future cuts, keep the raw runner output beside any summary.

## What this review ran

- Installed `65ac3a8d` (worktree `E:/ledgr-tmp/ws129-review/base`), `71da5312` and four planted-fault copies of `71da5312`. Each went into a separate library under `E:/ledgr-tmp/ws129-review/` via `R CMD INSTALL --preclean --library=<lib>`, with `TMPDIR`, `TEMP` and `TMP` under `E:/ledgr-tmp/ws129-review/tmp`. load_all was not used.
- Ran the candidate `test-promotion-commit-and-audit.R` against each library with `LEDGR_INTERNAL_DEBUG=1`, plus the patched file from finding 1 against the candidate.
- Ran `dev/audit/ws129/evidence/retry136.R` (base `create`, candidate `retry`) and the original `probe.R` on base and candidate.
- Ran roxygen2 8.1.1 with `load_installed` in a scratch copy, compared the three Rd pages and then discarded the copy.
- Ran one R process at a time.
- Not run, per the brief: the whole suite, the debug comparison and `R CMD check`.
- Scratch worktrees for the candidate and the faults were removed. The base worktree and all libraries remain under `E:/ledgr-tmp/ws129-review/`.

## Focused re-check

Reviewed `5fa18c13`, the patch commit on top of `46cb64d9`, which records this review. The diff covers `71da5312..5fa18c13`.

**Verdict: PASS.**

- **Finding 1 is resolved exactly as proposed.** The test file at `5fa18c13` is blob `6ac0a50a`. That is the same blob as this review's verified scratch patch:
  - the duplicate `NULL` block is deleted;
  - lines 45-46 add the direct-run `ledgr_run_info()` check;
  - lines 282-284 add the two by-ID checks to the audit-write-failure case.
- **Finding 2 is resolved as proposed.** "`NULL` alone does not establish a direct run." appears in all three readers: `R/promotion-context.R:273`, `R/promotion-context.R:413` and `R/run-store.R:962`. The `ledgr_run_info` paragraph was reflowed and its wording is otherwise unchanged.
- **The R changes are roxygen-only.** The three hunks touch `#'` lines only. The three `man/` pages match roxygen2 8.1.1 output from the installed candidate (`load_installed`). As before, the only difference is the trailing blank line on the two promotion-context pages, which the implementer trims.
- **Nothing else changed.** The rest of the diff is `dev/audit/ws129/close_review.md` (this file, committed unchanged) and `dev/audit/ws129/implementation.md`. Its updated line references match the patched test file. There are no changes to NEWS, contracts, tickets or production code.

Re-run: `5fa18c13` and two planted-fault copies were installed fresh into separate libraries under `E:/ledgr-tmp/ws129-review/`. Each used `R CMD INSTALL --preclean`, with temporary files under `E:/ledgr-tmp/ws129-review/tmp`. load_all was not used. The topic file ran with `LEDGR_INTERNAL_DEBUG=1`.

| Library | Result |
| --- | --- |
| candidate `5fa18c13` | FAIL 0 / WARN 0 / SKIP 0 / PASS 191 |
| fault A: scoped lookup and refusal deleted | FAIL 3. Failures at 110 (unknown) and 111 (foreign), and an error at 112 (orphan, `ledgr_parameter_evidence_invalid`). PASS 188. |
| fault B: reader delegates to `ledgr_run_info()` | FAIL 1. Error at 155, the selectivity witness (`ledgr_invalid_run`). PASS 189. |

The scratch worktrees were removed after the run. The whole suite and `R CMD check` were not run, per the brief.
