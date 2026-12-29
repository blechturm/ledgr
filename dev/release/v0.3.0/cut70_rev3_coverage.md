# Cut 70 revision 3: independent Type 1 coverage review

- **Mode:** Type 1 coverage. Clean-context Claude reviewer. I wrote neither
  the proposal nor the decisions.
- **Date:** 2026-12-29
- **Verdict: PASS_AFTER_PATCHES**

**Subject.** `594fb522:dev/audit/ws3_ws9/correctness_b_proposal.md`
(revision 3) and `594fb522:dev/audit/ws3_ws9/correctness_b_inventory.md`.

**Read against:**
- the maintainer's boundary decision and its "Disposition of the focused
  Type 2 challenge" (`maintainer_decision_cut70_boundary.md`);
- `cut70_type2_response.md` and `cut70_review.md` on `plan/release-v0.3.0`;
- the integration source at `b5f06b03`.

No R was run.

Revision 3 carries all six dispositions and everything the maintainer kept.
I found no new design issue. The patches below are precision fixes. Three
of them matter for whether witnesses can fail as written: findings 1, 3
and 5.

## Coverage map

| Disposition item | Where in revision 3 | Status |
| --- | --- | --- |
| F1: statement edits withdrawn | Opening table; §3 "No SQL statement is edited"; inventory header and §9 | Carried |
| F1: LDG-3460 = inventory, dispositions, controls | §3; §6 ticket table | Carried. The inventory cross-reference is stale (finding 7) |
| F1: boundary text, ordinary R evaluation supported, no mechanism excluded | §1 "Supported" and "Outside" | Carried, matching the maintainer's wording |
| F1: two residuals and the reopen condition | §1 "Two residual limitations"; "The question reopens…" | Carried |
| F2: telemetry upsert in the inventory and the controls | §3 "One row is new evidence"; control row 1; inventory §6 row | Carried |
| F3: `SET SESSION` and `RESET SESSION`, peer read-back, plain-`RESET` control | §2 Pin and Handover; §5 item 5 | Carried. The no-reset arm is missing (finding 6) |
| F4: `ASC`/`ASCENDING`, `NULLS_LAST` only, empty default collation | §2 accepted-values table | Carried. Order case handling is unstated (finding 8) |
| F5: large multi-threaded insertion-order witness | §4 row; §5 item 6 | Carried. The witness lacks a sensitivity control (finding 5) |
| F6: check inside the gate statement; no create rechecks; one return check | §2 Check and the "Checks before an effect" table | Carried. The refusal-position sentence is inaccurate (finding 2) |
| Kept: two tickets qualified together | §6 | Carried |
| Kept: DuckDB 2.0.0 and 2.0.1 | §5 | Carried |
| Kept: transaction ownership, catalogue identity | §2 "Unchanged" | Carried |
| Kept: Roaring | §2 "Roaring" | Carried in full |
| Kept: failure paths | §2 seal row and Handover; §5 items 3 and 5 | Carried. The marker-guard outcome is unstated (finding 4) |
| Kept: performance | §5 "Cost" | Carried |

**Earlier coverage review, inventory findings.** Each row of
`cut70_review.md` finding 3 has an inventory row. Some are covered through
a shared row:
- config and parameter payloads, through the `ledgr_parameter_read()` HASH
  row: `R/run-record.R:66-85` and `R/run-parameters.R:33-61` both call it;
- the INCOMPLETE stop, through the decoder CHECK row.

All PROTECT rows now read as CHECK on supplied connections and PIN on
owned ones. That holds for every row I checked. The init signature row is
PIN only, because `ledgr_validate_schema_once()` runs only on owned
connections. That is harmless.

## Findings

### 1. The pin-off controls cannot show the original defects as written, because the gate check also runs on owned connections

**Evidence.**
- Owned opens run the gate:
  - `ledgr_store_open()` calls `ledgr_store_assert_current()` in open mode
    (`R/store-gate.R:261-262`), and in create mode on an occupied file
    (`:217-218`);
  - held stores gate at `R/backtest-runner.R:360` and
    `R/run-store.R:20`.
- Revision 3 puts the settings check inside that statement.
- So with the pin removed, an owned call made under a peer's instance
  setting refuses at the gate with the new class. It does not reproduce the
  wrong book or the reversed axis.

§3 says each control shows the defect "returning when that protection is
removed". §5 item 1 runs "the 17-surface comparison … pin on and off". For
owned connections, neither says how the defect comes back. The earlier
review asked to recover the 28 surface differences on a reference control.
That now needs the pin and the gate check both removed. The
between-statement read still shows the defect with the pin alone removed,
because there the change comes after the gate.

