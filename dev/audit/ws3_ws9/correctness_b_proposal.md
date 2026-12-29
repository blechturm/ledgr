# Investigation B: bounded implementation proposal, revision 3

Role: implementation proposal for the cut-approval checkpoint, 2026-12-29.
Numbering as the maintainer retained it: Cut 70, WS133, LDG-3459 and
LDG-3460. **Nothing here is registered, implemented or authorized for
implementation.**

Revision 3 replaces revision 2 (`b893de12`). It follows the focused Type 2
challenge (REVISE_SEED) and the maintainer's disposition of it, both on
`plan/release-v0.3.0` under `dev/release/v0.3.0/`
(`cut70_type2_response.md`; `maintainer_decision_cut70_boundary.md`, last
section). The [inventory](correctness_b_inventory.md) is the companion file.

| Revision 2 | Revision 3 |
| --- | --- |
| About thirty statements rewritten in setting-independent form | **Withdrawn.** No SQL statement is edited. LDG-3460 is the inventory, its dispositions and the controls that show the connection-level protections fix the original defects |
| A pin mark so pinned connections skip the check | Dropped. The check is read inside the existing store-gate statement, which adds no statement on any path |
| Rechecks on create; two checks around each read | Create takes the entry check only. List, info and validation take one check before return |
| "Session values", "equivalent readbacks" | The statement forms and the accepted values are named |
| The decoder residual, stated for one path | One boundary for every statement, as the maintainer set it |

## 1. The guarantee and its boundary

Under supported use, a DuckDB setting does not silently change economics,
chronology, identity, membership, provenance, write eligibility, write
scope, stored values, recovery or the reading of retained evidence. Where
that cannot be kept, ledgr refuses before a wrong result is returned or a
durable effect is committed. A settings refusal never publishes FAILED and
never leaves effects in a caller's transaction. Wording, example selection
and presentation order of a refusal may vary.

**Supported:** shared instances and several connections; caller
transactions, staging and rollback; ordinary R evaluation, which includes
lazy arguments, method dispatch, condition handling, finalizers and
supported callbacks; a setting changed during an operation. No execution
mechanism is excluded.

**Outside the v0.3.0 guarantee:** application code that coordinates a
change and a restore of an instance-wide setting across ledgr's statements
to get past validation. Debugging, tracing and instrumentation that
interfere with execution.

**Why the boundary holds.** Every statement on a DuckDB instance in an R
process is issued from the one R thread. A setting can change during a
ledgr call only through code ledgr evaluates inside it. That code either
restores the setting before it returns, so no ledgr statement runs under
it, or leaves it changed, so the next check refuses before the effect. The
challenge ran both: a change and restore inside one lazy argument, and
inside one finalizer forced during the call, left the result unchanged; a
lazy argument that left a descending order in force reversed the list
today, which the return check refuses.

**Two residual limitations, recorded.**

1. *Transient interference.* A setting changed and restored between two
   checks, by two separate pieces of caller code at different points of one
   call. Reproduced so far only with trace hooks.
2. *The single-thread assumption.* A package that issued DuckDB statements
   against a shared instance from a background thread in the same process
   would reopen the transient case. None is known.

The question reopens if a material supported workflow is shown.

## 2. LDG-3459: connection-level protection

**Pin.** On each connection ledgr opens on a persistent store, before its
first format read: `SET SESSION default_order = 'ASC'`,
`SET SESSION default_null_order = 'NULLS_LAST'`,
`SET SESSION default_collation = ''`. All persistent opens pass through one
opener, on the normal and the joined branch; held, reopened and worker
connections come from it. The existing open-failure cleanup applies.

