# Correctness investigation B: settings on a shared DuckDB instance

Role: design investigation and implementation proposal, for maintainer
decision. Release-blocking by the maintainer's classification of 2026-12-29.
Owner: WS3/WS9 preparation agent. Separate from investigation A and from the
C3 placement decision. Status: 2026-12-29. **No production change is made or
authorized here.** Baseline: `release/v0.3.0` product at `4bbd890d`.

Evidence, all executed on the installed build, on DuckDB 2.0.1 and on the
2.0.0 floor ([pinned library](tools/install_duckdb_pin.R)):
[probe.R](../../spikes/shared_settings/probe.R) (mechanisms and public
surfaces), [scope.R](../../spikes/shared_settings/scope.R) (setting scope),
[inventory.R](../../spikes/shared_settings/inventory.R) (static count), and
their [observations](../../spikes/shared_settings/observations/). Also the
two independent C3 probes under `dev/spikes/persisted_data_placement/`.

## 1. What goes wrong

A caller holds its own connection to the database file ledgr uses. DuckDB
shares one instance per file inside a process. A plain `SET` on the caller's
connection applies to every connection of that instance, ledgr's included.

**Public surfaces.** Seventeen surfaces, eight settings, compared with the
same call under no setting. Identical on DuckDB 2.0.0 and 2.0.1.

| Caller setting | Surfaces that change (of 17) | What happens |
| --- | ---: | --- |
| `default_order = 'DESC'` | 14 | Default universe reversed. Equity, returns, ledger and fixed-universe decisions come back different. Fills, summary, run list numbers and run info refuse `ledgr_invalid_accounting_event`. A new run fails. |
| `default_collation = 'nocase'` | 14 | Default universe reordered. Every lookup of `Alpha` or `alpha` refuses `ledgr_run_not_found`. A new run and membership decisions refuse `ledgr_diagnostic_corrupt`. |
| `default_null_order`, `integer_division`, `ieee_floating_point_ops`, `TimeZone`, `preserve_insertion_order`, `threads` | 0 | Nothing observed on these surfaces. |

Unchanged under all eight: the reported snapshot hash, forced snapshot
verification, resolved members. The hash path states its own order and byte
comparison, and it holds.

After every reset the surfaces equal the baseline again. ledgr left each
caller setting as the caller set it.

**Between two statements.** The focused C3 review forced a peer's
`SET default_collation = 'nocase'` between the admission of run `Alpha` and
the equity read, on one connection inside one transaction. The read returned
18 rows labelled `Alpha`; nine were the separate book `alpha`. I reran it.
An entry check alone cannot prevent this.

