# Investigation B: bounded implementation proposal, revision 2

Role: implementation proposal for the cut process, 2026-12-29. Numbering as
the maintainer retained it: Cut 70, WS133, LDG-3459 and LDG-3460.
**Nothing here is registered, implemented or authorized for implementation.**

Revision 2 replaces revision 1 (`4294b979`). It follows the independent
coverage review (NEEDS_TYPE_2) and the maintainer's Cut 70 boundary decision
of 2026-12-29, both on `plan/release-v0.3.0` under `dev/release/v0.3.0/`.
What changed:

| Revision 1 | Revision 2 |
| --- | --- |
| Declared code that runs inside a call without being passed to it as unsupported | Withdrawn. Shared instances, lazy arguments, dispatch, handlers, callbacks and finalizers are supported, and so is a setting changed during an operation. Only deliberate interference and mechanisms with no shown exposure are residual |
| Forced every argument before the first statement | Withdrawn. Each entry evaluates only what it consumes, in its existing order, and rechecks after caller code has run |
| A list of about seventeen statements | A [full inventory by effect](correctness_b_inventory.md), with the gaps the review named |
| "Refusal only" was enough for validations | Not where a validation authorizes a write. Those are protected or shown to fail closed |

The inventory is the companion file. This file is the repair.

## 1. The guarantee

Under supported use, a DuckDB setting does not silently change economics,
chronology, identity, membership, provenance, write eligibility, write
scope, stored values, recovery or the reading of retained evidence. Where
that cannot be kept, ledgr refuses before a wrong result is returned or a
durable effect is committed. A settings refusal never publishes FAILED and
never leaves effects in a caller's transaction. Wording, example selection
and presentation order of a refusal may vary.

Three mechanisms deliver it. Each covers a group once.

| Group | Mechanism | Covers |
| --- | --- | --- |
| Connections ledgr opens on the persistent store | **Pin** | Every statement on them, for the three defaults |
| The six entries on a supplied connection | **Check and recheck** at the store boundary | Any setting in force at a check |
| The same six entries | **Explicit SQL** on the material statements | A setting that changes and changes back between two checks |

## 2. LDG-3459: connection-level protection

**Pin.**

- `SET SESSION default_order = 'ASC'`, `default_null_order = 'NULLS_LAST'`,
  `default_collation = ''` on each connection ledgr opens on a persistent
  store, before its first format read: normal and joined opens, held and
  reopened handles, workers. The existing open-failure cleanup applies.
- The connection is marked as pinned only after all three succeed. A marked
  connection skips the settings check, so the warm, verified owned path
  gains no statement.
