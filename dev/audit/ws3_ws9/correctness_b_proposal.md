# Investigation B: bounded implementation proposal

Role: implementation proposal for the cut process, 2026-12-28. Proposed
numbering, from the release lead: Cut 70, WS133, LDG-3459 and LDG-3460.
**Nothing here is implemented or authorized for implementation.**

Direction, as the maintainer approved it after the
[independent review](correctness_b_caller_review.md): keep the caller's
connection; transaction-aware settings checks with rechecks; statement-level
protection where required; a session pin on connections ledgr opens;
initialization overrides reset before the connection is handed over.
Preserve the Roaring exception, transaction ownership, catalogue identity,
existing refusals and caller settings.

Evidence: [investigation B](correctness_b_shared_settings.md) (sections 7a
and 7b), the review's probe, and a statement-by-statement map of the SQL the
six caller-connection entries run. The map was made by a read-only agent;
the lines marked "read" below I checked myself, the rest the cut confirms.

## 1. The repair

| # | Piece | What | Ticket |
| --- | --- | --- | --- |
| 1 | **Pin** | Three `SET SESSION` statements (`default_order`, `default_null_order`, `default_collation`) on every connection ledgr opens, at the one opener, before the format gate reads anything. Worker processes use the same opener | LDG-3459 |
| 2 | **Handover** | `ledgr_db_init()` keeps the pin through creation and validation, then clears the three session values (`RESET SESSION`) before returning the connection. The connection then follows the instance again. Roaring is untouched | LDG-3459 |
| 3 | **Check** | On a supplied connection, at the one store gate and after the existing connection, transaction and format refusals: the effective values must be ascending, nulls last, binary collation. Otherwise a classed refusal naming the setting and the value found. A pinned connection is marked and skips the check, so the run path gains no statement | LDG-3459 |
| 4 | **Arguments first** | Each of the six entries forces every argument and reduces it to a plain value before its first statement. That moves the only caller code found inside these calls in front of the check | LDG-3459 |
| 5 | **Recheck** | By who owns the transaction: section 2 | LDG-3459 |
| 6 | **Statement protection** | Byte equality and explicit order on the statements of section 3, and only those | LDG-3460 |

Never done: a `SET` on a connection the caller supplied.

## 2. Recheck, by transaction owner

| Entry | Transaction | Check before | Recheck | On a mismatch |
| --- | --- | --- | --- | --- |
| `ledgr_snapshot_create()`, no caller transaction | ledgr's | First write | Before commit | Roll back, refuse. Nothing written |
| `ledgr_snapshot_create()` inside the caller's transaction | The caller's | First write | None. A later refusal cannot undo the caller's transaction; the review showed a refused create left visible | Refuse before writing. The publication statements are already invariant: byte-equal duplicate check, explicit values |
| `ledgr_snapshot_seal()` | ledgr's | Validation reads | Before commit | Roll back, refuse. Never through the path that writes the FAILED marker |
| `ledgr_snapshot_list()`, `ledgr_snapshot_info()`, `ledgr_validate_schema()` | None | First read | Before returning | Refuse, return nothing |
| `ledgr_state_reconstruct()` | ledgr's. An active or aborted caller transaction is refused first, as today | First read | Before commit | Roll back, refuse |

## 3. Statement protection: the whole list

Rule for inclusion: the statement runs on a supplied connection, and its
result reaches a written row, the scope of a write, or a value returned to
the caller.