The controls can still fail: the pin-off arm fails its success assertion.
But the proposal must say which arm shows what.

**Replace the sentence after the §3 heading "Controls." with:**

> **Controls.** Each shows an original defect caught by the
> connection-level protection, with the arms stated:
> - **Owned, setting in force before the call.** With the pin, the exact
>   values below. With the pin removed, the gate refuses with the settings
>   class. With the pin and the gate check both removed, the defect
>   returns. This is the reference arm that recovers the 28 surface
>   differences.
> - **Owned, setting changed between two statements.** With the pin
>   removed, the defect returns: the 18-row wrong-book case.
> - **Supplied, setting in force at entry.** The gate refuses. With the
>   gate check removed, the defect returns.
> - **Supplied, setting left changed by a lazy argument.** The check before
>   the return or the effect refuses. With that check removed, the defect
>   returns.

**In §5 item 1, replace "pin on and off" with:**

> pin on, pin off (the gate refuses), and pin and gate check both off (the
> differences return)

### 2. The settings refusal comes at the gate, which precedes some argument refusals

**Evidence.** §2 says the class "comes after each entry's existing
argument, connection, transaction and format refusals". With the check
inside the gate statement, it is raised at the gate. Four entries validate
arguments after the gate:

| Entry | Gate | Argument check after it |
| --- | --- | --- |
| Create | `R/snapshots-create.R:48` | `snapshot_id` and `meta` (`:50`, `:56`) |
| Seal | `R/snapshots-seal.R:83` | `snapshot_id` (`:84`) |
| List | `R/snapshots-list.R:48` | `status` (`:54-65`) |
| Info | `R/snapshots-info.R:107` | `snapshot_id` (`:108`) |

Reconstruction (`R/public-api.R:202-225`) and schema validation (`:15-17`)
check everything before the gate.

Existing refusals keep their relative order. The earlier review asked for
the check "at the existing store boundary" without moving arguments. Its
position is therefore the gate's. This is a wording fix, but §5 item 2
("earlier refusals keep precedence") would be tested against the wrong
claim.

**Replace "It comes after each entry's existing argument, connection,
transaction and format refusals." with:**

> It is raised at the end of the store gate, after the gate's format
> refusals. Refusals that run before the gate today keep precedence: the
> connection checks, list's path checks, and reconstruction's argument and
> transaction refusals. Argument refusals that run after the gate today
> follow the settings refusal when both apply: create's `snapshot_id` and
> `meta`, seal's and info's `snapshot_id`, and list's `status`. Both are
> refusals before any effect.

If the maintainer reads "refusal precedence" as requiring every argument
refusal first, the gate would have to return the values and the entry raise
later. That costs no statement, but it is a choice for cut approval.

### 3. Place each new check in the exported entry, not in shared helpers on the run path, and name the resume route

**Evidence.** §2 says "None is on the warm run path." Placement decides
whether that holds:

- **Run preparation.** `ledgr_snapshot_ensure_verified()`, which seal's
  SEALED branch calls (`R/snapshots-seal.R:102`), also runs in run
  preparation (`R/run-preparation.R:68`).
- **Experiment construction and selection.**
  - `ledgr_snapshot_read_header()`, which info calls
    (`R/snapshots-info.R:65`), is also used by experiment construction
    (`R/experiment.R:480`).
  - `ledgr_snapshot_metadata_rows()` serves snapshot selection
    (`R/snapshots-list.R:217`).
- **Run-path validation.** `ledgr_validate_schema_once()` is the run
  path's validation (`R/backtest-runner.R:370`), not
  `ledgr_validate_schema()`.
- **The resume route.** `ledgr_recover_run()`, where the recovery check
  sits, is also called by `ledgr_run()` when it resumes a committed fold
  (`R/backtest-runner.R:394-397`). That is an owned, pinned connection, so
  it costs one statement per resume, not per warm run.

**Replace "These are the only new statements. None is on the warm run path:
they sit at the return of three read entries, in seal and in recovery. On a
pinned connection they pass." with:**