**One exception in the other direction.** ledgr changes an instance setting
itself: every store open adds Roaring to `disabled_compression_methods` and
does not restore it. That is the contracted Cut 42 safeguard
([connections](../../../inst/design/contracts.md#contract-persistence-connections)).
It contradicts "never silently alter the caller's settings" as written.

## 2. Why

Most statements rely on defaults. A static, line-based count of `R/`
(a lead for sizing, not a per-statement verdict):

| Form | Lines | Files |
| --- | ---: | ---: |
| Identifier column compared with `=`, `IN` or `<>` on the default collation | 183 | 35 |
| `ORDER BY` with no direction on its line | 79 | 29 |
| `ORDER BY` on an identifier column on the default collation | 25 | 15 |
| `GROUP BY`, `PARTITION BY` or `DISTINCT` on an identifier column | 22 | 8 |
| Protected comparison or order (`encode()` or `COLLATE`) | 11 | 6 |

The diagnostic decoder alone holds 68 of the 183.

**Which forms are invariant** (scratch table, eight settings, both versions):

| Invariant under every setting tested | Not invariant |
| --- | --- |
| `ORDER BY encode(id) ASC NULLS LAST`; `ORDER BY id COLLATE "binary" ASC NULLS LAST` | `ORDER BY id`; `ORDER BY id ASC NULLS LAST` (collation still applies) |
| `ORDER BY ts ASC NULLS LAST` | `ORDER BY ts` (direction and null placement) |
| `encode(id) = encode(?)`; `id COLLATE "binary" = ?` | `id = ?`, `IN (...)`, range on text |
| Join, group and window order on `encode(id)` | Join, `GROUP BY`, `DISTINCT`, `PARTITION BY`, ordered aggregate on `id` |
| `epoch(ts)`, timestamp text | `/` on integers under `integer_division`; division by zero under `ieee_floating_point_ops = false` or `integer_division` |

The last row reached no surface in the probe. ledgr's SQL divides in few
places and guards zero with `NULLIF`. It stays on the list for review.

## 3. Mechanisms compared

| Mechanism | Effect | Size | Weakness |
| --- | --- | --- | --- |
| **S. Session pin on connections ledgr opens.** At the one opener, `SET SESSION default_order`, `default_null_order` and `default_collation` to the values the package's SQL assumes. | A session value overrides the instance value for that connection only. Verified: the peer's later plain or `GLOBAL` setting no longer reaches ledgr's connection, and the peer still sees its own setting. Covers every statement, present and future, and the between-statements case. | Three statements per connection open, in one place. | Does not apply to a connection the caller hands in: setting session values there would change the caller's connection. |
| **R. Refuse at the existing-connection check.** For a caller-supplied connection, read the effective values in the gate's existing query and refuse with a classed condition before any effect. | Explicit, early, no change to the caller. | One comparison in the one check the contract already requires. | A check at entry only. Within one call the caller's connection can change only through user code that ledgr itself invokes; recheck on return from a callback. |
| **T. Statement-level protection.** Rewrite order and comparison in each statement to the invariant forms. | Invariant by construction on any connection. | About 300 lines in 35 files, and a rule for every future statement. | Large diff on result and publication paths just before a freeze. `encode()` on a key can change a plan; each rewrite needs its own parity and cost check. |
| **X. Set and restore around each operation** on a caller's connection. | Works. | Small. | Alters the caller's settings, if briefly. Ruled out by the maintainer's direction. |

**Positive control for S.** Without changing installed code, a trace hook on
the package's opener applied the three session statements to every connection
ledgr opened. All 28 differing observations disappeared (`0 surface
observations differ`), on the same fixture that shows 28 without the hook.
[scope.R](../../spikes/shared_settings/scope.R) shows the scoping step by step
on both DuckDB versions.

## 4. Proposal (unnumbered)

Smallest reliable repair: **S for connections ledgr opens, R for connections
the caller supplies, and T only where it buys independent protection.**

| Piece | Change | Where | Witness |
| --- | --- | --- | --- |
| Q1. Session pin | Three `SET SESSION` statements when ledgr opens a connection, before the format gate reads anything. | The one opener behind `ledgr_store_open()` and the private admission connection | The probe's 17 surfaces under 8 settings equal the unset baseline on both DuckDB versions; the caller's settings read back unchanged; the between-statements case returns nine rows. Control: remove the pin, 28 differences return. |
| Q2. Caller-supplied connections | The existing-connection check compares the effective values and refuses, naming the setting. Recheck after a strategy callback on such a connection. | The one existing-connection check | Each low-level entry that takes a connection refuses under each of the two settings, before any write, and proceeds unchanged otherwise. |
| Q3. Statement-level protection, short list | Byte equality on run, session and sweep identity lookups; explicit `ASC NULLS LAST` on the time order of equity and returns. These are where a missing pin would return another book's rows or reorder a financial series. | A few statements in `backtest-handle.R`, `backtest-results.R`, `run-store.R`, `snapshot-source.R` | The same control with the pin removed: these surfaces still hold. |
| Q4. The Roaring setting | A recorded disposition, not code: see decision 2. | Contract text | - |

Not proposed: a rewrite of every statement, a lint, a new gate, or excluding
shared instances.

**Interaction with investigation A.** The pin makes the decoder's SQL order
byte order regardless of the caller. It does nothing for the R side, where
the locale order lives. A's tie refusal and A's axis binding are still
needed. Conversely, A's stored commitment would turn a setting-induced wrong
axis into a refusal even where a pin is missing.

**Interaction with proof reuse.** The decoder's validation cache compares
store state and omits settings. Under a pin the settings cannot vary on that
connection, so the cache key needs no change. Without a pin it would.

## 5. Cost

A session `SET` is a small statement; a trivial query measures about 0.7 ms
on this host and a connection open about 50 to 70 ms. Three statements per
open are expected to add a few milliseconds to each public call that opens a
connection. That lands on the short-run path, so measure it in the short-book
profile on the retained build. Correctness does not wait for the number.

## 6. Verification plan

On DuckDB 2.0.0 and the current release, with independent connections to one
disposable database:

- settings made before ledgr opens anything, after objects are open, between
  successive reads, before execution, before reopening, before recovery and
  before publication;
- owned connections and caller-supplied ones;
- exact comparison of instrument order, timestamp order, equity, returns,
  drawdown, candidate order, selected identities, run and session lookup,
  diagnostics, refusal classes and their order, stored rows and side effects;
- case-distinct IDs (`Alpha`, `alpha`), a non-ASCII ID, a non-default order;
- caller settings read back unchanged after every call;
- the forced between-statements schedule;
- the control without the protection.

The probe covers the first read-side half of this list today and is the
"before" record. Not yet covered: settings applied before the very first
open, recovery, publication under a setting made mid-run by a strategy
callback, saved sweeps and walk-forward session lookups.

## 7. Risk-based inventory

| Class | Examples | Under the proposal |
| --- | --- | --- |
| Already invariant | Snapshot hashing and verification; fact reads for the provider; corporate-action posting order | No change |
| Needs explicit order or equality even with a pin (Q3) | Run, session and sweep lookup by ID; equity and returns time order | Rewritten to the invariant form |
| Needs independent evidence | The decoder's axis rank and hold regeneration | Investigation A |
| Refusal | Any ledgr entry on a caller-supplied connection whose effective settings differ | Q2 |
| Incidental order with no public consequence | Reads that R places by key match (bar hydration, marks, tags, provenance, counts) | No change; covered by the pin anyway |
| For review, no failure observed | Division in the SQL drawdown forms under `integer_division` | Check in the cut |

## 7a. Caller-supplied connections: the between-statement risk *(added 2026-12-29)*

The maintainer supports the session pin as the preferred candidate and asked
whether, on a connection the caller hands in, a check at entry and after
callbacks is enough. Probe: [caller.R](../../spikes/shared_settings/caller.R),
on DuckDB 2.0.1 and 2.0.0, identical.

**Which entries take the caller's connection.** Six exported functions:
`ledgr_snapshot_create()`, `ledgr_snapshot_seal()`, `ledgr_snapshot_list()`,
`ledgr_snapshot_info()`, `ledgr_validate_schema()` and
`ledgr_state_reconstruct()`. `ledgr_db_init()` returns a connection it opened.
Runs, sweeps, walk-forward and result reads never take one.

**Today, with the setting made before the call.**

| Entry on the caller's connection | `default_order = 'DESC'` | `default_collation = 'nocase'` |
| --- | --- | --- |
| `ledgr_snapshot_info(con, id)` | unchanged | unchanged |
| `ledgr_snapshot_create(con)` | unchanged | unchanged |
| `ledgr_validate_schema(con)` | refuses, unclassed error | unchanged |
| `ledgr_state_reconstruct(id, con)` | refuses `ledgr_invalid_accounting_event` | refuses `ledgr_invalid_args` |

No silently different answer was observed on these entries; the failures are
refusals, one of them without a class. `ledgr_snapshot_list()` was called but
the probe's own snapshot creation changes its result, so it is not judged.
`ledgr_snapshot_seal()` was not exercised here. The caller's settings read
back unchanged after every call.

**Who can run between two of ledgr's statements on that connection.** One R
process, one thread. DuckDB allows one writing process per file, so the peer
is always in the same process. Between two statements only this can run:

| Actor | On these six entries |
| --- | --- |
| A strategy callback | None of the six invokes one. |
| A calling handler the caller wrapped around the call | Runs only when ledgr signals a condition mid-call. The probe counted zero messages and warnings in all six. |
| A finalizer run by the garbage collector | Possible at any allocation. Contrived, and it is the caller's own code. |
| A debugger or a trace hook | Possible. This is how the focused review forced its schedule. |
| Event-loop callbacks during a sleep | The only sleep is in the retry of ledgr's own opener, which a caller-supplied connection does not use. |

**So what is enough.**

| Option | Closes | Leaves open |
| --- | --- | --- |
| C1. Check the effective settings at entry | The ordinary case: a setting made before the call. Classed refusal, no effect. | Any change during the call. |
| C2. C1, and check again immediately before each effect (a commit, a returned result) | A change that persists to the end of the call, by any actor. | A setting made and reset inside the gap. That needs in-process code written to do it, which could as well edit the store. |
| C3. Run on a second connection derived from the caller's and pinned | Everything about settings. Verified: the derived connection can be opened from the caller's, a session pin on it holds against the caller's settings, the caller's settings and connection are untouched. | The derived connection does not see the caller's temporary objects (the store-gate contract already says ledgr works "independently of the caller's current catalogue and temporary relations") or a table created in the caller's open transaction. An active caller transaction would have to refuse, as reconstruction already does. |

**Assessment.** Entry and callback checks (C1) are not sufficient by
themselves in principle, and sufficient in practice for every actor ledgr
controls, because on these entries there is no callback and no signalled
condition. C2 makes the residual explicit and small. C3 removes it, at the
price of one behavioural rule to state (an active caller transaction
refuses) and of verifying `create` followed by caller appends followed by
`seal` on the derived connection. Recommendation: **C3 if that sequence
verifies, otherwise C2.** Neither changes a caller setting.

One further question for review: `ledgr_db_init()` hands the caller a
connection ledgr opened. Pinning it at open would give that connection
stated defaults; it would also be a setting on a connection the caller now
owns. Left open deliberately.

## 7b. Connections ledgr opens: the between-statement case *(added 2026-12-28)*

The release lead asked for the evidence that the pin closes this case on
connections ledgr owns. Probe: [between.R](../../spikes/shared_settings/between.R),
release build `4bbd890d`, DuckDB 2.0.1 and 2.0.0, identical.

Two runs differ in the case of their ID (`Alpha`, `alpha`) and in cash. The
equity of `Alpha` is read through its live handle, so on ledgr's own
connection. A hook makes a second connection execute `SET` after the public
call is admitted and before its `SELECT`.

| Peer's statement, between ledgr's two | As installed | With the session pin |
| --- | --- | --- |
| `SET default_collation = 'nocase'` | 18 rows labelled `Alpha`, nine of them the other book's | 9 rows, equal to the control |
| The next call, setting still in force | refuses, `ledgr_run_not_found` | 9 rows, equal |
| `SET default_order = 'DESC'` | 9 rows, not equal to the control | 9 rows, equal |
| The next call, setting still in force | 9 rows, not equal to the control | 9 rows, equal |
| `SET default_null_order = 'NULLS_FIRST'` | equal | equal |
| The peer's own setting, read back | its own value | its own value |

Why the pin closes it: a session value on a connection wins over the instance
value for that connection, whenever the instance value is set. A peer can
change the instance value at any moment; it cannot reach another connection's
session. Only a statement on ledgr's own connection could undo the pin, and
no caller or strategy holds that connection. That is the difference from
section 7a, where the caller does.

So the first row above is new evidence for the defect, not only for the
repair: the wrong-book read does not need a caller-supplied connection.

**Status of the decisions below (2026-12-28).** The focused Type 2 review
ran ([review](correctness_b_caller_review.md), REVISE): a derived connection
breaks transactional snapshot staging. The maintainer accepted it and
withdrew the derived-connection preference. Section 7a's recommendation of
option C3 is therefore superseded. The bounded repair on the accepted
direction is in the [implementation proposal](correctness_b_proposal.md).
Nothing here is implemented.

## 8. Decisions for the maintainer

1. **Mechanism.** Accept the session pin as the primary repair, with refusal
   for caller-supplied connections and a short list of statement rewrites?
   The alternative is statement-level protection everywhere.
2. **The Roaring setting.** ledgr adds Roaring to the instance's disabled
   compression methods on every open and leaves it. Name this as the one
   explicit, contracted exception to "never alter a caller's settings", tied
   to its existing retirement trigger (recommended, and the focused review's
   preference), or require it replaced before the freeze?
3. **Scope of Q3.** Keep the short list, or widen it to every lookup by
   identifier?
4. **Caller-supplied connections.** Refuse on any differing value
   (recommended), or only on the two shown to matter?
5. **Route.** A direct reviewed cut on these decisions, or a short RFC first?
   The contract groups touched are persistence connections and the store gate.
