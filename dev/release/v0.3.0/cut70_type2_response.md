# Cut 70: focused Type 2 challenge, response

- **Mode:** Type 2, a focused challenge of supported use and the correctness boundary
- **Reviewer:** clean-context Claude (Opus 5.5), independent of the proposal author
- **Date:** 2026-12-29
- **Verdict: REVISE_SEED**

**Subject.** I reviewed the revised Cut 70 proposal and inventory at
`b893de12` on `audit/ws3-ws9-v0.3.0`. Those files are unchanged at that
branch's current tip, `68a14ad8`. I read them against the maintainer's
Cut 70 boundary decision, investigation B, the caller-connection Type 2
response, the coverage review and the integration source at `b5f06b03`.

**Probes.** I ran three small serial probes on the designated installation
(ledgr 0.3.0 with internal debug on, DuckDB 2.0.1). The scripts and their
outputs are in `dev/release/v0.3.0/cut70_type2_evidence/`. I did not use
the DuckDB 2.0.0 pin, because no conclusion below depends on 2.0.0.

## 1. Independent conclusion

The connection-level repair (LDG-3459) meets the maintainer's guarantee
once two parts of its specification are tightened (findings 3 and 4). The
statement-level repair (LDG-3460) goes beyond the guarantee. It protects
against a schedule that supported use cannot produce. The proposal already
applies this reasoning to the decoder, but not to the other statements.

**Why supported use cannot produce the transient schedule.** Every SQL
statement on a DuckDB instance in an R process is issued from the one R
thread. Another process cannot share the instance. A setting can change
while a ledgr call is running only if code that ledgr evaluates
synchronously inside the call changes it. That code is a lazy argument, a
method dispatched on a caller's object, a calling handler or a finalizer.
Such code ends in one of two ways:

- **It restores the setting before it returns.** Then no ledgr statement
  runs while the setting is changed. Executed: a change and restore inside
  one lazy argument, and inside one finalizer forced by `gc()` during the
  call, left `ledgr_snapshot_list()` unchanged. The finalizer did run
  (`reach_probe.out` rows 2 and 3).
- **It leaves the setting changed.** Then the change is still in force at
  the next check. If a check sits immediately before each effect (a
  commit, a caller-transaction write, the FAILED marker, a returned
  result), the change is refused before the effect. Executed: a lazy
  `status` argument that leaves `DESC` in force reverses the list today
  (row 4). The proposal's return recheck catches this case.

**The remaining case.** For a ledgr statement to see a changed setting and
then pass the next check, the setting must change and change back between
two checks. That needs two separate pieces of caller code, run at
different points in one ledgr call, coordinating to set and then restore
an instance-wide setting. No ordinary application does that. Only trace
hooks have produced it so far.

**Arguments are evaluated early.** All six entries evaluate their lazy
arguments before the first statement that depends on a setting:

| Entry | Where its arguments are evaluated |
| --- | --- |
| `ledgr_snapshot_create()` | `R/snapshots-create.R:45-57` |
| `ledgr_snapshot_seal()` | `R/snapshots-seal.R:73-86` |
| `ledgr_snapshot_list()` | `R/snapshots-list.R:28-69` |
| `ledgr_snapshot_info()` | `R/snapshots-info.R:58-108` |
| `ledgr_validate_schema()` | `R/db-schema-validate.R:15` |
| `ledgr_state_reconstruct()` | `R/public-api.R:202-219` |

None of the six runs a callback, and on these paths ledgr signals no
condition in normal use. The schedule is therefore deliberate
interference, or a hypothetical mechanism with no shown exposure. Both
fall outside section 1 of the decision.

The proposal's own section 4 reaches the same view for the decoder.
However, most LDG-3460 statements are on that same reconstruction path:
run identity, the `UPDATE` and `DELETE`, ledger and equity order, the
pulse axis, marks and provenance. The proposal's justification for the
decoder residual therefore covers them too.

The proposal names "a finalizer that sets and then restores a setting
during the call" as the residual mechanism. A single finalizer cannot
produce the schedule (row 3).

**What remains necessary:**

- the owned-connection pin;
- the caller check at the store boundary;
- a check before each effect;
- the handover reset;
- the FAILED-marker guard;
- the unchanged Roaring exception.