> These are the only new statements. Each sits in the exported entry's own
> body: the returns of `ledgr_snapshot_list()`, `ledgr_snapshot_info()` and
> `ledgr_validate_schema()`, seal's SEALED branch and pre-commit and marker
> points, and `ledgr_recover_run()`'s transaction. None sits in a shared
> helper: not in `ledgr_snapshot_ensure_verified()`,
> `ledgr_snapshot_read_header()`, `ledgr_snapshot_metadata_rows()` or
> `ledgr_validate_schema_once()`, which run preparation, experiment
> construction and selection call. So none is on the warm run path. The
> recovery check also runs when `ledgr_run()` resumes a committed fold.
> That is one statement per resume, on a pinned connection, where it passes.

**Precision in §2 Pin.** Replace "before its first format read" with:

> immediately after the Roaring statement in `ledgr_store_open()`, before
> the store-existence probe and the first format read

The existence probe (`R/store-gate.R:208-216`) runs before any format read
in create mode. The inventory disposes it PIN.

### 4. State what the FAILED-marker guard raises, so its witness asserts something specific

**Evidence.**
- `seal_failed()` is called from the hash error handler
  (`R/snapshots-seal.R:174`) and after the post-update check (`:204`).
- A guard that refuses there replaces the `LEDGR_SNAPSHOT_SEAL_FAILED`
  error unless the proposal says otherwise.
- The earlier review asked to "preserve the primary error". Revision 3 is
  silent on it.
- The §5 item 3 witness also needs a construction that fails when the guard
  is removed. A rule-6 hash under a setting does not fail by itself
  (inventory §4), so it needs a genuine seal fault with a setting in force.

**Append to the §2 seal row:**

> When the guard finds a setting in force, the marker is not written, and
> the settings condition is raised with the seal error as its parent. The
> hash-engine-incompatible path, which writes no marker today (`:173`), is
> unchanged.

**Append to §5 item 3:**

> The guard witness combines a genuine seal fault, injected at an existing
> boundary, with a setting left in force by a lazy or classed
> `snapshot_id`. With the guard, the snapshot stays CREATED and the
> settings class carries the seal error. With the guard removed, FAILED is
> written.

Either choice of surfaced condition keeps the guarantee. This text takes
the one the earlier review asked for.

### 5. The insertion-order witness needs a sensitivity control

**Evidence.**
- The challenge saw order kept at 1,000 rows and lost at 2,000,000
  (`cut70_type2_response.md`, finding 5).
- "Larger than one row group" (122,880 rows by default) is a lower bound.
  It does not establish that the fixture perturbs an unordered scan.
- If it does not, the witness cannot fail. That is the defect finding 5
  named.

**Append to the §4 `preserve_insertion_order` row:**