| Statement | Where | Today | Checked |
| --- | --- | --- | --- |
| `UPDATE runs SET status … WHERE run_id = ?` | `R/derived-state.R:121` | Scope by default collation | read |
| `DELETE FROM equity_curve WHERE run_id = ?` | `R/derived-state.R:276`, `R/run-finalize.R:356` | Scope by default collation | read |
| Ledger replay, `WHERE run_id = ? ORDER BY event_seq` | `R/derived-state.R:151-158` | Collation and default direction | read |
| Stored equity, `WHERE run_id = ? ORDER BY ts_utc` | `R/run-finalize.R:188-196` | Same; decides whether repair rewrites | map |
| Run row, completion, features, provenance, metric context, by `run_id` | `R/snapshot-source.R:139`, `R/run-finalize.R:9`, `R/run-record.R:103`, `R/strategy-extract.R:11`, `R/metric-context.R:634` | Default collation | map |
| Two existence probes by `run_id` | `R/derived-state.R:102`, `:138` | Default collation | read |
| Bars by `snapshot_id` and instrument list, three reads; history start | `R/derived-state.R:286-296`, `:338-345`, `R/backtest-runner.R:771-794`, `:319-326` | Default collation; R places rows by key | map |
| Snapshot envelope, `WHERE snapshot_id = ?` | `R/snapshot-verification.R:87` | Default collation | read |
| Snapshot list order, `ORDER BY s.created_at_utc, s.snapshot_id` | `R/snapshots-list.R:102` | Returned as is | read |

About seventeen statements in nine files. Some also run on connections
ledgr owns, where the pin already covers them.

**Left alone, and why.**

| Statements | Why |
| --- | --- |
| Everything on connections ledgr opens | The pin. Executed: 28 differing observations become none; a peer's setting between two statements no longer changes a read (section 7b) |
| Seal's validation reads | Order picks which examples a refusal shows. Whether it refuses does not depend on it |
| Availability reads during seal | R re-keys or re-sorts every one |
| Comparisons with package constants (status, role, kind, reason) | The constants differ in more than case. The cut confirms each set |
| Schema catalogue queries | Compared with `identical()` against a private connection, so order matters. With piece 3 a non-default setting refuses first, with a class. A change during the call reorders one side and gives a refusal |
| Decoder validations during reconstruction of an incomplete run | Refusal only |

## 4. Who can change a setting during a call, and what is left

On a supplied connection, in one R process. A peer connection counts: its
plain `SET` reaches the supplied connection.

| Actor | Supported use? | After the repair |
| --- | --- | --- |
| A setting made before the call, by the caller or a peer | Yes | Refused at the gate, before any effect |
| A setting made between two calls | Yes | The next call refuses |
| Code in an argument: a lazy argument, or a classed vector with its own methods. Found: `snapshot_id` and `meta` in create, `snapshot_id` in seal and info, `status` in list are forced after the gate today. The review reversed a list result this way | Yes | Runs before the check (piece 4) |
| A strategy or other callback | - | None of the six entries calls one |
| A condition handler the caller wrapped around the call | Yes | No message or warning is signalled in these calls. After an error, what ledgr still runs is a rollback and, when sealing fails at the hash, the FAILED marker, whose row is found by byte equality |
| Code that runs inside the call without being passed to it: a finalizer at garbage collection, a trace hook or debugger, an event-loop callback during a driver call | **No.** Stated as outside supported use | A change that persists is caught by the recheck. A change made and undone in the gap cannot alter the statements of section 3. Elsewhere it can cause a refusal, or change which examples a refusal shows |

So, under supported use, no setting changes a value ledgr writes or returns
on a supplied connection. The one place the repair cannot turn a late
change into a refusal is create inside the caller's own transaction after
its first write; there the statements are invariant and the transaction is
the caller's to roll back.

**Other settings.** Five more were run against 17 public surfaces on both
DuckDB versions with no difference: `integer_division`,
`ieee_floating_point_ops`, `TimeZone`, `preserve_insertion_order`,
`threads`. Not pinned. The few SQL divisions are reviewed in the cut.

## 5. Cost

- Pin: three small statements per connection open. Measured so far only as
  "a trivial statement is about 0.7 ms, an open 50 to 70 ms". It lands on
  the short-book path and is measured there on the retained build.
- Check and recheck: one query each, on supplied connections only.
- Pinned connections skip the check by a mark set at the pin. The gate runs
  about 18 times in a warm durable run; none of those gains a statement.