- Three private connections do not go through that opener: the schema
  reference ([`R/db-schema-validate.R:35`](../../../R/db-schema-validate.R#L35)),
  the CSV scratch reader ([`R/csv-utils.R:74`](../../../R/csv-utils.R#L74))
  and the admission connection ([`R/snapshot-native.R:8`](../../../R/snapshot-native.R#L8)).
  Each is a fresh in-memory instance that ledgr never hands out; no peer
  can set anything on it. Read. No pin; one witness that a peer's settings
  do not reach them.

**Handover.** `ledgr_db_init()` keeps the pin through creation and
validation. Before returning, it resets the three session values and clears
the mark. A pin, validation or reset failure closes ledgr's connection and
leaves the peer alone. The returned connection follows later instance
settings, and passing it to any of the six entries takes the caller check.

**Roaring.** Unchanged in full: added to the instance exclusions at store
open in both modes, other exclusions preserved, instance-wide and
disclosed, the open fails if it fails, retired only when the DuckDB floor
carries the fix. Handover resets the three session values and nothing else.

**Check.** On an unmarked connection, at the existing store boundary and
after each entry's existing argument, connection, transaction and format
refusals: read the three effective values together and require ascending,
nulls last, binary collation. Equivalent readbacks (`ASC` and `ASCENDING`,
the empty default collation) are accepted. One public condition class,
carrying the setting and the value found. An aborted transaction keeps the
DuckDB error where the entry propagates it today.

**Recheck**, where caller code can have run or a transaction is ledgr's:

| Entry | Checks |
| --- | --- |
| `ledgr_snapshot_create()`, idle | Before publication; again inside ledgr's transaction after envelope and parameters, before commit. A late refusal rolls back and leaves nothing |
| `ledgr_snapshot_create()` in the caller's transaction | Immediately before publication. No later refusal: the rows are the caller's. Duplicate detection stays byte-keyed and the writes explicit, as today |
| `ledgr_snapshot_list()`, `ledgr_snapshot_info()`, `ledgr_validate_schema()` | Before the first dependent read, after the arguments the route consumes are evaluated; again before every successful return, an empty list included. They read the caller's transactional view |
| `ledgr_snapshot_seal()` | Before the validation reads; before publication if work intervened; inside ledgr's transaction before commit; and before the separate FAILED-marker write and its commit. An already-SEALED early return is checked like a read. A settings refusal or a failure a setting caused leaves the marker unwritten; a genuine seal failure under admitted settings still writes it. Never a new refusal after a successful commit |
| `ledgr_state_reconstruct()` | Before the preliminary lookup and source binding; inside ledgr's transaction before dependent reads if binding intervened; after repair or publication, before commit. Active and aborted caller transactions refuse first with `ledgr_invalid_con`, as today |

Unchanged: transaction ownership, catalogue identity, each entry's argument
evaluation and refusal order, ignored handle arguments, the caller's
settings. No derived connection.

## 3. LDG-3460: statement-level protection

Full rows are in the [inventory](correctness_b_inventory.md). Explicit SQL
(byte equality, stated direction and null placement) goes on the statements
of a supplied-connection route whose result reaches an identity lookup, a
write's scope, a stored or returned economic or evidence value, or the
admission of a write. About thirty statements in twelve files:

| Group | Statements | Why a check is not enough |
| --- | --- | --- |
| Run identity in reconstruction | Run row, completion, features, metric context, two existence probes; the status `UPDATE`; both equity `DELETE`s; both sides of the provenance join | A case-variant run's rows can be read, deleted or updated |
| Chronology | Ledger replay order; stored equity order; the dense pulse axis | The pulse axis forms the clock. The review reversed it |
| Cross-snapshot bars | Marks, close map, pulse axis and history start, by `snapshot_id` | R places rows by instrument and pulse only. The review contaminated marks with another snapshot's closes |
| Snapshot identity and returned evidence | The verification envelope; the list's order and tie-break; info's quarantine reason | A sealed hash, a list order or a count returned to the caller |
| Catalogue and relation discovery | The availability relation lookup at seal; the four schema-catalogue reads and the init signature; the hash path's catalogue selectors | A collation can match another catalogue or relation. The review got a false refusal from an accent-distinct catalogue |

**Covered without editing statements:**

| Group | Guarantee | Evidence the cut owes |
| --- | --- | --- |
| Everything on pinned connections | The pin | The 17 surfaces under 8 settings and the between-statement read, pin on and off |
| Create's lookup and writes; the rule-6 hash; declared-session reads | Already byte-keyed with stated order | Kept in the inventory; one active-transaction witness over both tables |
| Metadata and parameter payloads | Bound by a content hash and a binding hash after the read | A case-variant role or kind row refuses |
| Seal's validation examples | The refusal class rests on an explicitly ordered discriminator; the rest picks examples | Value domain shown; wording may vary |
| Availability fact reads at seal | The snapshot is selected by bytes; R re-keys or re-sorts every consumer | Each consumer traced in the inventory |
| The decoder's validation during reconstruction of an incomplete run | Runs inside ledgr's transaction between two settings checks; a mismatch at either rolls back before repair or publication | See section 4. Its axis statement becomes byte-exact in WS132 |

No blanket rewrite: the roughly 180 identifier comparisons and 80
unqualified orders elsewhere run on pinned connections.

## 4. What is left, and how it is classed

A setting can be in force at a check, or change and change back between
two checks.

| Schedule | On a supplied connection |
| --- | --- |
| In force at entry, at a recheck or at return | Refused before the effect, or rolled back |
| Changes and changes back between two checks, around a statement of section 3 | No effect: the statement does not depend on it |
| Changes and changes back between two checks, around another statement | The remaining statements are validations and example lists. Possible outcomes: a refusal, different examples, or, for the decoder validations that admit a repair, a pass that should have been a refusal |

The last cell is the residual. It needs a setting to flip and flip back
between two specific statements of one `ledgr_state_reconstruct()` call on
an incomplete run, and stored evidence that is wrong in a way only that
setting hides. Reconstruction evaluates its two arguments before any
statement, calls no callback and signals no condition; what remains is a
finalizer or similar that sets and then restores a setting during the
call. No such exposure has been shown. It is recorded as a residual for
the focused Type 2 challenge to test, not excluded from supported use. If
the challenge shows exposure, the smallest correction is byte-exact form
for the decoder's validation statements, most of which WS132 writes anyway.

**The five other settings.**

| Setting | Disposition | Basis |
| --- | --- | --- |
| `integer_division` | No change | The two stored drawdown forms divide `DOUBLE` equity with `NULLIF`; the review's probe left them at 0.5 and NA. The cut confirms no other `/` on integers |
| `ieee_floating_point_ops` | No change | The same two forms guard zero with `NULLIF` |
| `TimeZone` | No change | Timestamps are zone-free `TIMESTAMP`; the cut confirms no zone-dependent conversion at the DBI boundary |
| `preserve_insertion_order` | No change | Consumers that need order state it or place rows by key; the cut shows this for cold, recovery and worker paths |
| `threads` | No change here | Order ties and parallel sums are the placement RFC's subject, routed there |

All five: no difference on the 17 surfaces, both DuckDB versions. That
covers the cases run, not every path.

## 5. Verification the cut owes

On DuckDB 2.0.0 and 2.0.1, fresh processes, disposable stores, serial, with
the dependency library verified before each run. The review's section 6 is
adopted as the plan; in short, each mechanism gets a control that fails
when it is removed:

1. **Pin:** the surface comparison and the between-statement read, pin on
   and off; all three settings, with a nullable fixture for null order;
   first open, joined instance, held and reopened handles, workers,
   recovery, saved sweeps, walk-forward lookup.
2. **Check and precedence:** each entry under each mismatch gives the named
   class and value; with the gate removed the assertions fail; earlier
   refusals keep precedence; create, metadata and appends staged together
   with caller and peer visibility before commit and after rollback; `USE`,
   temporary shadows, an attached in-memory catalogue, an accent-distinct
   decoy.
3. **Rechecks:** ordinary lazy and classed inputs; an injected change after
   the last pre-effect check; each recheck removed in turn; both sealing
   transactions; no FAILED marker from a setting; the marker kept for a
   genuine failure.
4. **Statements:** settings changed and restored around the statement with
   entry and exit equal; each protection removed alone. `Alpha` and `alpha`
   with distinct cash and marks; non-ASCII IDs; a surviving other-book
   sentinel for the `UPDATE` and `DELETE`; reversed pulse and list order;
   contaminated marks; the provenance join; stopped evidence that cannot
   authorize another run's repair. Exact axes, positions, cash, equity,
   ledger, diagnostics, identities and written row scope.
5. **Handover:** init succeeds under peer settings; the returned connection
   reads as a fresh peer and follows a second setting; with the reset
   disabled the assertions fail; pin and reset failures clean up.

Already executed on the release build: the pin's surface and
between-statement controls (both versions), and the caller review's 56
observations, which reproduce on the 2.0.0 floor.

**Cost.** Before the exclusive campaign, a serial short-book comparison in
the existing harness, pin on against off: per-open delta on normal and
joined opens, opens by path, end-to-end delta. Confirm the warm owned gate
gains no statement. No new gate.

## 6. Grouping, footprint, order

| Ticket | Content | Estimated production change |
| --- | --- | --- |
| LDG-3459 | Pin and mark, handover, check, rechecks, the FAILED-marker guard, contract text | About 90 lines in eight files: the opener, `R/store-gate.R`, `R/public-api.R`, `R/snapshots-create.R`, `R/snapshots-seal.R`, `R/snapshots-list.R`, `R/snapshots-info.R`, `R/db-schema-validate.R` |
| LDG-3460 | The statements of section 3 and their controls | About 60 to 80 lines in twelve files; most are one-line predicate or order changes |

One workstream, qualified together. No format, identity or signature
change; one new condition class.

| Shared file | With | Order |
| --- | --- | --- |
| `R/derived-state.R`, `R/run-store.R` | WS123 | After WS123 |
| `R/store-gate.R`, `R/db-schema-current.R`, `R/db-schema-validate.R` | WS126 | Before Cut 64; WS126 rebases |
| `R/diagnostic-decoder.R` | WS132 | Cut 70 does not edit it. The instrument rank and the axis statement are WS132's |
| `R/backtest-results.R`, `R/promotion-context.R` | WS127, Cut 67 | Not edited here: owned paths under the pin. Their witnesses rerun under it |

Cut 70 lands before Cut 64's integrated qualification and before the
definitive campaign.

## 7. Found beside it, for separate routing

Out of this cut by the maintainer's decision.

| Finding | Evidence |
| --- | --- |
| Sealing a populated CREATED snapshot inside a caller's transaction fails at ledgr's `BEGIN` and leaves the caller's transaction aborted | The caller review, executed |
| `R/snapshots-seal.R:209` replaces every exit handler, including the hold release registered at line 77 for a snapshot handle | Read; consequence not established |
