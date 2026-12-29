# WS132 (LDG-3458): implementation handoff

Role: record. From the WS3/WS9 agent, 2026-12-29, for the independent
implementation review, M1 (WS126) and the release coordinator.

Branch `fix/ws132-member-digest`, from `baseline/cut64-v0.3.0`, merged up to
`078a685e` (integration plus WS123, Cut 70 with its review patches and its
amended seal test, and WS135).
Authority: LDG-3458 as registered, the approved
[WS132 proposal](https://github.com/blechturm/ledgr/blob/4edf5de87/dev/audit/ws3_ws9/cut64_ws132.md)
with W1 to W11, and MA2 to MA4 of the accepted membership synthesis.

## Close review (2026-12-29, on the joint candidate)

The independent Type 1 close review at `7bdc7dc8` is PASS_AFTER_PATCHES
([close_review.md](close_review.md), verbatim). The maintainer authorized
its patches, finding 3's product correction included, before the Cut 43
gate window (decisions record, "WS132 close review: finding 3 taken before
the gate window"). Applied on `candidate/v0.3.0-cut64`:

| Finding | What changed |
| --- | --- |
| 1. Three contracted refusals had no witness that fails when the check is removed | Test only: the review's case "a reused validation proof stands for no held-suffix count, missing header or bar-native header cells", as given. With it, round 3's advisory A1: the projection witness gains the faults `count` (the member count changed with the axis kept) and `held_names` (only the names of the held flags changed), at every pulse and at the third pulse alone |
| 2. NEWS and the contract said a little more than the code does | Text only, the review's wording: the store gate, the run's source binding and the snapshot's seal check come before the one committed state (A2); the store condition (A4); the run store's snapshot and a separately attached snapshot file (A3); the fold-evidence sentence names reads that generate holds; a change the token cannot see is spelled out. `ledgr_prove_source()` is not moved |
| 3. The read's refusal assumed that no stored row sorts before its proof row | Product, as the review gives it (`R/diagnostic-decoder.R`, the check after the decode statement): a first row with a sequence at or below zero is examined; a negative one refuses as corrupt coverage, the proof row refuses with the decision-axis condition. One condition changed, two lines added |
| 6. Text | This file names the amended recovery test (A5); the validator's header comment lists the digest comparison; the help text of `ledgr_diagnostic_corrupt` names the held-nonmember count, the lost close and the missing header beside the member list |
| 4, 5, 7 | Not taken; no change was asked |

**The witness the maintainer required for finding 3:** "a stored row before
the proof row is refused under a reused validation proof". The validation
proof is reused (the store-file probe made blind, as elsewhere in the
suite); on a second connection one header's digest is set to the
empty-list digest, and the read refuses with the decision-axis condition;
then one stored row is added at sequence -1, and the read must still
refuse. Recorded with [witness_close_review.R](witness_close_review.R):
without the correction (`3d9024dd`) 1 of its 6 expectations fails, the read
returning rows; with it all 6 pass, on DuckDB 2.0.1 and 2.0.0
([before 2.0.1](witness_close_review_before_2.0.1.txt),
[before 2.0.0](witness_close_review_before_2.0.0.txt),
[after 2.0.1](witness_close_review_after_2.0.1.txt),
[after 2.0.0](witness_close_review_after_2.0.0.txt)). The two test-only
cases pass on both sides, as the review says: the checks existed and only
their witnesses were missing.

## Review round 2 (2026-12-29)

The re-check at `b40a3160` is CHANGES_REQUIRED (the section "Round 2
re-check" of [implementation_review.md](implementation_review.md),
verbatim): findings 1 and 2 block the joint pin; 3 to 6 are resolved; 7 and
8 are advisories.

| Item | State |
| --- | --- |
| 1. The view's check stripped the flags' names while the projection indexed by name | Fixed (`cf969e35`). The member and held flags are read by instrument ID on the unfiltered axis; a missing or ambiguous flag refuses; a held flag must be the one the decision-time position gives; the valuation and the published columns read those same checked values. Witness arms: swapped names, a wrong held flag, an ambiguous name. Recorded with [witness_round2.R](witness_round2.R): on `b40a3160` the case has 12 expectations, 6 fail ([before](witness_round2_f_before.txt)); on the fix all 12 pass ([after](witness_round2_f_after.txt)) |
| 2. Option A is not the single consistent read MA3 asks for | Fixed with option C, which the maintainer approved with five conditions (decisions record, "Cut 68 closed; option C approved for WS132; campaign and parity"). An availability or explanation read now runs in one read transaction. See "Finding 2" below |
| 7. Wording | "One digest per consecutive run of identical lists" throughout |
| 8. Cost wording | No cost is attributed to hold generation and no saving is claimed for a restored pre-read; the two requests of the eligibility probe are named; option C's cost is labelled unmeasured |
| Simplification: the point guard's time | Applied: the guard reads the requested pulse from `hdr`; the timestamp formatting is gone |
| Simplification: bar-native filtered IDs | Applied: one configured vector is proved and filtered |
| Simplification: one stored-decision union for `xstored` and `stored` | Declined. The two relations filter the two largest trace tables on different keys (the held nonmembers' cells; the requested instrument). Routing both through one union would put the instrument filter on a derived column, and I have not measured whether it still reaches the table scans on the history and point reads, which are the gate-sensitive ones. Two scans with their filters written on the tables stay |
| Operator macros | Advisory by the coordinator's ruling: inherited, fails closed, routed with the caller-settings work. The limit stays recorded in the round 1 section |
| Contract | Fold evidence names the reads that prove in their own statement, stored points and empty filtered results among them. Result reads describe the checked flags and now state the consistent read, the two transaction cases, the use-never-store rule and what the store token does and does not show |

### Finding 2: one committed state per view read (option C)

**What was built.** `ledgr_diagnostic_consistent_read()` in
`R/diagnostic-decoder.R` wraps the two view reads:
`ledgr_backtest_availability()` and `ledgr_run_explain()` (whose body moved
unchanged into `ledgr_run_explanation_read()`). Net production change since
`355be16e`, the performance repair below included: 117 lines added and 41
removed in two files, about a third of the additions comments. No new
stored evidence, no second cache, no general transaction helper: one
function with one caller pattern.

1. If the connection is already inside a transaction, it is the caller's:
   the read runs in it, nothing is begun or ended, and validation inside it
   stays cold exactly as before.
2. Otherwise, for a read that decodes the trace, the whole-trace validation
   runs first, outside any transaction, by the unchanged rule. This is the
   only place a proof is stored.
3. Then `BEGIN`, and at once the transaction id is read. That statement
   fixes the snapshot (probe line 1d) and the id is kept on the handle's
   validation state: `own` in `ledgr_diagnostic_require_coverage()` is true
   only when the connection's current transaction id equals it.
4. Every contributing read follows on that connection: the decode with its
   own proof, the provider, membership, positions, the header check, the
   marks, the terminal evidence, the projection.
5. `ROLLBACK` on every exit. Nothing is committed, so nothing is written.

**The correspondence argument (condition 3).** Times: the stored proof's
token was taken at `tK` by the validation of step 2; the snapshot is fixed
at `ts` (step 3); inside the transaction the token is taken again at `t1`,
after the coverage and summary rows have been read from the snapshot. So
`tK < ts < t1`. The token holds the process nonce, both store paths, the
snapshot id and root, the run's coverage row and summary hash as read from
the snapshot, and size and modification time of each store file and its
WAL.

A hit needs the token at `t1` to equal the stored one. Then the files show
no commit between `tK` and `t1`, so none between `tK` and `ts`: the
snapshot is the state the stored validation ran on. What each ordering of a
concurrent commit does:

| The commit lands | What the read does | Witness |
| --- | --- | --- |
| Before `tK` | The validation of step 2 sees it: it is simply the state being read | existing validation cases |
| Between `tK` and `ts` (after the validation, before the snapshot) | The snapshot holds the new state. The token differs from the stored one: the read validates its own snapshot cold and stores nothing | "a commit around the start...", arm `validated` |
| Between `ts` and `t1` (after the snapshot, before the file look) | The snapshot holds the old state; the files already show the commit. The token differs: the read validates its own snapshot, the old state, cold, publishes that state and stores nothing. The next read validates the new state itself | same case, arm `summaries` |
| After `t1`, during the rest of the read | Not visible to the read: it publishes the state it started on. The next read sees a changed token and validates | "a view read publishes one committed state..." and "...publishes the state it started on..." |

A proof is never stored from inside the transaction, because there the
validated state is the snapshot while a token taken afterwards describes
the files, which may already show a later commit (the third row).

**Where correspondence cannot be established, the read validates cold:**

- no token can be taken (an in-memory store, a missing path or file stat):
  no cache at all, as before;
- the token differs in any part;
- the transaction is a caller's: an uncommitted change is visible only to
  that connection, so no stored proof can describe it;
- the transaction id differs from the one ledgr recorded (another
  connection of the same handle, or a transaction ledgr did not open).

**What the token cannot show.** It sees a commit only through file size and
time. Seventy probed commits that changed a value all changed it, with and
without checkpoints, on both DuckDB versions; a commit that changes no
value (an update of a column to itself) writes nothing and leaves it
unchanged (probe line 3e). That is evidence, not a guarantee. A commit that
changed a value and
left both unchanged would let a stored proof stand for a state it did not
validate, inside or outside a transaction: this is the reuse rule's
standing limit, unchanged by this round. What then still refuses is each
read statement's own membership proof, which no reuse replaces. The witness
"a held nonmember needs a sealed close..." and the second half of "...the
next read refuses a changed header or membership" make the probe blind on
purpose and show the statement, respectively the view's header check,
refusing while the cached validation stands. A deleted header under a blind
probe is outside that: it is whole-trace coverage, which only validation
checks.

**One change to the inherited store rule, flagged for the reviewer and the
maintainer.** The validation of step 2 runs in autocommit, as every
validation before this round, so each of its statements sees the latest
commit. A commit landing between two of them would be validated in part on
each side, and the old rule stored the token taken afterwards: a proof of
no single state. Condition 3 forbids that. The proof is now stored only
when the token taken before the validation's statements equals the one
taken after them (one comparison with a value the function already had).
The existing comment warned that validation's own temporary relations
might move the token. They do not: on the test fixtures the proof is stored
and reused, and on the real store the later reads use the stored proof
([read_probe_round2.txt](read_probe_round2.txt)). Its witness is the last
arm of the case "a commit around the start...": two commits that move the
store files and leave every value as it was land during the validation
before a read; that proof is not stored, the next read validates again, and
the read after that reuses the new proof. The
maintainer approved it under condition 3 with its dedicated witness
(decisions on the campaign, revision 4, section 4). It can be struck
without touching the rest: the transaction does not depend on it.

**The error path.** The rollback is registered before `BEGIN` and runs on
every exit: return, refusal, R error, interrupt. `BEGIN` and the first id
read are one uninterruptible step, so no interrupt can leave a transaction
without its rollback registered. After an error the original condition is
kept; a failed rollback is not allowed to replace it. On a normal return a
failed rollback is an error. A caller's transaction is never touched: the
function returns before any of this.

**Conditions and safeguards, with code and witnesses.** All witnesses are
cases of `tests/testthat/test-persistence-fold-evidence.R`, recorded with
[witness_round2_finding2.R](witness_round2_finding2.R) against `355be16e`
(before) and this commit (after) on both DuckDB versions:
[before 2.0.1](witness_round2_f2_before_2.0.1.txt),
[before 2.0.0](witness_round2_f2_before_2.0.0.txt),
[after 2.0.1](witness_round2_f2_after_2.0.1.txt),
[after 2.0.0](witness_round2_f2_after_2.0.0.txt).

| Condition or safeguard | Code | Witness, before and after (same on both versions) |
| --- | --- | --- |
| C1. Reuse only in ledgr's own transaction on an idle connection; a caller's stays cold and is never ended | `own` in `ledgr_diagnostic_require_coverage()`; first line of `ledgr_diagnostic_consistent_read()` | "a view read ends its own read transaction on every exit and leaves a caller's transaction as found": before 2 of 34 fail (no transaction during the read), after all pass. It shows the caller's uncommitted change seen, validated cold, the same transaction id afterwards and the change still uncommitted |
| C2. One snapshot across all contributing reads | the wrapper around both entry points | "a view read publishes one committed state when a close is deleted during it" (the reviewer's interleaving): before 1 failure and 1 error, after all pass. "...publishes the state it started on...": before errors, after all pass |
| C3. A commit after the snapshot; A never used or stored as B; cold where unsure | hit and store rules in `ledgr_diagnostic_require_coverage()` | "a commit around the start of a view read is validated cold and stores no proof": before 4 failures and 1 error, after all pass |
| C4. The membership proof stays in every reading statement, independent of reuse | unchanged decoder statements | "a held nonmember needs a sealed close only when its decision must be generated", rewritten to a blind probe: passes before and after, the cached validation standing in both |
| C5. Concurrent modification, stale proof, caller's transaction, rollback, error path; read-only | as above | the four cases above; the own-transaction case also shows the store files' size and time unchanged by a read and the transaction gone after a refusal and after an interrupt |
| S1. Token read inside the transaction; a mismatch validates cold | `ledgr_diagnostic_persisted_state()` call order, commented | C3's case |
| S2. The reviewer's interleaving fails before | - | C2's first case |
| S3. The close review examines the token | - | for the reviewer: the correspondence argument above |
| S4. File look only after the snapshot is fixed | the id read after `BEGIN`; the token after the coverage and summary reads | probe line 1d; C3's case, arm `summaries` |
| S5. Use, never store, inside the transaction | `!own` on the store branch | C3's case: after the read that validated cold inside, the next read validates again |

**Witnesses of this workstream rewritten to the single-snapshot behaviour**
(none existed on the baseline `078a685e`; no baseline test was changed in
round 2; the workstream's one baseline amendment is the recovery test,
`tests/testthat/test-state-reconstruction.R`, under the maintainer's
disposition recorded below):

| Witness | Asserted before | Asserts now |
| --- | --- | --- |
| "a decoded decision cannot lose or change its header or membership before projection" (round 1), now "a view read publishes the state it started on and the next read refuses a changed header or membership" | A header deleted, a digest changed or a fact changed by a second connection after the decode made that same read refuse. Its last part recorded option A's limit: a change after the view had read the facts returned the reference projection | Any such change during the read is not seen: the read returns the state it started on, and the next read refuses. A changed digest or fact committed before a read, unnoticed by the probe, is refused by the read itself. Option A's limit is gone: there is no later point in a read at which a change becomes visible |
| "a held nonmember needs a sealed close only when its decision must be generated" (round 1) | The bar was deleted by a second connection inside the read, after validation | The bar is deleted before the reads, in a commit the probe is made not to notice, so the cached validation stands and the reading statement alone refuses. Same refusal, same pulse, on the same three reads |

**Cost, and a regression of this round that the probe found.** Per warm
view read the transaction adds about eight small statements: two
transaction-id reads to see whether the connection is idle, the validation
of step 2 on its hit path (the coverage row, the summary row, two id
reads), `BEGIN`, one id read and `ROLLBACK`; inside, each validation call
reads one id where it read two.

A preparation probe on the real store, one session, not gate evidence
([read_probe_round2.txt](read_probe_round2.txt)):

| Build | Later history | Later point | Later full |
| --- | ---: | ---: | ---: |
| `7350d76e`, round 1 | 3.261 s | 0.957 s | 2.653 s |
| `5b480feb`, round 2 with the transaction | 4.579 s, then 3.831 s | 0.992 s, 0.983 s | 2.857 s, 2.876 s |
| `ef67afad`, the repair below | 3.131 s | 0.911 s | 2.827 s |

The later history read had become about a second slower. The profile put
it in the view's per-pulse checks, not in the transaction: the round 2 fix
for finding 1 (`cf969e35`, already in the pushed `355be16e`) matched flag
names to the axis and tested their uniqueness at every pulse. I had not
measured that fix on the long window. `ef67afad` keeps the previous pulse's
name lists with the indexes they give, and the previous axis with its
uniqueness and suffix order, and recomputes only when one changes: the same
checks and refusals, about a fifth of the time in the two functions. The
transaction itself does not show above the session's noise: the point read
is no slower than on the round 1 build. The full read does not pass
through any of this code; its differences are the session's spread. The Cut
43 gate window on the joint candidate decides, as for the rest of WS132.

A probe on plain DuckDB 2.0.1 and 2.0.0
([snapshot_probe.R](snapshot_probe.R),
[2.0.1](snapshot_probe_2.0.1.txt), [2.0.0](snapshot_probe_2.0.0.txt), equal
on both):

- A transaction's snapshot is fixed by its first statement that reads the
  store or the transaction id (line 1d). Not by BEGIN, and not by a
  statement on no table.
- Each of 70 same-size commits by another connection in the same process
  changed the size or time of the store file or its WAL, read by path with
  the writer's handles open. A second process cannot open the store.
- No commit that changed a value was found to leave both files' size and
  time unchanged, with or without checkpoints. An update of a column to
  itself writes nothing and leaves both unchanged (line 3e). These are
  observations on one small table, not a proof.

Checks on the final code of this round (worktree loader; light topic runs
only, the whole suite is the coordinator's qualification):

| Topics | DuckDB, debug | Tests | Expectations | Failures |
| --- | --- | ---: | ---: | ---: |
| Fold evidence, result reads | 2.0.1, on | 57 | 1,440 | 0 |
| Fold evidence, result reads | 2.0.0, off | 57 | 1,440 | 0 |
| The eight other topics whose tests read availability or explanations (completion and valuation disclosure, prepared views, provider knowledge and timing, point-in-time facts, state reconstruction, strategy outputs, valuation and terminal outcomes, walk-forward fold lifecycle) | 2.0.1, on | 145 | 2,706 | 0 |

The eight other topics ran on `ef67afad`, before the last witness arms were
added to the fold-evidence file; no product code changed after it. The
before and after records of the finding 2 witnesses were taken at
`355be16e` and `4d8e7ba9`.

**For the reviewer, as the maintainer asked:** examine both the store-rule
change in `ledgr_diagnostic_require_coverage()` and the index reuse in
`ledgr_availability_view_flags()` and `ledgr_availability_require_view()`,
its invalidation when a name list or the axis changes included. The reuse
is keyed on the four name lists (axis, member flags, held flags, positions)
and on the axis with its member count. The witness "declared projection
proves its published axis flags and held suffix" now also applies each of
its six faults (order, flag, suffix, swapped names, held, ambiguous name)
at the third pulse of a read alone, after two clean pulses have filled the
kept indexes, and requires the refusal at that pulse.

## Review round 1 (2026-12-29)

The independent implementation review
([implementation_review.md](implementation_review.md), verbatim) is
CHANGES_REQUIRED: six blocking findings and two advisories, every fix
inside the accepted design. All eight are applied.

| Finding | What changed | Commit |
| --- | --- | --- |
| 1. The declared-session view proved `view$members` but published `view$axis`, `view$member` and `view$held` | At each committed header the view is checked on the very axis and flags it publishes, before any filter: members first with the header's digest, the rest held, unique and in byte order, the axis filling the header's cells. The bar-native view's configured vector must have the header's digest and fill its cells | `37665a94` |
| 2. The view's inputs and headers come from separate statements | Option A, below. A pulse at which the decoded trace holds an instrument decision must have a header at the lookup; a missing one refuses | `37665a94` |
| 3. The fixed path hashed `ax` while holds use `dict`; the suffix check counted held nonmembers upstream of the bar join | The fixed header's digest and member count come from the dictionary in its ordinal order. The held nonmembers' cells are formed once, before any filter; the read refuses a header one of whose held nonmembers has neither a stored decision nor a finite sealed close, and the holds are read from that same relation | `aed76acd`, `9c7558b5` |
| 4. Unqualified digest functions; the empty-ID test and `IS DISTINCT FROM` followed the collation | Every digest function is named in DuckDB's own catalogue and no operator is used. The empty-ID tests and the digest comparisons are typed `COLLATE C` | `aed76acd`, `9c7558b5` |
| 5. The hold-generation shortcut had lost its guard | A read of one cell whose decision is stored generates no hold: a guard inside the one statement. The header proof does not depend on it | `9c7558b5` |
| 6. The removal controls did not isolate the reads | Public removal pairs with validation already satisfied, the INCOMPLETE recovery witness and the witness index: Codex, under [codex_task_round1.md](codex_task_round1.md) | with the witnesses |
| 7. Work for sinks and pulses without a header; wording; extra passes in the view | No digest index for a sink without headers; no digest for a pulse without a context cell. One digest per consecutive run of identical lists, in the fold and in the view. The view's check runs inside its existing per-pulse preparation | `4d50236c`, `37665a94` |
| 8. Cost wording; stale comments; telemetry recovery link | The cost section below states the observed peaks and calls margins and stage costs estimates. Codec-3 comments removed. Telemetry And Recovery links to the reconstruction rule | `aed76acd`, this commit |

### Finding 2: why no transaction, and what that leaves

The synthesis asks for the comparison "in the same consistent store read".
The finding's wording asks for one consistent read across the trace scope,
the projection inputs and the header lookup.

**What option A does.** The view already compares what it resolves with
each header's digest. The hole was a header deleted after the decode and
before the lookup: that pulse then counted as having no header and passed
unchecked. Now every time at which the decoded trace holds an instrument
decision must have a header row at the lookup. A missing one is a missing
operand and refuses.

**What it closes.** At every committed header in scope the axis the view
publishes is the one its header's digest proves, whatever another
connection does between the view's statements:

- a header deleted after the decode refuses;
- a digest changed after the decode refuses;
- facts changed after the decode and before the view reads them refuse,
  because the view then resolves a list its header does not prove.

**What it does not refuse, and why that is not a wrong result.** Facts
changed after the view has read them are not seen by this read. It returns
the projection of the facts it read, which its headers proved, as if it had
finished before the change. My first statement of option A said every
change between the statements refuses; the witness showed this case and
the claim is corrected here.

**What it is not.** It is not a literal single snapshot of the store across
the view's statements. Beside the case above, the one interleaving left is a
change to both the header and the facts that keeps them equal, which is the
coordinated rewrite the contract already places outside the proof.

**The alternatives, for the reviewer.**

| Option | Effect | Cost |
| --- | --- | --- |
| B. A read transaction, validation cold on every read | A single snapshot. The cached validation is refused inside an explicit transaction (`R/diagnostic-decoder.R`, `ledgr_diagnostic_require_coverage()`), because an uncommitted change is visible only to that connection | One whole-trace validation per availability or explanation read: 0.35 to 0.40 s on the gate's calibrated baseline. A later history read would go from 2.25 s to about 2.6 s (ratio about 1.16 against the 1.05 gate), a later point read from 0.68 s to about 1.05 s (limit 1.00 s). Estimates from the baseline record and the look; both gates would miss |
| C. A read transaction with the cached validation admitted when ledgr opened it on an idle connection | A single snapshot. ledgr's own read transaction holds no uncommitted row, so the reason for the rule does not apply to it | Unmeasured: one BEGIN and one ROLLBACK per view read beside the existing transaction probe; no added validation. It changes the accepted validation boundary: a decision for the maintainer |

The release coordinator ruled that A needs no maintainer decision and that
the reviewer rules on it at the re-check. `ledgr_diagnostic_require_coverage()`
is untouched.

### The witnesses, the controls and what they showed

Codex wrote the witnesses, the public removal controls and the
re-measurement under [codex_task_round1.md](codex_task_round1.md); its
record is [codex_report_round1.md](codex_report_round1.md), with one output
file per witness before and after its fix. Every witness fails on the code
before its fix. `test-persistence-fold-evidence.R` now has 25 cases and 472
expectations, none failing, in my runs after the two adjustments below
(worktree loader: debug on with DuckDB 2.0.1, and debug off with DuckDB
2.0.0). Codex's three-way matrix predates the adjustments and shows the
four expectations they concern as open.

Codex left two witnesses failing, correctly, without weakening them. I
disposed both, and the reviewer should check the dispositions:

1. **Operator macros (witness a).** My brief asked for more than the
   finding: caller macros named like the operators (`||`, `+`, `-`, `//`,
   `%`) beside the `sha256` macro. With those in place the diagnostic
   validation refuses ("coverage is corrupt"), because the decoder's
   arithmetic is written with operators and a caller's macro of that name
   replaces them. That is so with and without this workstream, and it fails
   closed. The finding's case, a caller's `sha256` macro, is witnessed and
   passes. I removed the operator part from the suite witness and record it
   here as an open limit for routing: making the whole decoder immune would
   mean writing every operator in its statements as a catalogue function,
   as the snapshot hash does. The file `witness_round1_a_after.txt` shows
   the witness as Codex left it.
2. **Facts changed after the view read them (witness g).** Codex injected
   the facts change inside the header lookup, after the view had read its
   facts, and the availability result did not refuse. As said above, that
   read returns the projection its headers proved. The witness now injects
   the change where the rule applies, between the decode and the view's
   read of the facts, where both surfaces refuse; and it asserts separately
   that a change after the view read its facts returns the reference
   projection. `witness_round1_g_after.txt` shows the witness as Codex left
   it.

The public removal controls ([script](removal_check_public.R),
[2.0.1](removal_check_public_2.0.1.csv),
[2.0.0](removal_check_public_2.0.0.csv), equal on both versions) use public
calls on a run handle with the whole-trace validation already satisfied:
a stored point, an empty history, an R-only fault on a declared-session and
on a bar-native run, and recovery of a retained `INCOMPLETE` run with a
corrupt digest (refused before replay, all 46 persistent tables unchanged).
With only the isolated check removed, each returns the wrong or unproved
result. Codex's report lists, per approved witness class (live, reopened,
copied store, interval membership, stopped prefix, rollback, attempt
replacement, interrupted publication), the case that establishes it.

**The point parts, re-measured** on the committed state `7350d76e`
([point_parts_round1.csv](point_parts_round1.csv); preparation, shared
machine, medians of five, two requests): stored rows only 0.012 to 0.013 s;
membership spans 0.11 to 0.13 s; the proof alone 0.17 s; stored rows and
proof 0.17 to 0.18 s; the statement as built 0.19 to 0.21 s. Separate
executions, not a plan trace. The guard's effect is established by the
statement control (no candidate cell is formed for a stored point), not by
these timings, which do not show a saving: the as-built figure is within
the look's noise of the earlier one.

## What a researcher gets

The decision record of a run names the instruments its strategy was shown,
and says so again on every later read. Before, the record was rebuilt by the
query that checked it. A member list of the same size naming another
instrument passed every count, order and close check, and a session
collation changed a correct record on read.

## What changed

| File | Change |
| --- | --- |
| `R/db-schema-current.R` | `run_diagnostic_pulses` gains `member_digest VARCHAR NOT NULL` and `CHECK(regexp_full_match(member_digest, '[0-9a-f]{64}'))`. The statement is the one measured in the delta note |
| `R/diagnostic-codec.R` | Codec rule 3 to 4. `ledgr_member_digest()` (R), `ledgr_member_digest_sql()` (the same over a group's rows) and the empty-list digest |
| `R/fold-loop.R` | Capture in P2, after the context is built and before the callback, from the context's own `members`. One integer per pulse and one digest per consecutive run of identical lists. The digest joins the header where the fold assembles it |
| `R/diagnostic-decoder.R` | The shared axis statement carries each header's stored digest and the digest of the list it resolves. The validator compares them in its axis statement. A read that generates holds proves its axis in the same statement. The validation and read statements compare text keys by bytes and name their sort directions |
| `R/diagnostic-records.R` | Three run-key predicates and one sort made independent of session settings, on the same read path |
| `R/availability-results.R` | `ledgr_availability_require_axis()`: the declared-session view's ordered members, and the bar-native view's configured vector, against the committed headers, before any instrument filter |
| `R/derived-state.R` | Recovery validates the whole committed trace before replay, repair or status publication |
| `R/condition-reference.R`, `man/` | `ledgr_diagnostic_corrupt` carries `run_id` and `ts_utc` for an axis difference |
| `inst/design/contracts.md`, `NEWS.md` | Fold evidence (the rule and its proof boundary), result reads, reconstruction, current format (codec 4) |
| `tests/testthat/test-persistence-fold-evidence.R` | One rule-named case, 68 expectations |
| `dev/audit/ws132/` | This note, the removal controls and their two records |

Not changed, as the proposal said: `R/run-resume.R`, `R/output-handler.R`,
`R/availability-diagnostic-writer.R`. The writer and the handler pass the
column through.

## Where the implementation differs from the proposal's wording

Each is a choice inside the accepted design. The reviewer should check them.

1. **No hunk in the prepared provider.** The proposal expected the provider
   to expose a "same prefix" signal. The fold compares the member vector it
   is about to hand over with the last one it digested (`identical()`), and
   digests only when it differs: one digest per consecutive run of
   identical lists (a sequence A, B, A digests A twice). That is the
   strongest form of "known to be the same", and it needs nothing from the
   provider. A fixed basket hands
   the same vector every pulse and is digested once.
2. **The stored-point pre-read is gone.** A point read used to ask first
   whether the cell had a stored decision, and resolved the axis only for a
   hold. The proof has to run either way, so there is now one statement: a
   cell with a stored decision is answered by that row and no hold is
   generated, and its header's list is proved in the same statement. This
   removes a query and nine lines. A stored-point read now costs an axis
   resolution, as the proposal accepted.
3. **Uniqueness and contiguity are implied, not separately counted.** MA3
   lists unique member IDs and contiguous ordinals beside the digest
   comparison. The ordinals are generated by `ROW_NUMBER()` in the same
   statement. A duplicated ID changes the framed bytes, so it cannot have the
   producer's digest (the producer's list has no duplicate). No separate
   count is added. Say if the review wants the explicit counts anyway; they
   cost a distinct count per epoch on every read.
4. **Byte-exact by typing, not by `encode()`.** Keys are typed `COLLATE C`
   where a statement reads them, and the relations built from them keep that
   type. Probed on DuckDB 2.0.1 and 2.0.0: joins, grouping, distinct counts,
   `UNION`, `IN`, `NOT EXISTS` and window partitions on such a column are
   byte-exact under `default_collation = 'nocase'`, and a comparison with an
   untyped column takes the typed side's rule. The house pattern
   `system.main.encode()` would have wrapped about forty comparisons and made
   the join keys on `snapshot_bars` expressions. Every `ORDER BY` in these
   statements now names `ASC`.
5. **The setting-independence reaches the whole validator and the two
   run-keyed reads beside it**, not only the axis statement. Otherwise a
   changed default order makes an earlier statement refuse with a "coverage"
   message before the axis statement runs. Cut 70's pin and checks are
   untouched and still come first on every public route.
6. **The read's proof also checks that the held nonmembers fill the header's
   cells** (`cells = members + held nonmembers`). The validator already
   counts this; a cached validation does not stand for the read's own axis.

## The proof boundary

The digest proves that each reconstruction names the list the producer
handed over, in its order. It assumes intact producer evidence and correct
capture and checking. A wrong answer shared by both resolvers is Cut 69's
subject. A coordinated rewrite of evidence and facts is outside it. The
contract says so.

## Verified

DuckDB 2.0.1, worktree loader, debug on, topic runs only.

| Check | Result |
| --- | --- |
| `test-persistence-fold-evidence.R` | 16 tests, 407 expectations, none fail. The new case: the five accepted vectors in R and in SQL; stored digests of a changing and a fixed universe against hand-listed members; an equal-width substitute in the sealed sets, a digest of another pulse's list and a member list planted on a header without members, each refused at its pulse by full, instrument-filtered, empty-filtered and point reads, the availability result and the explanation; malformed and missing digests refused by the store; the same record under `nocase`, `DESC` and `NULLS_FIRST`; a strategy handed a substitute refused before commit with nothing kept; no digest on a sweep candidate; an interrupted publication refused on a damaged digest with no status write, then recovered with the digests as stored |
| Removal controls, [script](removal_check.R), [2.0.1](removal_check_2.0.1.csv), [2.0.0](removal_check_2.0.0.csv) | Equal on both versions. Commit comparison removed: the substituted run commits `DONE`. Commit comparison removed: each of the four reads still refuses by its own proof; read proof removed too: the false record is returned (`CCC,bbb,AAA` where the strategy saw `BBB,CCC`). SQL checks removed: both R views still refuse; R view check removed too: `bbb` is shown as a member. Recovery check removed: the damaged run is published `DONE` |
| The same topic with debug off | 407 expectations, none fail, on DuckDB 2.0.1 and on 2.0.0 |
| Twenty neighbouring topic files (result reads, reconstruction, completion, recovery, run lifecycle and discovery, connections, current format, durability, provider timing, decision axis, valuation, verification gates, disclosure, corporate actions, price basis, walk-forward) | 239 tests, 4,794 expectations, 4,786 pass. The eight that do not are the four items below |

### The four items that do not pass, and whose they are

| Test | What it shows | Whose |
| --- | --- | --- |
| `test-persistence-current-format.R:25-26` (four expectations) | The catalogue has six more column attribute rows and seven more constraint attribute rows: the new column and its check, nothing else | Expected. WS126 amends the two golden files |
| `test-verification-store-and-codebase-gates.R:24, 39` (three expectations) | The typed binding `ledgr_diagnostic_codec_rule_version` is 4 where the test expects 3 | Expected. WS126 applies the typed bindings with the marker |
| `test-snapshot-identity-and-verification.R:720` (one error) | Cut 70's refusal met a Cut 57 test that seals on a supplied connection under `DESC`, `NULLS_FIRST` and `NOCASE`. It was present on the baseline without this branch | Closed. The maintainer disposed it, the baseline carries the amended test (`078a685e`), and this branch merged it |
| `test-state-reconstruction.R:241` (one error) | **A consequence of this workstream.** Recovery refuses a ledger edit that the run's trace contradicts | Closed. Disposed by the maintainer and applied in `872bb279`; see below |

After the merge of baseline `078a685e`: the snapshot-identity, fold-evidence,
state-reconstruction and connections topics pass together (67 tests, 1,450
expectations, none fail). What still fails on this branch is only the six
expectations that wait for WS126's fixtures and bindings.

## Cost on the long window, before the implementation is final

Preparation, not gate evidence: single calls in fresh processes through the
guard, Balanced plan, shared machine. Before is the Cut 69 build
(`40343f75`), after is `c3389bde`. Each build reads its own store of the
1998 to 2026 Sharadar window; both stores have the same snapshot root, so
this workstream does not move snapshot identity. Scripts:
[cost_look.R](cost_look.R) (one registered Cut 43 cell per process, with
the protocol's own workload), [cost_look_summary.R](cost_look_summary.R),
[read_probe.R](read_probe.R); aggregates in [cost_look.csv](cost_look.csv).

| Cut 43 clock | Before | After | Ratio | Calls per build |
| --- | ---: | ---: | ---: | ---: |
| Unscheduled long run | 31.87 s | 32.15 s | 1.009 | 3 |
| Validation before commit | 0.557 s | 0.643 s | 1.155 | 3 |
| Full read, first | 3.905 s | 3.923 s | 1.005 | 2 |
| Full read, later | 2.863 s | 2.941 s | 1.027 | 2 |
| History read, first | 4.257 s | 4.674 s | 1.098 | 5 |
| History read, later | 2.957 s | 3.134 s | 1.060 | 5 |
| Point read, first | 1.904 s | 2.135 s | 1.122 | 5 |
| Point read, later | 0.856 s | 1.127 s | 1.316 | 5 |

Process peaks, medians: the full unscheduled read 3,077 to 3,112 MiB, the
point read 1,193 to 1,196 MiB, the history read 1,196 to 1,193 MiB, the
unscheduled run 1,549 to 1,385 MiB (three calls). These are preparation
figures; the later repetitions of the history and point cells ran beside
other jobs, and the same read varies by about 0.2 s between processes here,
so a ratio within a few percent of one is not established either way.
Every margin against a gate below is an estimate from these figures and the
calibrated baseline, not a measurement under the gate's conditions.

**The figures in this section were measured on `c3389bde`, before review
round 1.** Round 1 changed the point read's statement (the hold-generation
guard and the held-nonmember relation). The re-measured parts are in
`point_parts_round1.csv` once Codex's task has run; until then the parts
table below describes the statement as it was.

### The point read: where the 0.2 s goes

The requests of the registered point cell are stored decisions (the
unscheduled run rebalances every pulse). Before this workstream such a read
returned the stored rows and resolved no axis. The accepted design requires
the proof there too: "A point verifies the complete prefix at the requested
header, including a point served from stored decision rows" (synthesis,
MA3), confirmed by the maintainer on 2026-12-29.

The read's one statement, timed in parts on the long window (medians of
five, two requests, [read_probe.R](read_probe.R) `--point-parts`):

| Part | Seconds |
| --- | ---: |
| The stored rows alone (the former pre-read) | 0.01 |
| Resolving the membership spans of the universe | 0.11 to 0.13 |
| The header with its stored and resolved digest | about 0.015 more |
| The held nonmembers, for the cells check | about 0.02 more |
| The proof alone | 0.15 to 0.18 |
| Stored rows and proof, no hold generation | 0.16 to 0.19 |
| The statement as built | 0.19 |
| For comparison: the axis of every header of the run | 0.17 to 0.19 |

So the cost is the membership resolution, which is the same work whether
one header or all are asked for. The parts are separate executions of
pieces of the statement, not a plan trace: they do not establish a cost per
stage, a saving, or what the whole statement materializes. In particular
they attribute no cost to hold generation. Round 1 restored the guard that
keeps a stored point from forming a candidate hold; a statement control
shows it works, and the re-measured parts show no saving from it.

Alternatives tried or sized, inside the maintainer's limits (no other
cache, no second decoder, no added stored evidence):

| Alternative | Effect | Verdict |
| --- | --- | --- |
| For a point, resolve only the sets and intervals eligible by its pulse (two predicates in the same statement) | Same header digest on both requests tried; the piece ran 0.01 to 0.02 s faster in separate executions | Tried on two requests only: the first and the fourth request of the registered point cell (one instrument at the middle of its buy fills, another instrument at the middle of its own), by editing the statement text in the probe. Not a measured saving of the whole read. Not worth a second path through the statement |
| Restore the pre-read and put the proof in it | Not measured and not implemented. A point that is a hold would then run the proof in two statements | Sized by reasoning only; no saving is claimed |
| Resolve membership at one instant with its own statement | Not written, not measured | A second formulation of the membership rule beside the decoder's, which is the duplication this workstream exists to remove |

The single statement is the simplest form I can find inside those limits.
Against the calibrated baseline of the gate (later point read 0.68 s, limit
1.00 s; first 1.42 s, limit 2.00 s) the look's added 0.2 s would leave both
inside their limits with less margin. That is an estimate; the window on the
joint candidate measures it.

### The history read

A later history read is about 3 s here, of which the diagnostic decode is
about 0.13 s and the availability view's own per-pulse work about 84
percent (profiled, [read_probe.R](read_probe.R) `--profile`). This
workstream adds the digest aggregation in the decode and the R view check,
measured at about 0.05 s per read (one R digest of a 500-member list takes
0.11 ms; a read needs one per run of identical lists). With the R view
check switched off in the loaded namespace the read is not measurably
faster. The first read also pays the validation's added 0.04 to 0.09 s.

Expected on the gate's baseline: roughly 0.1 to 0.15 s on a first history
read of 3.27 s, a ratio near 1.04 to 1.05. **The two 1.05 history gates are
at risk.** The window on the joint candidate decides; a miss returns to the
maintainer.

## Disposed by the maintainer (2026-12-29): recovery refuses a ledger edit that contradicts the trace

His words are in `maintainer_decisions_2026-12-29.md` on
`plan/release-v0.3.0`. Applied in `872bb279`: the reconstruction test's last
block expects the classed refusal with every stored table unchanged, and
keeps a positive witness (an alteration coherent with the retained evidence
still changes the result); the contract states that the ledger remains the
authoritative source for economic reconstruction, that recovery refuses a
detectable contradiction between ledger and retained evidence before
replay, repair or publication, and that snapshot verification does not
authenticate ledger events. Positive reconstruction, projection repair and
rollback coverage are unchanged. State-reconstruction topic: 16 tests, 497
expectations, none fail. What follows is the analysis as it was sent.

`test-state-reconstruction.R:260-267` edits a `DONE` run's ledger fill (price
11 to 10, debit to match) and expects reconstruction to rebuild equity from
the edited ledger: one dollar more wealth. It witnesses the contract
sentence "The ledger remains authoritative. Snapshot proof does not
authenticate ledger events. A coherent edit to those events can therefore
change reconstructed results."

