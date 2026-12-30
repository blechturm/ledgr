# WS132 review round 1 execution record

**Result: unresolved witnesses (a) and (g).** No expectation was skipped or
weakened, and no product fix was made. Parts 2 and 3 ran. The final topic
matrix is recorded below. This is execution evidence for
[the task brief](codex_task_round1.md), not release qualification.

The checkout started at `29e8e7e24`. During execution an external commit,
`7350d76e7192e4e54b8f7d3f89d2992362c73f54`, incorporated the pre-existing
handoff and contract edits. It changes no runtime R or compiled code relative
to the starting commit. I made no commit and changed no git configuration file.
Authored changes are confined to the fold-evidence topic and this audit
folder. `removal_check.R` and `read_probe.R` are unchanged.

## 1. Suite witnesses and historical failures

The added cases are beside the existing digest case in
`tests/testthat/test-persistence-fold-evidence.R`. `witness_round1.R` loads
the selected commit's archived R files with `pkgload::load_all()` in a
fresh process and scratch directory. The unchanged native DLL is copied
only into that scratch package. Historical (g) uses the old
`ledgr_availability_require_axis` lookup boundary, which the fix replaced
with `ledgr_availability_headers`. Statement inspection for (e) remains in
the one-off runner and controls, outside the suite.

| Witness / topic line | Before: observed failing output | Current result |
| --- | --- | --- |
| a / 607 | `1c3181a4`: with `sha256` shadowed, `duckdb_error`: "More than one row returned by a subquery used as an expression". [Output](witness_round1_a_before.txt) | `sha256` alone passes validation and exact record equality. With both TEMP and persistent operator macros too, validation and decode refuse with `ledgr_diagnostic_corrupt`: "Diagnostic codec coverage is corrupt for run `member-record`." **Unresolved.** [Output](witness_round1_a_after.txt) |
| b / 624 | `1c3181a4`: under `noaccent`, "Diagnostic codec anchor evidence is corrupt". [Output](witness_round1_b_before.txt) | Pass: exact reference record; three U+0301 instrument decisions. [Output](witness_round1_b_after.txt) |
| c / 639 | `1c3181a4`: "Expected ... to throw a error with class <ledgr_diagnostic_corrupt>"; reversed dictionary ordinals were accepted. [Output](witness_round1_c_before.txt) | Pass: the same dictionary-only fault refuses with decision-axis evidence. [Output](witness_round1_c_after.txt) |
| d / 652 | `aed76acd`: the full public read did not throw after deletion of the held nonmember's close. A later explanation revalidation also produced a generic hold-evidence error instead of the read's decision-axis refusal. [Output](witness_round1_d_before.txt) | Pass: full diagnostics, history and point explanation refuse at the damaged pulse. The positive stored-decision decoder point still returns its reference rows without that bar. [Output](witness_round1_d_after.txt) |
| e / 696 | `aed76acd`: stored-row result assertions pass, but the statement witness fails: candidate `cells` is **1**, expected **0**; final `holds` is 0. [Output](witness_round1_e_before.txt) | Pass: stored target 2, pulse-start quantity 0, resulting position 2; statement candidate cells and holds are both 0. [Output](witness_round1_e_after.txt) |
| f / 715 | `9c7558b5`: six "Expected ... to throw" failures: availability and explanation each accepted axis reversal, cleared membership flag and dropped held suffix. [Output](witness_round1_f_before.txt) | Pass: all six refuse, with `view$members` intact and SQL correct. [Output](witness_round1_f_after.txt) |
| g / 741 | `9c7558b5`: availability accepted a deleted header and the membership fault at its old lookup boundary. The explanation deletion was eventually caught by a later coverage validation, rather than the axis lookup. [Output](witness_round1_g_before.txt) | Deleted headers and changed digests refuse on both surfaces; changed facts refuse for explanation. **Availability accepts the facts change at the header hook after provider preparation.** Genuine scheduled skips still pass. [Output](witness_round1_g_after.txt) |
| h / 795 | `37665a94`: "zero context was digested" from the mocked digest function. [Output](witness_round1_h_before.txt) | Pass: three strategy invocations, zero headers, and no digest invocation. The existing discarded-sink witness remains intact. [Output](witness_round1_h_after.txt) |

No historical witness returned an unexpected all-pass result. The public
stored-point result alone intentionally passes before its fix; its required
statement witness supplies the failure for (e).

