# Response review for snapshot portability

Role: record, WS11 RFC stage 4, 2026-12-21.
Status: draft response review by Codex, author of [seed v1](rfc_snapshot_portability_v0_2_3_seed.md).
Authority: provisional pending the maintainer's acceptance of the framing and
[Claude Fable 5.2 response](rfc_snapshot_portability_v0_2_3_response.md).
No design, contract amendment, cut or implementation has been approved.

## Disposition

**Carry the challenge into seed v2.** Claude returned `ACCEPT_WITH_CHANGES`
and proposed going straight to synthesis. I agree on explicit source selection
and separating connection acquisition from snapshot access. I disagree that
the write rule is settled. A fresh proof can still be followed by reading the
wrong rows. Even with the correct rows, snapshot verification cannot say which
run artifact caused a discrepancy. Those differences warrant another seed.

The Codex-drafted Type 2 brief asked what must change for a colleague to
rely on a copy, whether the framing was right, what was missing and whether
a better solution existed. It requested independent source and test inspection,
answers to all four questions and a distinction between observed behaviour,
inference, policy and product choices. Claude had read-only tools and the
fresh seed probe output. Codex ran the checks below. Filing changes were
limited to paragraph wrapping and the required draft status label.

## Evidence checked after the seed

Windows, R 4.6.1, DuckDB 2.0.1, installed ledgr 0.3.0 at `b9fa01ad`.
Package sources unchanged at `7b9393cc`. With `LEDGR_INTERNAL_DEBUG=1` and
`callr`, run `Rscript --vanilla dev/spikes/snapshot_portability/probe.R`
and `Rscript --vanilla dev/spikes/snapshot_portability/response_review_probe.R`.
The [original results](../../../dev/spikes/snapshot_portability/probe_findings.md)
repeated. The [stage 4 checks](../../../dev/spikes/snapshot_portability/response_review_probe.R)
use only disposable files. SQL changes below simulate faults, never supported
edits to a sealed snapshot. These are observations on one machine.

| Check | Observed on Cut 50 |
| --- | --- |
| F6, lines 27–54 | Embedded recovery ended at 1,001. Split recovery on the same connection ended at 1,031. The first run then refused with `LEDGR_SNAPSHOT_CORRUPTED` while temporary views remained. Both amounts survived. Reconnecting restored successful embedded recovery. |
| F6, lines 56–80 | A caller's temporary `snapshot_bars` view showed 42 where the main catalogue held 12. Forced verification succeeded on the main store. Recovery persisted 1,031 instead of 1,001, confirmed after reconnect. No sealed row changed. |
| F1/F5, lines 83–108 | After a volume-only edit, separate cold processes returned equity, bar fills, DONE and eight diagnostic rows. Explanation refused with `LEDGR_SNAPSHOT_CORRUPTED` and forced open with `ledgr_invalid_snapshot`. Diagnostic consistency did not establish snapshot integrity. |
| F7, lines 111–138 | Cold recovery of a copy with the original present looked for a nonexistent attached catalogue. After verifying the original and changing only the copy's final bar, recovery of the unverified copy persisted 1,031. The copy had never earned the original's proof. |
| F10, lines 140–174 | After substituting bars and their valid same-ID root, forced open succeeded. List and info reported the replacement root. The reopened run's config retained the original root. |
| F9, lines 177–199 | Changing only the booked fill price and cash delta by SQL left the original equity at 1,001 and the snapshot fully verifiable. Rebuilding from that changed ledger persisted 1,002. This tests the inference behind F9, not an implementation of F9. |

## Findings and dispositions

