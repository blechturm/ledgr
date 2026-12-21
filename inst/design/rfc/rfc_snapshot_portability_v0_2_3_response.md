# Portable experiments and the source of a recorded run: Type 2 response

Role: record, RFC stage 3 for WS11 in v0.3.0 (retained v0.2.3 packet).
Status: draft. Type 2 response by Claude Fable 5.2 (`claude-fable-5-2`), 2026-12-21.
**Provisional**: the brief was drafted by Codex, so this stays provisional until
the maintainer has reread brief and response together (`inst/design/rfc_cycle.md:356-360`).
Authority: design input only. Read-only review of `release/v0.3.0` at `7b9393cc`
plus the working seed and probe. I executed nothing.

## Disposition

**ACCEPT_WITH_CHANGES.** The seed's core is right: stored path strings must stop deciding where rows come from, and a
run must be bound to its recorded root. A seed v2 is not needed; a synthesis can absorb the changes below once the
maintainer settles P1 to P4.

1. Separate shipped-contract repairs from the format decision and the policy change (F1).
2. Make the source kind an explicit runner input, not a comparison of two paths (F4).
3. Answer question 2 by moving the attachment, not by adding a per-reader rule (F5).
4. Answer question 4 with compare-then-replace, which needs no blanket rehash (F9).
5. Give the author a statement before the copy, not only refusals for the colleague (F10).

Labels: **[Evidence]** is the probe output supplied with the brief or the probe record. **[Inference]** is my reading
of code that nobody ran. **[Policy]** changes an accepted rule. **[Product]** is the maintainer's choice.

## Findings

### F1. The framing bundles four defects of different kinds

The seed treats everything as one source-authority design. I count four items.

| Item | Kind | Basis |
| --- | --- | --- |
| A. Stored paths choose the source | Design and format | `R/run-store.R:1175`, `R/backtest-handle.R:186-195` |
| B. No reader compares the run's recorded root with the source it reads | Conformance | `inst/design/contracts.md:1121-1125` |
| C. Row values are returned before proof | Conformance | `contracts.md:1122-1125`, `R/execution-timing.R:166-176` |
| D. Warm recovery overwrites after out-of-band damage | Policy | verification synthesis `:154-160` |

**[Inference]** For B, the only comparison of a run's recorded root that I found is at same-ID registration
(`R/run-registration.R:102-122`). `ledgr_snapshot_ensure_verified()` checks a snapshot against its own envelope
(`R/snapshot-verification.R:149-197`). B and C are departures from rules that already ship. They can be cut as direct
repairs whatever is decided on A and D. The synthesis should say so, or the whole repair waits on the hardest
question.

### F2. Runs are the outlier; sweeps and sessions already work this way

**[Inference]** `sweeps` and `walk_forward_sessions` carry `snapshot_hash NOT NULL` on the row
(`R/db-schema-current.R:123-126,175-177`). Their readers compare it with the handle's snapshot
(`R/sweep-persistence.R:355-370`, `R/walk-forward-inspection.R:403,440-447`). They take the store from the handle
(`R/sweep-persistence.R:47,83,118`). No DDL column holds a path. `runs` has `snapshot_id` and no root
(`R/db-schema-current.R:40-51`), and `config_json` is the one place machine paths are persisted
(`R/backtest-config.R:218,307`, `R/run-registration.R:9-11`).

This supports the seed's root on the run row. It also shrinks the design: make runs follow the existing pattern
instead of inventing a mechanism.

### F3. Question 1: today's records do encode the distinction, and I would still bump

The seed asks for a challenge here. **[Inference]** A public run writes the same string twice (`R/backtest.R:220`,
`R/backtest-config.R:307`). The split setup changes one of them
(`tests/testthat/test-result-reads-and-explanations.R:220-221`). Raw equality of the two stored strings therefore
classifies a run without touching the filesystem. A repair with no format change is possible: classify by equality,
then ignore both strings for an embedded run.

I recommend the bump anyway, for three reasons.

- **Disclosure.** Every copied file carries the author's absolute paths in
  `config_json`. The seed and the WS12 copy step do not name this.