Two current reproductions remain for the maintainer:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File dev/audit/ws132/run_round1.ps1 dev/audit/ws132/witness_round1.R a current
powershell -NoProfile -ExecutionPolicy Bypass -File dev/audit/ws132/run_round1.ps1 dev/audit/ws132/witness_round1.R g current
```

For (a), the supported default settings are retained throughout. Installing
the caller operator macros after the successful `sha256`-only assertions
causes the coverage refusal. The full requested macro witness is therefore
not green; the qualified digest fix alone does not establish it.

For (g), the second connection changes `BBB` to `AAA` in the sealed
membership rows inside the mocked availability-header lookup. SQL has
already decoded successfully, and the provider has already prepared its
inputs. The call returns instead of the requested refusal. This establishes
the missing strict refusal at that precise gap; it does not establish that
the returned projection mixes old and new member lists. The expectation is
retained for disposition, without moving the fault earlier to make it pass.
This also limits the updated handoff's Option A claim that any single
membership-fact change between statements must cause a refusal.

Final full-file runs, all serial and in fresh processes:

| DuckDB | Internal debug | Result |
| --- | --- | --- |
| 2.0.1 | on | 25 cases; 468 passing expectations, 3 failures, 1 error; 0 skips and test warnings. [Record](topic_round1_2.0.1_debug1.csv) |
| 2.0.1 | off | Same counts and affected cases. [Record](topic_round1_2.0.1_debug0.csv) |
| 2.0.0 | on | Same counts and affected cases. [Record](topic_round1_2.0.0_debug1.csv) |

All three per-case result CSVs compare identically. The four reported
failure/error entries are the operator-macro validation and decode in (a),
and the missing refusal and missing condition pulse for availability's
membership-facts arm in (g). Every original topic case passes.

The runners set the debug variable before loading ledgr. The PowerShell
launcher establishes `TMPDIR`, `TMP`, and `TEMP` beneath
`E:/ledgr-tmp/ws132/`; the R runners also set them internally. Disposable
test and control stores are in R's temporary directory. Startup locale
warnings are reported separately from test results.

## 2. Public removal controls

[Script](removal_check_public.R),
[DuckDB 2.0.1 record](removal_check_public_2.0.1.csv),
[DuckDB 2.0.0 record](removal_check_public_2.0.0.csv).
The outcomes agree across both engines, apart from the version column.

Every public surface is called on a real run handle (reconstruction uses
that handle's run ID and the public API's connection argument). Each run
is fully validated before its fault. For the two SQL-read pairs, both arms
remove the validator's axis comparison, while leaving its other checks
active. A decoder-only dictionary substitution leaves sealed R inputs
correct, so the R projection cannot mask the independent SQL-read check.
The second arm then removes only the decoder's proof-result branch.

| Pair | Check present | Only the isolated check removed |
| --- | --- | --- |
| Stored decision point | Decision-axis refusal at 2020-01-01 16:00 UTC | Stored target 2 is accepted despite the substituted nonrequested dictionary member. The scalar is unchanged; the wrong outcome is acceptance of an unproved prefix. |
| Empty instrument history | Same decision-axis refusal | Returns 0 rows despite the false dictionary; absence no longer forces the refusal. |
| Declared-session R projection; SQL intact | Decision-axis refusal | Publishes `BBB member FALSE`. Only `ledgr_availability_require_view` is disabled. |
| Bar-native R projection; SQL intact | Decision-axis refusal | Publishes first axis `AAA,CCC` instead of configured `CCC,AAA`. Only its axis refusal is removed; the fault changes an R config copy at the projection dependency. |
| Retained `INCOMPLETE` recovery | Decision-axis refusal before replay; all **46** persistent tables unchanged | The validator's digest/axis comparison alone is removed. Replay runs and returns equity `110,110`; all 46 tables remain unchanged and the retained status stays `INCOMPLETE`. The stop check remains active. |

The recovery control compares every persistent table in full, ordered by
all columns, before and after each arm. The replay wrapper calls the real
replayer and only records whether entry occurred. It is false in the
refusing arm and true in the removal arm. This is retained-INCOMPLETE
reconstruction, not a claim about a new DONE publication.

The additional statement control at `removal_check_public.R:58` has
`point.open = FALSE`, `cells = 0`, `holds = 0`. Removing only the two point
guard predicates produces one candidate cell. This directly establishes
the guard's logical effect; it is not an execution-plan or memory trace.

Approved witness classes (line references are in the final topic file
unless another file is named):

| Class | Establishing test or control |
| --- | --- |
| Live | Digest case at 456; interval case at 817 checks the hand-listed decision order and pinned digests. |
| Reopened | Interval case at 817, reopened handle record equals the live record. |
| Copied store | Interval case at 817, copied snapshot/run record equals live; a copied header digest then refuses at its exact pulse. [Focused output](witness_round1_i_after.txt) |
| Interval membership | Interval case at 817: `A,BC` on days 1-2, `AB,C` on days 3-4, with both accepted pinned digests. |
| Lifecycle: stopped prefix | `removal_check_public.R:127`: retained-INCOMPLETE corrupt digest, cold recovery validation, replay entry observation and all-table comparison. |
| Lifecycle: rollback | Transfer error/interrupt case at 861; header count is zero after rollback, alongside the existing ledger and equity assertions. |
| Lifecycle: attempt replacement | Same transfer/retry case: opening posted once, expected economics preserved, and all four replacement headers have the independently pinned AAA digest. |
| Lifecycle: interrupted publication | Existing digest case at 571: damaged committed digest refuses with FAILED/zero equity preserved; restored evidence recovers DONE and preserves stored digests. |

## 3. Point parts re-measurement

Built and installed committed
`7350d76e7192e4e54b8f7d3f89d2992362c73f54` with R 4.6.1 into sibling
`ws3-ws9-env/lib-7350d76e`; its `SOURCE_COMMIT.txt` contains that hash.
[Build runner](build_round1.ps1) archives the committed state first, so the
new uncommitted witnesses are excluded. Build output and the tarball remain
under `E:/ledgr-tmp/ws132/round1-build-7350d76e-20261229-185636/`.
Both `R CMD build --no-build-vignettes --no-manual` and `R CMD INSTALL`
succeeded. An initial archive extraction attempt used the wrong tar
executable and stopped before R; the successful build uses Windows tar.

Ran the unchanged `read_probe.R` once with that installed library, the
provided registry argument, the existing Cut 43 protocol, the requested
cost-look work directory and `--point-parts`. The private registry path
was supplied only on the command line and is absent from authored files.
Both eligible-set probes printed equal header digests (`TRUE`).

**Preparation, shared machine.** Medians as printed, five executions per
part/request, in seconds; full rows and printed minima are in
[point_parts_round1.csv](point_parts_round1.csv).

| Part | Point 1 | Point 4 |
| --- | ---: | ---: |
| Spans, sets up to the pulse | 0.101 | 0.093 |
| Proof, sets up to the pulse | 0.140 | 0.126 |
| Stored rows only | 0.012 | 0.013 |
| Anchors | 0.007 | 0.010 |
| Membership spans | 0.130 | 0.111 |
| Header and digests | 0.118 | 0.124 |
| Held nonmembers | 0.141 | 0.140 |
| Proof alone | 0.170 | 0.171 |
| Stored rows and proof | 0.175 | 0.170 |
| As built | 0.189 | 0.211 |
| Whole axis, every header | 0.165 | 0.166 |

These are separate executions, not a plan trace or additive stage clocks.
They establish no qualification result, gate margin, memory-peak claim or
materialization claim. In particular, the previous statement that stored
points generate candidate hold cells is superseded by the guard control;
the timings alone do not measure that mechanism. No timing conclusion
beyond preparation on a shared machine is claimed.

## Remaining work and scope checks

The full passing-after requirement cannot be met for (a) and the precise
availability-facts arm of (g) on this product state. Both remain visible
failures, without a skip, lowered expectation or product patch. The
maintainer must resolve or dispose them before this report can support
acceptance. No Cut 43 qualification, broad package check or whole-suite
claim is made by this round.

Final checks: `git diff --check` passes; the diff against HEAD is empty for
`R/`, `src/`, `man/`, `inst/` and `DESCRIPTION`. No loader-generated files
needed restoration. Searches of every authored script, record, report and
the modified test found no user-profile path or private registry locator.
The probe's disposable working copy was removed after measurement; the
build and library remain for inspection. HEAD remains `7350d76e7`, the
externally observed documentation commit. No commit or push was made.