**F1–F2. Accept the split in rationale.** Current [verification](../contracts.md#contract-snapshot-identity-and-verification)
and [reconstruction](../contracts.md#contract-result-reconstruction) rules
already require source integrity. A changed format and stronger protection
after a successful proof need design decisions. Same-ID registration compares
the supplied execution hash and ID, not the actual source against the stored
root (`R/run-registration.R:102-138`). Avoid the universal claim about every
reader. Saved sweeps and sessions provide useful precedents
(`R/sweep-persistence.R:355-370`, `R/walk-forward-inspection.R:400-403,440-447`).
Keep the [WS11 decision before the repair cut](../ledgr_v0_2_3_spec_packet/macro_plan.md#ws11-portability).

**F3–F4. Accept explicit selection.** Public creation chooses embedded.
The internal split caller explicitly supplies a separate source. Resolve
relative input at creation, then store a stable absolute locator only for
that case. Raw string equality describes the simple fixture but cannot decide
aliases reliably. Saved paths can be relative as well as absolute. Constrain
kind, locator and root at registration, remove both machine paths from
durable run config and retain rule 7 (`R/config-hash.R:28-40`). Recheck
identity pins. A format bump alone proves no parity. Require the current
store gate and a rebuild, with no migration.

**F5 and F8. Accept lazy attachment, qualify the list.** Ordinary equity,
ledger, returns and bar-native fills can use run evidence. Resolve by what
the operation actually consumes (`R/backtest-results.R:1221-1245`).
Session fills need verified calendar rows. Do not silently drop alignment.
Trades currently use the full fills path (`R/backtest-fills.R:188-190`).
Metrics skip recording time (`R/backtest-results.R:205-217`), but check
their completion dependencies. Info decodes stopped diagnostics and list
can decode frozen evidence (`R/run-store.R:893,917-919,1016-1019`,
`R/availability-results.R:68-76`, `R/valuation-summary.R:622-641`).
Make the promised discovery results genuinely independent or explicitly
identify the dependent fields. Keep the existing diagnostic refusals and
[discovery guarantees](../contracts.md#contract-persistence-run-discovery).

**F6–F7. Strengthen.** Require the same catalogue for the envelope, proof,
row reads and intended write target, even on borrowed connections. Qualify
relations or refuse ambiguous bindings before use. Clearing ledgr's own
views alone cannot control caller views. Never drop unrelated caller objects.
The hash qualifies tables (`R/snapshot-hash-sql.R:147-157`), whereas the
runtime view reads unqualified bars (`R/snapshot-source.R:110-133`).
Compare the expected root before returning on a cache hit as well as on
fresh proof (`R/snapshot-verification.R:175-197`). Use the actual source
store as the key. A proof for an original cannot cover a copy.

Connection and run ID suffice only once the row exists. Before registration,
the fact-knowledge check already queries tables, and DONE can return before
the later guard (`R/backtest-runner.R:375-393,419-431`,
`R/availability-provider.R:307-325`). Resolve the intended source before
that check and reconcile any existing record before reuse or replacement.
Preserve [causal admission](../contracts.md#contract-availability-provider-and-timing)
and terminal idempotence. No per-pulse or per-fold hashing.

**F9. Revise.** Skip a redundant write on exact agreement if worthwhile.
For an explicit recovery that writes anything, including an empty or partial
destination, require fresh verification of the actual source and bind the
calculation to those same rows. A failed proof must leave the run untouched.
Do not write a result calculated against a different view before verification.
Preserve the exact valued prefix and distinguish a legitimate empty prefix
from missing evidence. The proposal to write immediately when rows are
absent leaves precisely the recovery case unprotected.

The [recovery API](../../../R/public-api.R) rebuilds projections from the
ledger and bars (`R/public-api.R:137-154`, `R/derived-state.R:65-73,108-119,201-209`).
The ledger is the input authority. A verified snapshot alone does not
prove that the equity was damaged. Keep that trust assumption explicit,
retain run-evidence checks and refuse detected contradictions. No promise
to detect arbitrary coherent rewrites of run data. Requiring fresh proof
at this write boundary would amend the [existing trust limit](rfc_snapshot_verification_policy_v0_2_2_synthesis.md#33-trust-boundary).
The [storage observations](../../../dev/spikes/snapshot_storage/probe_findings.md)
give about 1.1 seconds for forced verification on one local slice. Measure
the comparison and recovery costs separately before deciding.

The public walk-forward path prepares and passes a substrate
(`R/history-prepare.R:109-139`, `R/walk-forward.R:156-173,216,805-815`).
Only the null-substrate branch reaches the older helper, which calls
reconstruction only outside declared sessions (`R/walk-forward.R:1194-1203`).
There is no evidence here of a routine public per-fold rewrite.

**F10–F11. Accept with limits.** Show the registered root in list and info
and flag a mismatch locally without breaking healthy rows. Include source
kind, omit the private locator from list output and expose no new sharing API.
List filters by snapshot and excludes archives by default
(`R/run-store.R:72-95,138-149,871-879`). It cannot certify the entire file,
all studies, distribution rights or safety. Distinguish unavailable source,
mismatched identity and invalid rows with classed, actionable errors. Keep
the current format and diagnostic conditions where contracted. Document any
new public condition (`contracts.md:3850-3853`).

**F12–F13. Keep the controls and defer expansion.** A reachable original
can hide the dependency or fail on a lock. A non-store at the old location
is a useful additional control. Preserve the full WS11 matrix, including
the independent handoff under WS13. The ten-case limit covers a spike's
initial set, not release coverage. No new persisted fill field, duplicate
identity payload, lookup by root alone or repository service.

## Maintainer handoff

- **P1.** Bump the format for explicit source kind, locator and root.
- **P2.** Refuse session fills when required calendar data is unavailable.
- **P3.** Require fresh source proof for every explicit recovery write,
  including creation of missing projections. Keep the ledger as the
  declared recovery input.
- **P4.** Show source kind and local mismatch in existing discovery
  alongside the recorded root, without a file-wide badge.

Review the framing and response together before advancing. P3 changes the
accepted verification boundary and P4 changes public output. No proposal
here changes shipped behaviour.