## 6. Verification the cut owes

Independent, on DuckDB 2.0.0 and 2.0.1, on disposable stores.

Already done for the review's own witnesses: its probe, unchanged, rerun on
the release build `4bbd890d` gives its 56 recorded observations on DuckDB
2.0.1 and the same on the 2.0.0 floor, the recorded version aside
([tool](tools/rerun_caller_review.R)). The review ran the integration build
`a6fe82d0`.

- The 17 surfaces under 8 settings equal the unset baseline; the caller's
  settings read back unchanged; a peer's setting between two statements
  changes nothing. Control: without the pin, 28 differences and the 18-row
  read return.
- Each of the six entries under each of the three settings: classed refusal
  before any write, unchanged otherwise. Create, caller appends, seal.
  Active and aborted caller transactions. `USE` of another catalogue,
  temporary shadows, an attached in-memory catalogue.
- A lazy argument that changes a setting: refused. A change that persists
  to the end of the call: rolled back and refused; no FAILED marker.
- A change made and undone between two statements, forced by a hook: the
  statements of section 3 return and write the same values. Control: with
  their protection removed, the wrong-run delete and the reversed list
  return.
- `ledgr_db_init()`: validation succeeds under a peer's settings; the
  returned connection carries no session value and follows a later instance
  setting; failure closes the connection and leaves the peer alone; the
  caller's own compression exclusions survive beside Roaring.
- Economic values, not final equity alone: instruments, order, timestamps,
  equity, ledger rows, run and snapshot identity.

## 7. Found beside it

Not part of the repair unless the maintainer says so.

| Finding | Evidence | Proposal |
| --- | --- | --- |
| Sealing a CREATED snapshot inside a caller's transaction fails at ledgr's own `BEGIN` and leaves the caller's transaction aborted | The review, executed | Refuse before any statement with `ledgr_invalid_con`, as reconstruction does. A new public refusal: the maintainer's call |
| `ledgr_validate_schema()` under a descending default ends in an unclassed stop | Investigation B, executed | Piece 3 refuses earlier, with a class. Nothing more |
| `R/snapshots-seal.R:209` clears every exit handler with `on.exit(NULL, add = FALSE)`, including the hold release registered at line 77 when a snapshot handle is passed | Read, not executed. Consequence not established | For the release lead to route |

## 8. Grouping

| Ticket | Content | Files |
| --- | --- | --- |
| LDG-3459 | Pieces 1 to 5; contract text for persistence connections and the store gate; the witnesses of section 6 | The connection opener, `R/store-gate.R`, `R/public-api.R`, `R/snapshots-create.R`, `R/snapshots-seal.R`, `R/snapshots-list.R`, `R/snapshots-info.R`, `R/db-schema-validate.R` |
| LDG-3460 | Piece 6 and its control | `R/derived-state.R`, `R/run-finalize.R`, `R/snapshot-source.R`, `R/run-record.R`, `R/strategy-extract.R`, `R/metric-context.R`, `R/backtest-runner.R`, `R/snapshot-verification.R`, `R/snapshots-list.R` |

Overlap to schedule: `R/derived-state.R` is WS123's. LDG-3460 should land
after it. No dependency on investigation A, except one statement both want:
the instrument rank in `R/diagnostic-decoder.R`, proposed for WS132.

No format, identity or public signature changes. One new condition class.
Order: Cut 70 before Cut 64, so the format transition and every timing run
use the pinned product.

## 9. Is a bounded repair enough?

Yes, with the boundary of section 4 stated in the contract: code that
changes a setting on the caller's connection while a ledgr call is running,
without being passed to that call, is outside supported use. Without that
sentence the only complete answer is to protect every statement on the six
entries, including the validations; that is the indiscriminate rewrite the
direction rules out. If the maintainer does not want the boundary stated,
this needs to come back.