- **Enforcement.** A DDL constraint is checked by the store gate. String
  equality is a reader convention that each new reader must remember.
- **Cost.** Before CRAN it is one refusal class and regenerated examples.

The smallest record is three columns on `runs`:

- `snapshot_hash`, required.
- `snapshot_source`, required, `embedded` or `external`.
- `snapshot_locator`, with a CHECK that it is NULL exactly when the source is embedded.

Remove `db_path` and `data.snapshot_db_path` from the stored config. **Identity impact: none.** Both fields are
already outside `config_hash` (`R/config-hash.R:30,35`, `tests/testthat/test-execution-and-feature-identity.R:57-64`).
Rule 7 and every existing hash are unchanged; only the schema and fingerprint move.

**[Product]** This bump should share the single lake rebuild and land before the format freeze
(`inst/design/ledgr_roadmap.md:99`, `macro_plan.md:2765-2767`). If helper bundles also change the format, plan one
rebuild for both.

### F4. The kind must be an input, not derived from two paths

The seed says to derive the choice "while both locations are known". Today that is `ledgr_same_db_path()`, a
`normalizePath(mustWork = FALSE)` string comparison (`R/snapshot-source.R:1-12,27`).

**[Inference]** That comparison resolves a relative path against the reader's working directory, which fits the
relative-path break recorded at `macro_plan.md:876`. It can also split one file into two spellings (short names, case,
drive against UNC, links). Deriving the kind from it carries the fault into the new format.

Proposed rule:

- The stored config carries no path.
- The private runner takes the run store and an optional source locator as
  explicit arguments. `ledgr_run()` never passes a locator, so every public run
  is embedded by construction.
- An external locator is stored absolute at registration; a relative one refuses.
- A read never re-normalises a locator, and path equality is never an identity
  test. After attaching, the ID and root decide.

### F5. Question 2: the attachment is in the wrong place

**[Evidence]** With the split source absent, equity, fills and diagnostics all raise `duckdb_error`.

**[Inference]** They fail because the handle attaches the source when it acquires a connection
(`R/backtest-handle.R:186-199`). All 18 callers of `ledgr_backtest_read_connection()` inherit that, including readers
that use no snapshot row. The repair is structural: the read connection never attaches, and a reader that needs
snapshot rows asks the resolver (F6). No per-reader independence rule is needed.

Reads that should survive an absent external source:

- Run list and info, stored config and identities.
- Ledger, equity and returns.
- Bar-native fills with their recording time, and trades.
- Metrics, where they read only equity and fills
  (`R/backtest-fills.R:63-65`); the cut must confirm this by trace.

Reads that need the source and should refuse by name when it is absent: diagnostics, explanations, completion,
availability, incomplete bounds and summary bar counts (`R/backtest-results.R:842,1048-1074`).

Identity for the surviving reads: the row root must equal the config root, as the seed proposes. For an embedded run,
add one metadata comparison at `ledgr_run_open()` between the recorded root and the local envelope root. The query
there filters by snapshot ID alone (`R/run-store.R:1139`). That catches a same-ID snapshot of different content inside
one file, at the only public reopen entry, without proving rows.

**[Product]** Session-clock fills with the source absent: refuse, or return rows with a missing recording time? I
recommend refusing. A missing value already means an ambiguous association (`R/execution-timing.R:145-153`), and
reusing it would hide an unavailable source.

### F6. Question 3: one resolver keyed by connection and run ID

Direct recovery has only a run ID and a connection (`R/public-api.R:199-222`). The run row is therefore the only input
every path shares. The handle's config must stop being a source of location.

- **One resolver** reads kind, locator, ID and root from the run row on the
  given connection. It replaces six sites:
  `R/backtest-handle.R:194`, `R/backtest-results.R:1066`, `R/derived-state.R:40`,
  `R/run-snapshot.R:12`, `R/snapshot-verification.R:240`, and the separate open
  at `R/availability-results.R:306`.
