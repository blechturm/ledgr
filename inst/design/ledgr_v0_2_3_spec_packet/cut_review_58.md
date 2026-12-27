# CHANGES_REQUIRED

Independent review by `cut_ws11a_review`, provisional pending the
maintainer's reread of the brief and response. Reviewed draft revision 1
at `f083254f`. Cut 56 is closed, and the checked product and test paths
match `f7ec41ef`. The two readers, summary dispatch and retirements,
candidate comparison, display repairs, and M1–M6 have scope authority.
The findings concern how those decisions are specified, witnessed and
sequenced. The accepted direction stands.

### F1. T-A1 and T-A2 need an independent value and refusal oracle (Type 1, high)

T-A1 saves baseline values, but T-A2 only compares the two new routes
against one another. Both routes could return the same changed component,
or the overview could lose the metric context or withholding attributes.
The current overview passes overrides to the metric producer and uses the
context that comes back. The damage check in T-A2 proves one intact focused
read succeeds and the overview refuses. It can pass even if the damaged
focused route silently accepts the evidence. See
`dev/audit/ws11a/round3/cut_draft.yml:95–109,122–147`,
`R/backtest-results.R:846–852`, and
`inst/design/rfc/rfc_inspection_reporting_api_v0_2_3_synthesis.md:69–88,284–287`
(`#contract-result-read-surfaces`).

**Close by** requiring before/after comparison of the baseline components,
apart from the specified completion fields and sizing class. Verify metrics
and their attributes with default and non-default overview arguments, plus
the public withholding fields and their typed defaults. Use damaged sources
that exercise each distinct producer boundary. Check the owning focused
route's original refusal and at least one intact route's success. Verify
the completion-without-row and inapplicable-valuation read limits as well.

### F2. T-A2 and T-A3 leave visible regressions eligible to pass (Type 1, medium)

Moving the cash line into the lead and keeping every section can duplicate
the count while passing the omission check. The contract requires one
count with zero and unavailable distinct and a diagnostics pointer for a
positive count. T-A3 requires the point hint for `print(bt)`, but assigns
the overview only the explain hint and gives `print(bt)` no DONE-status
change. The current backtest printer omits that status and puts the
corporate-action headline after sizing, schedule and calendar output.
Also, a literal ban on the retired names collides with keeping the
identically named value classes and reference topics. The caller criteria
allow converting output assertions to value assertions without preserving
the disclosure they currently witness. See
`dev/audit/ws11a/round3/cut_draft.yml:149–190,419–423`,
`R/backtest-results.R:678–707,912–915`,
`tests/testthat/test-completion-and-valuation-disclosure.R:209–220`, and
`inst/design/contracts.md:3646–3662`.

**Close by** owning the first-screen `print(bt)` status and warnings in A
or D with existing reads. In both displays, assert exactly one cash count,
the positive-case diagnostics route and an executable point hint with the
actual instrument and decision time of the first matching diagnostic.
Check multiple primary refusals and a secondary-only insufficient-cash
reason. Limit the retirement check to obsolete calls, exports and guidance.
Preserve value classes, their S3 registrations and help topics. Convert
maintained callers and preserve the existing print assertions on explicit
prints when they witness contracted disclosures.

### F3. T-B1 needs attainable fixtures and an independent association check (Type 1, high)

The public live constructor publishes the failure and throws before it
builds the returned object. T-B1's live/reopened equality requirement
therefore cannot run for a failed test invocation. The existing refusal
matrix verifies reopening and extraction. It cannot catch a new comparison
column assigning an intact test to the wrong candidate after validation.
The public task is to identify which settings reached the test, and the
accepted proof also requires an assumption-backed row and a row with absent
valuation evidence after filtering. T-B1 asks for flags to survive but can
pass with them all missing. See
`dev/audit/ws11a/round3/cut_draft.yml:200–230`,
`R/walk-forward.R:297–338`, `R/walk-forward-inspection.R:428–465`,
`tests/testthat/test-native-selection.R:115–149`, and
`inst/design/rfc/rfc_inspection_reporting_api_v0_2_3_synthesis.md:165–178,289`
(`#contract-execution-walk-forward-folds`).

**Close by** using live/reopened equality where live returns a value.
Exercise both a failed invocation and a failure after scoring starts
through their persisted records. Reuse the existing scoring-fault witness.
On a seeded multi-candidate fixture with unequal train and test keys and
distinct scores, assert the selected fold, both fingerprints, test run ID,
role-specific score and flags against independently known rows. Also pin
the unselected rows, previous origin, recorded zero, undefined, incomplete,
withheld and unknown states, and preserve the strict D4 refusal for missing
metric rows. Exercise a filtered view with an assumption-backed and an
absent-evidence row. Require grouped projections over the loaded rows, with
no per-candidate scan or added read, under `AGENTS.md:52–60`.

### F4. T-B2 can pass with the wrong session inventory (Type 1, medium)