## 2. Material findings

### Finding 1: LDG-3460's statement edits protect a schedule outside the guarantee

- **Workflow.** All six caller-connection entries, mainly
  `ledgr_state_reconstruct()`, plus list order, info's quarantine count,
  seal's envelope and relation discovery, and the schema catalogue reads.
- **Observable consequence if the edits are omitted.** None under
  supported use. A setting in force at a check is refused, and a
  single-invocation change either has no effect or persists to the next
  check (section 1).
- **Guarantee at stake.** Section 2 of the decision, as limited by section
  1. Section 5 rules out blanket rewriting, and section 3 allows
  dispositions by connection-level guarantees.
- **Smallest sufficient response.**
  - Withdraw the roughly 30 statement edits in twelve files.
  - Keep LDG-3460 as the inventory, with each row disposed as PIN, CHECK,
    INVARIANT, HASH, REKEY, EXAMPLE or ISOLATED.
  - Keep its case-distinct, cross-snapshot and reversed-axis fixtures, as
    controls showing that the pin (on owned connections) and the check (on
    supplied connections) catch the original defects, each with its
    protection removed.
  - Drop the per-statement change-and-restore controls in proposal
    section 5, item 4.
  - Record the set-and-restore schedule across statements as a residual in
    one sentence.
- **Evidence class.** The schedule is injected interference: it has been
  reproduced only with trace hooks. The single-invocation behaviour is
  demonstrated (`reach_probe.out`).
- **Decision returned to the maintainer.** Confirm that application code
  coordinating a change and a restore across ledgr's statements falls
  under "deliberately modifying connection settings". If the maintainer
  instead treats that schedule as supported, the bounded repair is not
  sufficient (finding 2), and the correction stops being bounded.

### Finding 2: if LDG-3460 is kept, its inventory is incomplete in a way a predicate edit cannot fix

- **Workflow.** Reconstruction that finishes publication:
  `ledgr_publish_status()`, telemetry upsert, `R/derived-state.R:126-132`.
  The decoder's write-admission statements are also affected.
- **Observable consequence.** Under an instance collation of `nocase`,
  `INSERT ... ON CONFLICT (run_id) DO UPDATE` for one run updated every
  case variant and inserted nothing. Starting from rows `Alpha` and
  `alpha`, an upsert of `ALPHA` set both to `INCOMPLETE`. With a session
  pin, the same statement inserted `ALPHA` and left the others untouched
  (`engine_probe2.out`). The inventory left this row as "not known". It is
  now known: the conflict target follows the collation.
- **Guarantee at stake.** Write scope and stored values of other runs.
- **Smallest sufficient response.**
  - Under finding 1's disposition: none. Record the row as PIN on owned
    connections and CHECK on a supplied connection, citing this evidence.
  - Only if finding 1 is rejected: the upsert needs a rewrite (an update
    by bytes, then an insert if absent), because `ON CONFLICT` cannot take
    a byte-exact target. The decoder's validation statements would also
    need protection; investigation B counts 68 identifier comparisons in
    the decoder.
- **Evidence class.** Demonstrated at engine level. On the supported route
  it is covered by the gate check and the pin. Otherwise it is reachable
  only by injected interference.

### Finding 3: the pin and handover statements must be `SESSION`-scoped in both directions

- **Workflow.** `ledgr_db_init()` handover (`R/public-api.R:118-136`) on a
  shared instance, and every owned open.
- **Observable consequence.** On a connection with a session pin, a plain
  `RESET default_order` reset the instance value: the peer's `DESC` became
  `ASCENDING`. It left the session pin in force, so the returned connection
  would not follow later instance settings. `RESET SESSION default_order`
  restored the instance value on that connection and left the peer alone
  (`engine_probe.out`, P1). A plain `SET` on ledgr's connection is likewise
  instance-wide (investigation B, section 1).
- **Guarantee at stake.** Two requirements of section 3 of the decision:
  preserve caller settings, and reset initialization overrides before
  handover.
- **Smallest sufficient response.**
  - The proposal should name the statement forms: `SET SESSION` for the
    pin and `RESET SESSION` for the handover.
  - The handover witness must also read back the peer's own value after
    `ledgr_db_init()`, and not only the returned connection. The planned
    witness ("reads as a fresh peer and follows a second setting") would
    accept `ASC` against `ASCENDING` under the proposed normalization.