With this branch the same call refuses: `ledgr_diagnostic_corrupt`,
"association evidence is corrupt". The cause is the recovery check that
MA4 and the proposal ask for: recovery validates the whole committed trace
before any replay. That validation has always compared each stored fill pair
with its ledger event. The edited ledger says 10; the run's own certified
pair says 11.

This is the accepted design working, not a slip in it. But neither the
synthesis nor my proposal named this consequence, and it changes an existing
test's expectation, which only the maintainer may dispose.

- Before this branch, an `INCOMPLETE` run's recovery already decoded the
  trace and refused the same edit. A `DONE` run's recovery did not. The
  branch makes the two alike.
- A rewrite of the ledger and of the trace's pair together still changes
  the reconstructed result. That is the proof boundary the contract now
  states: a coordinated rewrite is outside it.

| Option | Consequence |
| --- | --- |
| **The refusal stands (recommended).** The test's last block expects the classed refusal with nothing written; the contract sentence says the committed trace binds the fills it recorded, and that a coordinated rewrite of ledger and trace is outside the proof | Recovery of a `DONE` run stops trusting a ledger that its own trace contradicts. One existing expectation changes, by disposition |
| Recovery compares only the member digests | The old test passes unchanged. Recovery needs a narrower validation entry beside the whole-trace one (more decoder surface), and it departs from MA4's "whole committed proof" |

I have not touched that test.

## For M1 (WS126)

- **Catalogue delta.** The implemented statement is character for character
  the one measured in
  [`ws132_delta.md`](https://github.com/blechturm/ledgr/blob/497f4c89/dev/audit/ws3_ws9/ws132_delta.md#1-column-and-catalogue-delta):
  column `member_digest`, position 6, `VARCHAR`, not nullable, no default;
  one `CHECK` with expression
  `regexp_full_match(member_digest, '[0-9a-f]{64}')`. Two added rows, none
  removed or changed. `test-persistence-current-format.R` fails on this
  branch on exactly that difference until WS126 amends the two golden files.
- **Codec.** `ledgr_diagnostic_codec_rule_version` is `4L`. No new key.
- **Store marker.** Untouched: this branch still says schema 136 with a
  different catalogue. Its stores are disposable development stores.

## Owed

- The Cut 43 window on the joint candidate after WS126's marker: the gate
  evidence. The preparation look above names the clocks to watch.
- The independent implementation review.
- The whole suite with debug on, the debug comparison and the package
  checks, in the cut's joint qualification.
