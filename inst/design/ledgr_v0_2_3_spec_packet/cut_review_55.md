# Cut 55 · Independent review of revision 1

Role: record, independent ticket-cut review for v0.3.0
Status: under review. Provisional pending maintainer acceptance of the framing and response together.
Authority: Codex drafted the brief for the maintainer under [Briefs](../rfc_cycle.md#briefs). Only [tickets.yml](tickets.yml) sequences work. No implementation authority.
Reviewer: fresh Codex session `cut55_review`, 2026-12-22

**CHANGES_REQUIRED · Type 1 coverage and inputs, then Type 2 grouping and choices.**

Reviewed `release/v0.3.0` at `df69f65bb4643c331c1ea57c537347d54ce84520`
with the working design and `dev/spikes/inspection_cost`. Ticket SHA-256
`981dfea2284b9a82c67d869c524de683901accb53f636a7bd5190f4310287858`.
Line references use that draft. I checked who owns each accepted requirement
and whether the proposed evidence detects failure, then challenged the
switches, storage owners and review points.

## F1 · High · Type 1 · Detect the loss of a whole recorded test

LDG-3408 preserves candidates without metrics and LDG-3412 tests a missing
linked run after failed scoring (`tickets.yml:27109–27136,27265–27283`).
Neither requires a witness independent of the surviving evaluations that a
test took place. A recipient can mistake a committed test whose evidence
disappeared for a failed invocation that never returned a test.

I used the [study fixture](../../../dev/spikes/inspection_cost/fixtures.R)
with `trial(s, 4L)` and the in-memory scoring trap from
`tests/testthat/test-native-selection.R:101–117`. The package published a
FAILED fold with a selection time, 36 train rows and nine test rows. On a
verified copy I deleted the nine test rows. Open and both by-ID readers
succeeded. All three still succeeded after deleting the linked run.
The verifier derives tests from scores and requires them independently
only on DONE and PARTIAL folds (`R/walk-forward-inspection.R:569–584`).
The writer already distinguishes a failed invocation from a returned test
by when it sets `selected_at_utc` (`R/walk-forward.R:745–762,798–819,875–900`).

At WS105 bind the expected test independently at fold scope. Verify links
from evaluations even when a metric is absent. Separately remove the whole
test evaluation and its metrics after failed scoring, with and without the
run. Require `ledgr_walk_forward_evidence_invalid` before strict reads or
extraction expose results. Retain the intact failed scoring case, the
training-only invocation failure with an intended run ID and the lawful
none fold. Repeat after WS107. This protects the
[fold lifecycle](../contracts.md#contract-execution-walk-forward-folds)
without requiring a run for training or fabricating a metric.

## F2 · High · Type 1 · Verify the grid against the requested session

LDG-3412 checks the full pair set against the header and training pairs
against that set (`tickets.yml:27254–27276`). If the header's grid hash
and members come from the same wrong session, both checks can pass. On one
synthetic snapshot I ran `trial(s, 4L)` and `trial(s, 6L)`. I replaced the
first header's `param_grid_hash` with the second's and used the study's
`publish()` with the first ID and the second admitted map. Its `read_grid()`
returned six pairs for the four-pair ID. Ordinary open returned the original
90 scores. Every training pair was still present. A copy with no scores has
even less independent evidence. This demonstrates a limitation of the
[prototype](../../../dev/spikes/inspection_cost/core.R#L43-L71), before the
new reader exists.

Have LDG-3404 supply a check of the stored session envelope against the
requested ID and LDG-3411–3412 use it on the explicit read. The identity
already binds the grid hash (`R/walk-forward-identity.R:194–225,228–254`).
Use the recorded version and policies. Current open checks the snapshot and
metadata markers (`R/walk-forward-inspection.R:391–400,455–492`). Neither
check proves that association. Plant the coherent superset substitution,
including on an empty-score session, and require a classed refusal.
Keep labels and admission order outside identity. Exercise repeated labels
across sessions or folds, since ordinary grid construction rejects duplicate
labels within one grid (`R/param-grid.R:223–234,279–281`). No ordinary
reader needs grid payload. This covers [native §13](../rfc/rfc_native_representation_v0_2_3_synthesis.md#13-portable-walk-forward-grids)
and [execution identity](../contracts.md#contract-execution-identity).

## F3 · High · Type 2 · Settle tied selection before switching identities

The draft spots the risk and requires a return on a changed winner
(`tickets.yml:11848–11865,26966–26972`). Its first independent WS103 review
is after run publication and reconstruction move (`tickets.yml:13729–13736`).
The accepted [grid proof](../rfc/rfc_native_representation_v0_2_3_synthesis.md#13-portable-walk-forward-grids)
requires unchanged selections. The key itself includes the schema version
and component hashes and decides every exact optimum by radix order
(`R/walk-forward-identity.R:44–55,77–89`,
`R/walk-forward-selection.R:169–181`). A passing finite set of ties cannot
establish that property across changed key spaces.

I changed only the candidate schema constant from v4 to v5 in memory on
the current writer, using separate new stores. With the study's bars, folds,
seed 42 and SMA 2, I crossed integer `k = 1:8`. When close exceeded the
average the target was one below price 14 and `k` otherwise, zero on the
remaining decisions. All eight first train Sharpe values were
9.16515138991168. All eight second values were missing. The first selection
and fallback changed from 2 and 2 to 3 and 3. Final second-window equity
moved from 1,002.50 to 1,003.75. The strategy drew no randomness.
This isolates sensitivity to ordering. It predicts no particular winner
for the final writer.

Record the maintainer's cross-version tie disposition before the live
LDG-3404 switch. Distinguish the accepted identity change, strict optima,
determinism under grid reorder, the actual pair carried to the next fold
and per-pair parity on a fixed calendar and execution seed. Document the
economic consequence wherever the disposition permits changed selections.
Keep the single writer and the WS103 Type 1 integration review. Any new
selection rule needs its own decision before dependent storage changes.

## Other coverage and limits

Keep WS102's independent census and old-store control before identity work.
WS103 owns run records and shared projections. WS104 keeps D3's sequence
owner, selective read and explanation change together under
[fold evidence](../contracts.md#contract-persistence-fold-evidence).
WS105 owns completion across both evaluation routes. WS106 keeps detached
alternatives and first-audit rollback with their writers. WS107 owns
atomic session replacement and explicit grid reads. WS108 owns integrated
qualification. Retain natural evaluation keys pending the priced probe and
the stated Type 2 return before any compact reference. Preserve the later
snapshot, WS11a and WS11b boundaries and the fresh H1 gate.

Windows x64, R 4.6.1, DuckDB 2.0.1, UTC, internal debug off. The checked
WS101 installation at `b41c7aee` has no Git diff to the reviewed commit in
`R`, `src`, `DESCRIPTION` or `NAMESPACE`. I ran `Rscript --vanilla` with
the absolute study `check.R` path, then with `gut`. All three CSVs matched.
Reversing the links failed on cash alone, including 986 to 1,000 at
sequence 26. The checker reported unchanged package scope both times.
The additional probes used disposable stores and process-local changes.
I read the scale observations and did not rerun the scale suite, H1 or
package checks. The study cannot certify the future production reader,
transaction or resource limits.