- **Evidence class.** Demonstrated engine behaviour. As an implementation
  defect it is plausible but not yet present: the proposal says "session
  values" without naming the statements.

### Finding 4: the null-order check must accept only `NULLS_LAST`

- **Workflow.** The caller check on all six entries.
- **Observable consequence.** `NULLS_LAST_ON_ASC_FIRST_ON_DESC` reads as
  nulls-last for ascending orders. It places nulls first in every explicit
  `DESC` order: `ORDER BY v DESC` gave `b,c,a` against `c,a,b`
  (`engine_probe.out`, P2). Caller routes contain an explicit `DESC`
  discriminator (`R/snapshots-seal.R:359`).
- **Guarantee at stake.** Example selection only, on the routes found.
- **Smallest sufficient response.** State the accepted values
  explicitly:
  - order: `ASC` and `ASCENDING`;
  - null order: `NULLS_LAST`, case-insensitively;
  - collation: the empty string. Refusing `binary` and `BINARY` (both
    byte collations, both accepted by DuckDB) is a harmless refusal.
- **Evidence class.** The mechanism is demonstrated. Any further
  consequence is speculative.

### Finding 5: the evidence for the `preserve_insertion_order` disposition cannot fail as run

- **Workflow.** Owned and supplied connections alike. The setting is
  neither pinned nor checked.
- **Observable consequence.** A filtered scan of 1,000 rows kept insertion
  order with a peer's `preserve_insertion_order = false` and `threads = 4`.
  A filtered scan of 2,000,000 rows did not (`engine_probe.out`, P4). The
  17-surface survey used small fixtures, so it could not show a dependence
  on this setting. Setting it to false is ordinary: DuckDB's own memory
  guidance recommends it. In a spot check (not an audit), the economic
  reads I followed state `ORDER BY` or place rows by key. I found no
  dependent consumer.
- **Guarantee at stake.** Order-dependent economic or evidence values, if
  any consumer relies on scan order.
- **Smallest sufficient response.**
  - No production change.
  - The cut's promised demonstration ("consumers that need order state it
    or place rows by key") needs a fixture larger than one row group with
    `threads > 1`. Otherwise the disposition must say it was examined only
    on small fixtures.
  - `SET SESSION preserve_insertion_order` is accepted
    (`engine_probe2.out`), so if a dependent consumer appears later, a
    fourth pin line is available. I do not propose it now.
- **Evidence class.** Plausible supported exposure; no consequence
  demonstrated.

### Finding 6: LDG-3459 has more mechanism than it needs (optional simplifications)

- **Workflow.** The store gate and the rechecks.
- **Observable consequence.** None. These changes reduce code and
  witnesses, not risk.
- **Smallest sufficient response.**
  - **(a) Fold the check into the gate statement.** Read the three
    effective values inside the existing gate statement
    (`R/store-gate.R:141-143`), as investigation B's option R proposed.
    - This adds no statement on any path, so the pin mark and its
      lifecycle are unnecessary.
    - The existing gate calls inside reconstruction
      (`R/public-api.R:226`, `R/snapshot-source.R:163`,
      `R/derived-state.R:24`) then provide the entry check, the
      post-binding check and the in-transaction check at no extra cost.
    - The columns must be removed before the shape check at
      `R/store-gate.R:177`.
  - **(b) Create needs no rechecks.** Every create statement is
    byte-keyed or writes bound values (inventory section 2), and the
    caller review saw create unchanged under `DESC` and `nocase`. The
    entry check gives the uniform contract.
  - **(c) One return check for reads.** List, info and validation each
    need one check before return. The extra pre-read check only changes
    which refusal is shown.
  - **What remains new.** New statements are then needed only for:
    - the read returns, including the already-SEALED return;
    - seal's pre-commit check;
    - the FAILED-marker guard;
    - reconstruction's pre-commit check, as the last statement inside
      `ledgr_recover_run()`'s transaction.
- **Evidence class.** Design reading; no defect.

### Confirmed without change

- **Private connections.** The schema reference, the CSV reader and
  admission are each a fresh in-memory instance (`R/db-schema-validate.R:35`,
  `R/csv-utils.R:71-74`, `R/snapshot-native.R:8`). ISOLATED is correct.