Three private connections do not use that opener: the schema reference
([`R/db-schema-validate.R:35`](../../../R/db-schema-validate.R#L35)), the CSV
reader ([`R/csv-utils.R:74`](../../../R/csv-utils.R#L74)) and the admission
connection ([`R/snapshot-native.R:8`](../../../R/snapshot-native.R#L8)).
Each is a fresh in-memory instance ledgr never hands out. No pin; one
witness that a peer's settings do not reach them.

**Check.** The three effective values are read inside the existing
store-gate statement ([`R/store-gate.R:141-143`](../../../R/store-gate.R#L141-L143))
and removed before its shape check. No statement is added on any path, the
warm verified owned path included, and no mark is needed: a pinned
connection passes. Accepted values, exactly:

| Setting | Accepted |
| --- | --- |
| `default_order` | `ASC` and `ASCENDING` |
| `default_null_order` | `NULLS_LAST` only, case-insensitively. `NULLS_LAST_ON_ASC_FIRST_ON_DESC` is refused: it puts nulls first under an explicit `DESC` |
| `default_collation` | The empty string. An explicit `binary` is refused; that refusal is harmless |

One public condition class, carrying the setting and the value found. It
comes after each entry's existing argument, connection, transaction and
format refusals. An aborted transaction keeps the DuckDB error where the
entry propagates it today.

**Checks before an effect.** These are the only new statements. None is on
the warm run path: they sit at the return of three read entries, in seal
and in recovery. On a pinned connection they pass.

| Entry | Checks beyond the gate |
| --- | --- |
| `ledgr_snapshot_create()` | None. Every create statement is byte-keyed or writes bound values, and the caller review saw create unchanged under a descending order and under `nocase` |
| `ledgr_snapshot_list()`, `ledgr_snapshot_info()`, `ledgr_validate_schema()` | One before every successful return, an empty list included |
| `ledgr_snapshot_seal()` | Before an already-SEALED return; before ledgr's commit; and before the separate FAILED-marker write. A settings refusal, or a failure a setting caused, leaves the marker unwritten. A genuine seal failure under admitted settings still writes it. Never a new refusal after a successful commit |
| `ledgr_state_reconstruct()` | The existing gate calls give the entry, post-binding and in-transaction checks. One more as the last statement inside the recovery transaction, before commit. Active and aborted caller transactions refuse first with `ledgr_invalid_con`, as today |

**Handover.** `ledgr_db_init()` keeps the pin through creation and
validation. Before returning it issues `RESET SESSION` for the three
settings. A plain `RESET` would reset the instance value and change the
peer's setting; the challenge showed it. A pin, validation or reset failure
closes ledgr's connection and leaves the peer alone. The returned
connection follows later instance settings and takes the check like any
supplied connection.

**Roaring.** Unchanged in full: added to the instance exclusions at store
open in both modes, other exclusions preserved, instance-wide and
disclosed, the open fails if it fails, retired only when the DuckDB floor
carries the fix. Handover resets the three session values and nothing else.

**Unchanged:** transaction ownership, catalogue identity, each entry's
argument evaluation and refusal order, ignored handle arguments, the
caller's settings. No derived connection.

## 3. LDG-3460: inventory, dispositions and controls

No SQL statement is edited. The [inventory](correctness_b_inventory.md)
lists every statement on the six entries and on `ledgr_db_init()` by
effect, with one disposition each:

| Disposition | Meaning |
| --- | --- |
| PIN | Runs on a pinned connection |
| CHECK | On a supplied connection: a setting in force is refused at the gate or before the effect |
| INVARIANT | Already byte-keyed with stated order |
| HASH | The rows read are bound by a hash checked afterwards |
| REKEY | R re-keys or re-sorts every consumer by bytes |
| EXAMPLE | Changes which examples a refusal shows, not whether it refuses |
| ISOLATED | A private in-memory instance |

**One row is new evidence.** The telemetry upsert,
`INSERT ... ON CONFLICT (run_id) DO UPDATE`
([`R/derived-state.R:126-132`](../../../R/derived-state.R#L126-L132)),
follows the collation. Under an instance collation of `nocase`, an upsert
of one run updated every case variant and inserted nothing; with the
session pin it inserted the one run. Disposition: PIN on owned connections,
CHECK on supplied ones. No rewrite.

**Controls.** Each shows an original defect caught by the connection-level
protection, and returning when that protection is removed:

| Control | Fixture | Caught by |
| --- | --- | --- |
| Case-distinct identity | Runs `Alpha` and `alpha` with distinct cash and marks; non-ASCII IDs; a surviving other-book sentinel for the status update, the equity delete and the telemetry upsert | Pin on owned connections; check on supplied ones |
| Cross-snapshot marks | Two snapshots whose IDs collate equal, with different closes | The same |
| Reversed order | A descending default: the pulse axis, the list order, ledger replay | The same |

Exact axes, positions, cash, equity, ledger, diagnostics, identities and
written row scope are compared.

## 4. The five other settings

| Setting | Disposition | Basis |
| --- | --- | --- |
| `integer_division` | No change | The two stored drawdown forms divide `DOUBLE` equity with `NULLIF`; the review's probe left them unchanged. The cut confirms no other `/` on integers |
| `ieee_floating_point_ops` | No change | The same two forms guard zero with `NULLIF` |
| `TimeZone` | No change | Timestamp parameters bind as zone-free `TIMESTAMP`. The challenge saw stored epochs, the time comparison and seal's ISO string cast unchanged under another zone |
| `preserve_insertion_order` | No production change. **Witness strengthened** | My survey used small fixtures, which cannot show a dependence: the challenge saw a filtered scan keep insertion order at 1,000 rows and lose it at 2,000,000. The cut runs the cold, recovery and worker reads on a fixture larger than one row group with more than one thread. A fourth pin line is available if a dependent consumer appears; none is proposed |
| `threads` | No change here | Order ties and parallel sums are the placement RFC's subject |

## 5. Verification the cut owes

On DuckDB 2.0.0 and 2.0.1, fresh processes, disposable stores, serial, with
the dependency library verified before each run. Each mechanism gets a
control that fails when it is removed.

1. **Pin:** the 17-surface comparison and the between-statement read, pin
   on and off; all three settings, with a nullable fixture for null order;
   first open, joined instance, held and reopened handles, workers,
   recovery, saved sweeps, walk-forward lookup.
2. **Check and precedence:** each entry under each mismatch gives the named
   class and value, including the refused null-order variant; with the
   check removed the assertions fail; earlier refusals keep precedence;
   create, metadata and appends staged together with caller and peer
   visibility before commit and after rollback; `USE`, temporary shadows,
   an attached in-memory catalogue.
3. **Checks before an effect:** ordinary lazy and classed inputs that leave
   a setting changed; each check removed in turn; both sealing
   transactions; no FAILED marker from a setting; the marker kept for a
   genuine failure.
4. **The controls of section 3.**
5. **Handover:** init succeeds under peer settings; the returned connection
   follows a second setting; **the peer's own values are read back
   unchanged after `ledgr_db_init()`**; with `RESET SESSION` replaced by a
   plain `RESET` the peer assertion fails; pin and reset failures clean up.
6. **Insertion order:** the large multi-threaded witness of section 4.

Already executed on the release build: the pin's surface and
between-statement controls on both versions, and the caller review's 56
observations, which reproduce on the 2.0.0 floor. The challenge's three
engine probes ran on 2.0.1 only; the cut repeats them on 2.0.0.

**Cost.** Before the exclusive campaign, a serial short-book comparison in
the existing harness, pin on against off: per-open delta on normal and
joined opens, opens by path, end-to-end delta. Confirm the gate statement
count is unchanged. No new gate.

## 6. Grouping, footprint, order

Two tickets, one workstream, qualified together. No format, identity or
signature change; one new condition class.

| Ticket | Content |
| --- | --- |
| LDG-3459 | Pin, check in the gate, checks before an effect, handover, the FAILED-marker guard, contract text |
| LDG-3460 | The inventory with dispositions and the controls of section 3 |

Estimated production change: about 50 to 70 lines in seven files, all in
LDG-3459.

| File | Change | Lines, about |
| --- | --- | ---: |
| `R/store-gate.R` | Pin; check inside the gate statement; the condition | 25 |
| `R/public-api.R` | Handover `RESET SESSION` and failure cleanup | 8 |
| `R/snapshots-seal.R` | SEALED return, pre-commit check, FAILED-marker guard | 10 |
| `R/snapshots-list.R`, `R/snapshots-info.R`, `R/db-schema-validate.R` | One return check each | 6 |
| `R/derived-state.R` | Pre-commit check in recovery | 2 |

Revision 2 was about 150 to 170 lines in about twenty files.

| Shared file | With | Order |
| --- | --- | --- |
| `R/derived-state.R` | WS123 | After WS123; one hunk |
| `R/store-gate.R`, `R/db-schema-validate.R` | WS126 | Before Cut 64; WS126 rebases |
| `R/diagnostic-decoder.R`, `R/availability-persistence.R`, `R/db-schema-current.R` | WS132, Cut 69, WS126 | No longer touched by Cut 70 |

Cut 70 lands before Cut 64's integrated qualification and before the
definitive campaign.

## 7. Dispositions of the focused Type 2 challenge

| Finding | Maintainer's disposition | In this revision |
| --- | --- | --- |
| 1 Statement edits protect a schedule outside the guarantee | Accepted | Edits withdrawn; boundary and two residuals in section 1; controls in section 3 |
| 2 The telemetry upsert follows the collation | Inventory and case-distinct controls; no rewrite | Section 3; inventory row updated |
| 3 `SESSION`-scoped statements in both directions | Accepted | Section 2; the peer read-back witness in section 5 |
| 4 The null-order check must accept only `NULLS_LAST` | Accepted | The accepted-values table in section 2 |
| 5 The insertion-order evidence could not fail | Strengthened witness; no production protection | Sections 4 and 5 |
| 6 Simplifications | Adopted where they keep the guarantee, refusal precedence and transaction semantics | Check in the gate; no rechecks on create; one return check for reads |

## 8. Found beside it, for separate routing

Out of this cut by the maintainer's decision.

| Finding | Evidence |
| --- | --- |
| Sealing a populated CREATED snapshot inside a caller's transaction fails at ledgr's `BEGIN` and leaves the caller's transaction aborted | The caller review, executed |
| `R/snapshots-seal.R:209` replaces every exit handler, including the hold release registered at line 77 for a snapshot handle | Read; consequence not established. The pre-commit check goes before the commit at line 208 and neither depends on nor changes that handler |
