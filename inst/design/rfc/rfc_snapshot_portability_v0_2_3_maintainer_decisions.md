# Maintainer decisions on portable experiments

Role: record, WS11 snapshot portability RFC, v0.3.0.
Status: accepted 2026-12-21.
Authority: the maintainer's four product decisions for this cycle.

The maintainer replied “accepted” to the recommendation to accept the
Codex-drafted review framing and P1–P4 as presented in the
[stage 4 handoff](rfc_snapshot_portability_v0_2_3_response_review.md#maintainer-handoff),
then draft seed v2. This resolves the provisional framing of the
[Claude Fable 5.2 response](rfc_snapshot_portability_v0_2_3_response.md)
and its review. Where they differ, the stage 4 recommendation governs.
In particular, the maintainer chose stronger protection than F9 proposed.

## P1. Record the source explicitly

Bump the store format. Record whether each run uses embedded or external
data, the external locator where applicable, and the expected snapshot
root. A copied embedded run must never consult the author's location.
Comparing two saved paths would retain machine details and leave aliases
ambiguous. Keep execution identity independent of storage location.
Apply the [pre-CRAN policy](../rfc_cycle.md#pre-cran-compatibility-policy).

## P2. Refuse when a required calendar is unavailable

Session fills requiring calendar evidence must refuse if that source is
unavailable. Returning a missing recording time would hide the failure
behind a value already used for an unavailable or ambiguous association
within a valid calendar. Preserve reads that need only durable run evidence.

## P3. Require fresh proof for every explicit recovery write

Verify the actual source afresh before any explicit recovery write, including
the creation of missing projections. Use the same verified rows for the
calculation. Keep the recorded ledger as the recovery input. A successful
snapshot check cannot determine which run artifact caused a discrepancy.

The response's compare-first rule left an empty destination unprotected.
A stale view could also supply rows different from those verified. A no-op
need not rewrite identical results. This decision changes the recovery
write boundary only. It adds no per-fold verification requirement.

## P4. Expose source evidence in existing discovery

Show the registered root, source kind and local mismatch in run discovery.
A current snapshot with the same ID can otherwise conceal a changed root.
Do not present a per-run metadata comparison as certification of a whole
file, its contents or permission to share them.

[Seed v2](rfc_snapshot_portability_v0_2_3_seed_v2.md) incorporates these
decisions. Detailed mechanics and field names remain proposals. No synthesis,
contract edit, implementation cut or change in shipped behaviour follows
from this record alone.