- **Single opener.** All persistent opens pass through
  `ledgr_open_duckdb_with_retry()`, which only `ledgr_store_open()` calls,
  on both the normal and the joined branch. Held and borrowed connections
  come from it. The pin at that one place covers the owned group.
- **TimeZone.** POSIXct parameters bind as `TIMESTAMP`, and the stored
  epochs and the `ts <= ?` comparison did not change under a peer's
  `America/New_York` setting. The same holds for the ISO `Z` string cast
  that seal uses (`engine_probe.out`, P3). The "no change" disposition
  holds for these forms.
- **Already-SEALED return under `nocase`.** It fails closed on identity
  where both case variants exist: the envelope read refuses when it finds
  more than one row (`R/snapshot-verification.R:91`).
- **Bindings.** Transaction ownership, catalogue identity, the Cut 42
  exception and evaluation-order preservation are all compatible with the
  findings above.
- **Two items routed separately.** The seal nested-transaction behaviour
  and the exit handler at `R/snapshots-seal.R:209` are not relevant to
  this repair. The pre-commit check goes before `COMMIT` at line 208, so
  it neither depends on nor changes that handler.

## 3. Remaining uncertainty

- **DuckDB 2.0.0.** My engine probes (`RESET` scope, the `ON CONFLICT`
  target, null-order variants, insertion order) ran on 2.0.1 only. The
  cut's two-version qualification covers this; the caller review already
  saw `RESET SESSION` behave as described.
- **Single-thread assumption.** The argument in section 1 assumes all SQL
  on the instance is issued from the R main thread. I know of no package
  that runs DuckDB statements against a shared instance from a background
  thread in the same process. Such a package would reopen the transient
  case.
- **Settings outside the eight surveyed.** For example
  `scalar_subquery_error_on_multiple_rows`, whose false value turns a
  multi-row error into an arbitrary row. These were not examined. This is
  speculative, and I am not asking for any work on it.
- **Classed character arguments.** These pass the `is.character()`
  validations, and their methods can run at later points of a call, so
  dispatch is a live mechanism. My conclusion depends on the behaviour
  (setting and restoring an instance setting across calls) being
  deliberate, not on the mechanism being absent.

## 4. Recommended disposition

Revise the proposal, then go to the cut-approval checkpoint without
another Type 2:

1. LDG-3459 as proposed, with the `SET SESSION` and `RESET SESSION` forms
   named (finding 3), the exact accepted values (finding 4) and, at the
   author's choice, the simplifications of finding 6.
2. LDG-3460 reduced to the completed inventory with dispositions,
   including the telemetry upsert row (finding 2), and the pin and check
   controls that show the original defects are caught. No SQL statement
   edits.
3. The `preserve_insertion_order` witness on a fixture large enough to
   fail (finding 5).
4. The maintainer confirms the boundary reading in finding 1. That is the
   one substantive decision.

## 5. Production change footprint

**Recommended.** About 50 to 70 lines in seven files, plus contract text:

| File | Change | Lines |
| --- | --- | ---: |
| `R/store-gate.R` | Pin; check folded into the gate; the condition | about 25 |
| `R/public-api.R` | Handover `RESET SESSION` and failure cleanup | about 8 |
| `R/snapshots-seal.R` | SEALED return, pre-commit check, FAILED-marker guard at both call sites | about 10 |
| `R/snapshots-list.R` | Return check | about 2 |
| `R/snapshots-info.R` | Return check | about 2 |
| `R/db-schema-validate.R` | Return check | about 2 |
| `R/derived-state.R` | Pre-commit check in `ledgr_recover_run()` | about 2 |

**Scope.** No SQL statement edits, no format, identity or signature
change, one new condition class.

**Coordination.**

| File | Coordinate with | Reason |
| --- | --- | --- |
| `R/derived-state.R` | WS123 | Overlap shrinks to one hunk |
| `R/store-gate.R` | WS126 | Shared file |
| `R/diagnostic-decoder.R` | WS132 | No longer touched by Cut 70 |

**Proposal as written.** About 150 to 170 lines in about twenty files:
about 90 in eight files for LDG-3459, and 60 to 80 in twelve for LDG-3460.