- **Root comparison** belongs inside `ledgr_snapshot_ensure_verified()` as a
  required expected root for run-bound callers, applied after the cache-hit
  return at `R/snapshot-verification.R:175-178` so hits compare too. The
  run-bound callers are `R/run-snapshot.R:22`, `R/derived-state.R:42`,
  `R/run-store.R:1210` and `R/snapshot-verification.R:241`.
- **New runs.** **[Inference]** The verified root is compared with the substrate
  owner (`R/backtest-runner.R:451-453`), not with the config's root. Pass the
  config root as the expectation.
- **The resolver owns the temporary namespace.** **[Inference]** The same-store
  early return precedes the view drops (`R/snapshot-source.R:27-29` against
  `:37-45`). The handle skips preparation when any `ledgr_snapshot_src` is
  attached, without checking which file (`R/backtest-handle.R:189-195`). Held
  connections are shared by path (`:220-228`). A connection that served an
  external run can then serve another run through stale views. Recovery also
  leaves a borrowed connection with the attachment and shadowing views
  (`R/derived-state.R:40-48`).
- **Review rule.** Extend the connection-boundary rule (`contracts.md:3834-3839`):
  only the resolver may attach a source or create source views.

Qualified relations, as rule-5 hashing already uses (`R/snapshots-hash.R:341-361`), would remove name shadowing
altogether. I would not require that in v0.3.0.

### F7. A proof can be keyed to one file while rows come from another

**[Inference]** Recovery builds the verification key from the stored path string (`R/derived-state.R:39-46`,
`R/snapshot-verification.R:89-92`). On a copy both stored strings name the author's file, so nothing is attached
(`R/snapshot-source.R:27-29`). Two consequences follow.

- In a fresh process the hash targets a catalogue that was never attached
  (`R/snapshot-verification.R:182-185`). This matches the supplied
  `duckdb_error` for "Reconstruct copy without original". I expect the same
  error with the original present; the probe did not run that case.
- In a process that already verified the original, the cache hit at `:175-178`
  would accept the copy's unverified rows. This is the seed's "unresolved store
  key" sentence made concrete, and it needs a case (see the fresh-run list).

### F8. The cold calendar read has its own unguarded path

**[Evidence]** A cold fill read reported 17:00 from damaged session rows, and forced verification rejected the same
file.

**[Inference]** `ledgr_availability_snapshot_connection()` opens a second connection through the ordinary opener, with
no verification and outside the read-only attachment (`R/availability-results.R:301-311`, `R/store-gate.R:241-277`).
The fill recording time uses it (`R/execution-timing.R:166-176`). The declared-session availability view also reads
its root from that connection's own envelope (`R/availability-results.R:517-531`), so the source vouches for itself.
Delete this helper in favour of the resolver.

### F9. Question 4: compare before replacing, and prove only on disagreement

The seed offers fresh verification for every explicit rebuild, or today's limit. There is a third option, and the
contract already supplies its test: "The rebuilt equity equals the stored equity exactly" (`contracts.md:3318`).

1. Resolve the source and compare its root with the run's root (F6). This
   refuses the substituted snapshot before any calculation.
2. Compute the rebuild under the ordinary proof, with cache hits allowed.
3. No stored equity rows: write. This is the same trust as execution.
4. Stored rows equal the rebuild: write nothing.
5. Stored rows differ: force a complete verification first. If it fails, refuse
   with the existing corruption class and leave the evidence. If it passes, the
   stored rows are the damaged party, so replace them atomically.

**[Evidence]** Forced verification rejects the damage that warm recovery wrote through, so step 5 covers the 1,031
overwrite.

**[Policy]** This still amends the accepted boundary, but narrowly: one new forced proof, paid only when existing
evidence is about to change. Ordinary reads, execution and the common recovery case pay nothing. The remaining
exposure is step 3 after an out-of-band edit, which matches a new run today. The cost measurement the seed asks for
becomes a record, not a gate.

**[Inference]** Separate the calculation from the write. The walk-forward carry calls the public rebuild to read a
state (`R/walk-forward.R:1194-1203`), which deletes and rewrites the finished test run's equity
(`R/derived-state.R:201-205`). With a compute-only path the carry has no write boundary, and the amendment needs no
exception for it.