The draft omits the snapshot-hash predicate and accepts typed empties, a
damaged header and a copy that lists every session. A one-snapshot fixture
can pass even when the reader counts across sessions or lists another
snapshot's sessions. The walk-forward header is loaded by session ID on
strict open and then checked against the supplied snapshot. Discovery
needs the equivalent scoping across its result set. See
`dev/audit/ws11a/round3/cut_draft.yml:240–251`,
`R/walk-forward-inspection.R:402–415,483–505`, and
`inst/design/rfc/rfc_inspection_reporting_api_v0_2_3_synthesis.md:180–187`.

**Close by** requiring a snapshot-hash-scoped inventory and a mixed-store
witness with multiple sessions for one snapshot and a session for another.
Pin newest-first ordering, exact typed fold counts including a session
with no folds, and the damaged-row flag and missing fields. Confirm a
damaged header leaves neighbouring sessions readable and strict open still
refuses it.

### F5. T-C1 leaves gaps in the preparation integrity and source rules (Type 1, high)

The three answers depend on both stored inputs. The draft's rule for zero
definitions can hide stray rows. Its rule for FAILED with rows can accept
an incomplete or wrong-ID set. The production writer commits preparation
as a set, and status is advanced separately, making positive-row
CREATED/RUNNING cases important to specify alongside M2. Also, the stored
config explicitly removes definition params and restores them from a
separately bound parameter role. Joining the residual config alone cannot
recover output or version. A custom definition can carry provider-like
params, and a real TTR definition can itself have custom certification.
See `dev/audit/ws11a/round3/cut_draft.yml:261–283`,
`R/run-record.R:101–121`, `R/run-parameters.R:6–15,45–57`,
`R/run-resume.R:31–56`, `R/backtest-runner.R:631–647`,
`R/indicator-ttr.R:1154–1177`, and
`tests/testthat/test-context-ttr-adapter.R:404–420`
(`#contract-persistence-current-format`, `#contract-context-ttr-adapter`).

**Close by** making M2's status and row matrix explicit, including the
precedence of CREATED and what RUNNING with complete rows returns. Prove an
empty set only when both inputs are empty. Require ID and required-field
agreement for every published table and refuse contradictory evidence.
Read checked, hydrated definition params and witness a bad owner or
binding. Identify adapter metadata as recorded definition evidence and
label unverified custom claims accordingly. Own the run-info link and the
public condition reference in C1. The accepted link and condition index
requirements are at
`inst/design/rfc/rfc_inspection_reporting_api_v0_2_3_synthesis.md:189–196,331–335`
and `inst/design/contracts.md:4380–4383`.

### F6. T-C2 needs an attempt boundary and a durable-record impact statement (Type 1, high)

Changing the fixed-list function at registration cannot establish which
providers prepared the run. Registration writes versions before the runner
calculates features, and a retry retains registration provenance while
replacing attempt evidence. A failed preparation can consequently claim a
provider it never used. The existing writer and verification also require
top-level `R` and `ledgr`. A three-group replacement with those values
only in an engine group breaks valid detail reads. An installed probe
returned `ledgr_invalid_run` for exactly that grouped-only input. See
`dev/audit/ws11a/round3/cut_draft.yml:29–40,292–311`,
`R/run-registration.R:152–169`, `R/backtest-runner.R:531–545`,
`R/run-resume.R:18–22`, `R/strategy-provenance.R:52–68`,
`R/run-record.R:35–44,162–170`, and `inst/design/contracts.md:2140–2146`.

**Close by** specifying the source and lifecycle for each M6 group, what
is known on an attempt without recorded preparation, and how retries keep
the provider report consistent with the attempt they expose. Reuse the
recorded strategy requirements and retain the independent version
cross-check. Add witnesses for no adapter, a real provider and its direct
imports, custom metadata, failed preparation and retry, and inert reopen
without TTR. Distinguish the changed provenance binding from execution
identity. If the persisted shape or reader obligation changes, name its
version and the classed old-store refusal under `AGENTS.md:21–25`.
Coordinate the format decision with native cut 3 before sequencing it.

### F7. T-D1 and T-D2 need display owners and stronger presentation controls (Type 1, medium)

T-F1 requires walk-forward status within 20 lines, but D1 has no owner
for that print. The many-fold baseline places status at line 21 and
selection counts after it, matching the printer's ordering. Moving issue
columns first also gives no assurance a failure reason is visible within
80 columns. Review currently compresses settings into strings while
constructing `$top` and `$issues`, before printing. Changing that helper
alone could change the returned tables or still leave the printer without
the full settings. See
`dev/audit/ws11a/round3/cut_draft.yml:314–363,419–423`,
`dev/audit/ws11a/round3/evidence/first_screen.csv:17–19`,
`R/walk-forward.R:370–391`, and `R/sweep-review.R:70–91,146–173`.