> On the same store and settings (a peer's `preserve_insertion_order =
> false` and `threads > 1` on the instance the reads use), an unordered
> filtered scan of the largest table those reads touch must be observed out
> of insertion order. If it is not, enlarge the fixture before the witness
> counts.

### 6. The handover control lacks the no-reset arm

**Evidence.**
- §5 item 5 replaces `RESET SESSION` with a plain `RESET`. That breaks
  both the peer assertion and the follow assertion, as the Type 2 P1
  observed.
- Removing the reset entirely leaves the peer correct. It breaks only
  "follows a second setting".
- The earlier review asked for the reset to be disabled. Both arms are
  cheap.

**Append to §5 item 5:**

> With the reset removed, the peer assertion passes, and the assertion that
> the returned connection follows a second setting fails.

### 7. Inventory cross-references are stale after the simplifications

**Evidence.**
- The inventory's CHECK definition says "see the residual in the
  proposal, section 4". The residuals are now in §1, and §4 is the five
  other settings.
- Inventory §8 still says "the same rechecks" for dispatch and conditions.
  Its lazy-argument row says every changed setting is refused before the
  effect. Create has no check beyond the gate in revision 3. It is covered
  because its statements are invariant (inventory §2), not by a check.

**Replace, in the inventory's dispositions table, the CHECK meaning with:**

> Covered by the settings checks around it; see the residual limitations in
> the proposal, section 1

**Replace the "Handling" cells of inventory §8:**

> - **Lazy arguments:** "A setting left changed is refused by the next
>   check, before the return or the effect. Create has no check beyond the
>   gate, because its statements are invariant (section 2). A setting
>   restored before the argument returns touches no ledgr statement."
> - **Method dispatch** and **Conditions signalled**: "As lazy arguments."

### 8. Accept the order values case-insensitively, as for null order

**Evidence.**
- §2 accepts `ASC` and `ASCENDING`. Null order is accepted
  case-insensitively, but the case of the order values is not stated.
- Readback case is DuckDB's choice. A case-sensitive comparison that
  misses the pinned readback would refuse every owned call.
- The first test would catch that, so the cost is low. The rule should
  still be stated.

**Replace the `default_order` cell with:**

> `ASC` and `ASCENDING`, case-insensitively

The accepted-value rule for collation is consistent with finding 4 and
harmless. Refusing an explicit `binary` collation is a false refusal with
no effect and no wrong result. The pin's own `''` reads back as the
accepted empty string.

### 9. Footprint: name the condition reference

**Evidence.** The footprint of about 50 to 70 lines in seven files is
plausible against the anchors:
- **The gate.** The settings columns fold into
  `R/store-gate.R:141-143` and drop before the shape check at `:177`. With
  the pin and the class constructor, that is about 25 lines.
- **Handover.** Three `RESET SESSION` statements go before `ok <- TRUE`
  (`R/public-api.R:134`), under the existing cleanup.
- **Seal.** Three checks in seal.
- **List.** List has two return sites (`R/snapshots-list.R:108`, `:127`).
- **Recovery.** One check in `ledgr_recover_run()`.

The new public class also needs an entry in the condition-class reference
(`R/condition-reference.R`, which generates `man/ledgr_condition_classes.Rd`)
beside the store-format classes (`:109-114`). That is documentation, not
code.

**Append below the §6 footprint table:**

> Plus documentation: the new class in `R/condition-reference.R` (and its
> generated Rd), contract text and NEWS.

### 10. Shared files: `R/derived-state.R` is also WS132's

**Evidence.**
- WS132's recovery check goes in `ledgr_rebuild_derived_state()`
  (`594fb522:dev/audit/ws3_ws9/cut64_ws132.md:95-97`).
- WS126's response orders WS132's "derived-state hunk after WS123 and
  Cut 70" (`plan/m1-v0.3.0:dev/audit/m1/ws126-format.md`).
- §6 names only WS123.
- The "no longer touched" row is correct for Cut 69: `cut69.md:133-137`
  already records the withdrawal.

**Replace the §6 `R/derived-state.R` row with:**

> | `R/derived-state.R` | WS123, WS132 | After WS123; one hunk in `ledgr_recover_run()`. WS132's recovery check in `ledgr_rebuild_derived_state()` follows, hunk-level |

**Coordination note, outside the files reviewed.** WS132's own table at
`594fb522:dev/audit/ws3_ws9/cut64_ws132.md:236-239` still reflects
revision 2. For the release lead to apply in that file:
- Row `R/diagnostic-decoder.R`, last cell: "**Cut 70** leaves these
  statements alone. Under its revision 3 they are CHECK on supplied
  connections and PIN on owned ones; Cut 70 does not rely on their
  byte-exact form."
- Row `R/derived-state.R`, last cell: "**WS123**, then **Cut 70** (one
  pre-commit check in `ledgr_recover_run()`), then this. Hunk-level, in
  that order."
- Row `R/run-store.R`, last cell: "WS123".

The WS126 rows in §6 are right: `R/store-gate.R` is shared at hunk level,
with WS126 on the binding set at `:3-74` and Cut 70 on
`ledgr_store_assert_current()` and `ledgr_store_open()`.

## Checked and found right

- **Boundary and residuals.** These match the disposition. The
  single-finalizer and lazy-argument evidence is cited correctly.
- **Reconstruction gate calls.** The existing calls at
  `R/public-api.R:226`, `R/snapshot-source.R:163` and
  `R/derived-state.R:24` give the entry, post-binding and in-transaction
  checks at no statement cost.
- **Aborted transactions.** An aborted caller transaction fails the gate
  statement itself and rethrows the DuckDB error (`R/store-gate.R:144-152`),
  so the stated behaviour holds.
- **Seal's pre-commit check.** It goes before `COMMIT` at
  `R/snapshots-seal.R:208`. A refusal there unwinds through the existing
  rollback handler without calling `seal_failed()`.
- **Single opener.** `ledgr_open_duckdb_with_retry()` has one caller,
  `R/store-gate.R:240`. The three private `dbConnect()` calls
  (`R/db-schema-validate.R:35`, `R/csv-utils.R:74`,
  `R/snapshot-native.R:8`) are pathless in-memory instances.
- **Telemetry upsert.** It is at `R/derived-state.R:126-132` as cited.
  Its control is in the case-distinct fixture.
- **Section 8 items** (the seal nested transaction and the exit handler)
  stay routed out of the cut, as the maintainer directed.

## For the maintainer at cut approval

- Apply findings 1 to 10. None changes the design.
- Finding 2: confirm that the settings refusal may precede the argument
  refusals that run after the gate today.