### F10. Discovery reports the wrong root, and the author gets no warning

**[Inference]** `ledgr_run_list()` fills `snapshot_hash` from the current `snapshots` row by ID
(`R/run-store.R:138-149`). After a same-ID replacement it shows the new root as the run's. For a split run store it is
missing. With the root on the row, report the recorded root.

The seed gives the colleague refusals but gives the author nothing to check before copying. Add the source kind and a
row-local mismatch flag to the list, following the schedule-evidence precedent (`contracts.md:1985-1990`). A file is
then self-contained when every run is embedded and its recorded root equals a local sealed snapshot's root. That is a
metadata statement and not proof of rows. It needs no new export.

### F11. Refusals need names a recipient can act on

**[Evidence]** Every absent-source case surfaced as `duckdb_error`. The seed asks for classed refusals but names none.
At least three are distinct: source unavailable, source present but not this run's root, and rows corrupted (the
existing class). Public classes need an alias and prose (`contracts.md:3850-3853`). The names are a spec-cut question.

### F12. Evidence: what decides, and what the probe leaves open

- "Original absent" is the decisive independence check. "Present" cannot fail.
  "Replaced" fails only if a consumed value differs
  (`dev/spikes/snapshot_portability/probe_findings.md:29-31`).
- A stronger variant leaves a non-store file at the author's path, so any
  consultation trips the store gate loudly.
- **[Inference]** A Windows absolute path is a relative path to
  `normalizePath()` on Linux (`R/snapshot-source.R:7`). WS13's second machine
  is most informative on another operating system.
- The probe is one host. It does not exercise incomplete runs, saved sweeps,
  promotion or walk-forward (`probe_findings.md:68-69`). Seed Section 6 lists
  them all at once. Freeze a first set of about ten cases generated by failures
  and widen afterwards (`inst/design/spike_protocol.md:42-43`).

### F13. Alternatives I considered and would not take now

- **Persist the fill recording time at execution.** Session fills would become
  durable-only, as the sweep-open obligation asks of its reader
  (`inst/design/rfc/README.md:131`). It changes written evidence. Park it.
- **Store the identity payload bytes verbatim** so `config_hash` verifies
  without decoding. The payload strips and reorders fields
  (`R/config-hash.R:28-60`). This is an identity redesign, not this cycle.
- **Resolve by content root alone.** Equal roots mean equal content
  (`contracts.md:1108-1109`), but a missing local snapshot would then fall back
  to a recorded path. The explicit kind exists to refuse that.

## Answers to the four open questions

| Question | Answer | Findings |
| --- | --- | --- |
| 1. Smallest durable distinction | A required kind, a required root and a constrained locator on the run row; no path in the config; kind supplied explicitly | F3, F4 |
| 2. Reads that survive an absent source | Those with no snapshot input, once the attachment is lazy; identity by row root against config root, plus the local envelope root for embedded runs | F5 |
| 3. Where to verify and compare | One resolver keyed by connection and run ID; expected root inside the verifier; resolver owns attachment and views | F6, F7, F8 |
| 4. Stronger recovery protection | Yes, narrowly: compare, then force proof only before replacing differing evidence | F9 |

## Choices for the maintainer

- **P1. Format.** Bump with the three columns (recommended), or repair without
  a format change and leave author paths in copied files (F3).
- **P2. Session fills without a source.** Refuse (recommended) or return a
  missing recording time (F5).
- **P3. Recovery.** Compare-then-replace (recommended), blanket fresh
  verification, or today's limit (F9).
- **P4. Discovery.** Add the source kind and mismatch flag to the run list
  (recommended), or leave the pre-copy check to documentation (F10).

## Cases for the orchestrator's fresh run

These test my inferences. None is claimed as observed.

1. Verify the original in-process, damage the copy's bars by SQL, then rebuild
   on the copy in that process (F7).
2. Rebuild on the copy with the original present, in a fresh process (F7).
3. Rebuild a split run on a caller's connection, then read an embedded run or
   list snapshots on that connection (F6).
4. In one file, replace a snapshot with a same-ID snapshot of different
   content, then open and list the old run (F5, F10).