**Close by** assigning the walk-forward lead explicitly and pinning the
many-fold case. Prove a cause can be found on the first screen of the
issue display, with a pointer to the full record, for failed and
warning-only candidates. Exercise both review printing and the exposed
issue table. Define the display-only parameter projection for both roles,
including overlapping names, names shared with result columns and
heterogeneous settings. Witness the promised programmatic value
preservation. Update the old sweep print wording at
`inst/design/contracts.md:1009–1016` for M4.

### F8. T-D3 contradicts M4 on labels and understates the binding impact (Type 1, medium)

The same pair cannot always have the same full label in every grid and
also lengthen its label only when the grid has a prefix collision.
Generated labels originate on the public strategy helper, rectangular
input and crossed-grid routes. The session grid hash excludes labels,
but the stored grid binding includes them. Changing labels alters that
binding when an otherwise identical session is republished. See
`dev/audit/ws11a/round3/README.md:235–242`,
`dev/audit/ws11a/round3/cut_draft.yml:36–40,375–384`,
`R/param-grid.R:67–100,344–387`,
`R/walk-forward-identity.R:160–164`, and `R/walk-forward-grid.R:17–31`.

**Close by** specifying stable base labels and grid-local disambiguation.
Exercise all generated routes, a controlled shared-prefix case,
author-named grids and named additions. Compare unchanged execution keys,
seeds, selections and IDs on fixed pairs and verify the resulting grid
binding on save and reopen. Keep M1 on the shared public table boundary
and assert both `ledgr_results()` and `as_tibble()` get the same typed
columns and correct IDs, including empty results, without new I/O
(`R/backtest-results.R:1201–1244,1350–1359`).

### F9. T-F1 cannot establish its read and economic claims with the named controls (Type 1, high)

The shared hooks count selected functions and rows returned by the
decoder. They cannot see a direct score, grid or run query or detect a
connection left open. The proposal's current proof map drops the three
preparation outcomes on a verified copy. It also treats the debug
comparison as before/after economics evidence, although that tool
compares debug off and on. T-F1's one-proof pass criterion turns a
measurement escalation into a gate. See
`dev/audit/ws11a/round3/probes/common.R:8–17,38–75`,
`dev/audit/ws11a/round3/cut_proposal.md:135–147`,
`dev/audit/ws11a/round3/cut_draft.yml:413–431`, and
`inst/design/rfc/rfc_inspection_reporting_api_v0_2_3_synthesis.md:290–305`.

**Close by** recording matched public calls against the pinned base and
candidate with fixed inputs and comparing stored identities, fills, equity
and selection separately from the debug comparison. Instrument or inspect
the actual query boundary with positive controls for forbidden reads and
compare live and reopen paths. Exercise copied-file empty, unavailable
and present preparation answers, unchanged bytes and handle release.
Record cold and repeated time, memory, proof and decoded-versus-used counts,
and price the eager table on the existing Cut 55 1,000-candidate workload.
Route extra overview work to WS3 and WS9 as accepted. Retain the contractual
no-I/O and no-unrelated-read gates, and include the practical local pkgdown
build with the package checks (`inst/design/contracts.md:4257–4273`).

### F10. The register needs the actual dependencies and review points (Type 2, high)

T-C2 must land after native cut 3 under M6. T-F1 depends on T-C2, so the
native cut's arrival before WS11a close is mandatory in this draft.
The conditional rerun wording and the terminal workstream's sole
workstream edge from B obscure that order. Parallel sequencing also
describes the tracks as disjoint despite the shared public help,
registrations and contract edits. The cut register confirms Cut 56 is
closed and the third native boundary remains open. See
`dev/audit/ws11a/round3/README.md:246–267`,
`dev/audit/ws11a/round3/cut_draft.yml:41–48,66–85,292–296,413–416`,
`dev/audit/ws11a/round3/cut_proposal.md:185–197`,
`inst/design/ledgr_v0_2_3_spec_packet/tickets.yml:11995–12009`, and
`inst/design/rfc_cycle.md:284–295`.

**Close by** encoding the native prerequisite and every A–E completion
and review edge needed by F. Put final acceptance evidence on the
post-native integrated tree. Have the maintainer choose the track order
in the register, with an owner for each shared integration point and
close review before downstream work relies on it. Reconcile contract,
NEWS and help ownership with those review points.

T-E1 fits the direct-repair route. The installed metric classifier
reproduced the raw `subscriptOutOfBoundsError`, and the warm-up correction
follows `#contract-execution-walk-forward-folds` and the single history
start in `inst/design/contracts.md:443–449`. Require the public witness to
assert `ledgr_walk_forward_metric_class_invalid` and the eligible names
using `R/walk-forward-selection.R:103–130,141–153`.

Installed checks used `E:/ledgr-tmp/ws11a/lib` and created no experiment
stores. They exercised the metric classifier, representative generated-grid
entry points and the grouped-only version check. Copy, corruption and
end-to-end assertions above are requirements for the revised cut evidence.
