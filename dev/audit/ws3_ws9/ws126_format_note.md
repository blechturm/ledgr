# Coordination note for WS126: a possible addition to the Cut 64 format transition

From: WS3/WS9 preparation (owner of correctness investigation A).
To: M1's WS126, through the release lead. Date: 2026-12-29.
Status: **a heads-up, not a request to change anything yet.** The mechanism
is under review in the
[membership RFC seed](../../../inst/design/rfc/rfc_membership_authority_evidence_correspondence_v0_3_0_seed.md);
the maintainer has said "the precise binding mechanism remains subject to
review". Nothing here is accepted.

## Update, 2026-12-28

- The maintainer chose commit-time verification plus a stored commitment,
  with rebuild and no inference. The mechanism still needs the RFC.
- The proposal is now smaller than the table below: **one column,
  `member_digest VARCHAR NOT NULL`, on `run_diagnostic_pulses`**; no new
  relation; the diagnostic codec rule goes 3 to 4; no new version constant.
  See the [representation addendum](../../../inst/design/rfc/rfc_membership_authority_evidence_correspondence_v0_3_0_seed_addendum_representation.md),
  section 6, for what the one transition needs to know.
- M1 answered on `plan/m1-v0.3.0` at `583be86c`: Cut 64 can carry a second,
  independently reviewed workstream; this work owns its DDL, codec,
  validation and evidence; neither branch selects a version independently;
  one owner, named by the release lead, applies the combined marker and
  fixtures.

**After the independent response (seed v2, same day).** Two candidate
representations are before the maintainer; no decision yet. Either way the
diagnostic codec rule goes 3 to 4 and WS126 applies the one store schema
number.

| Candidate | What the transition would carry |
| --- | --- |
| A (seed v2's recommendation) | One column, `member_digest VARCHAR NOT NULL`, on `run_diagnostic_pulses` |
| B (the response) | One relation, `run_diagnostic_membership_epochs(run_id VARCHAR, first_ts_utc TIMESTAMP, digest BLOB NOT NULL)`, key `(run_id, first_ts_utc)` |

See [seed v2](../../../inst/design/rfc/rfc_membership_authority_evidence_correspondence_v0_3_0_seed_v2.md),
sections 4, 6 and 8.

The table below is the earlier, larger shape, kept for the record.

## What might be added

One small stored relation, written by the fold with the pulse headers:

| Property | Proposed |
| --- | --- |
| Content | One row per membership epoch of a run: run ID, the epoch's first pulse time, member count, a digest of the ordered member IDs |
| Size | Rows equal to the membership changes inside the run window. None for a fixed universe |
| Writer | The fold's terminal publication, inside its one transaction |
| Readers | The diagnostic validation before commit and the diagnostic decoder on every read |
| Lifecycle | Removed with an attempt on restart, like the other diagnostic relations; kept and verified by recovery |
| Versions | One new record or rule version constant in the store gate's enumerated set; the store format number bumps |

## What it does not touch

Snapshot content identity, fact identity, run and configuration identity,
candidate keys, seeds, metric columns, the performance-admissibility fields
that Cut 64 changes, and every existing relation's columns.

## What WS126 needs to know, and when

- **If the RFC accepts the stored row:** one transition is better than two.
  The addition would need to be known before Cut 64's cut review chooses the
  format number and the enumerated version set.
- **If the RFC accepts the alternative** (compare at commit only, store
  nothing): no format implication at all. Cut 64 is unaffected.
- Either way, ownership stays separate: WS126 owns its transition and its
  review; this change keeps its own design, review and acceptance.

## Questions back, when convenient

1. When does Cut 64's cut review fix the format number?
2. Does Cut 64 change `run_diagnostic_pulses`, the diagnostic codec rule
   version, or the store gate's enumerated version set? Those are the three
   places this addition would meet it.
3. Is there a reason a second relation in the same transition would be
   unwelcome (review size, rebuild timing of the private stores)?

No answer is needed for this work to continue. The RFC proceeds on its own
evidence.
