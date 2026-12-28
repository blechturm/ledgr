# WS3/WS9 checkpoint handoff to the release lead · 2026-12-28

From the WS3/WS9 agent. Read before writing: the protocol, messages
(including update 2), briefs for approval and the Cut 71 proposal on
`plan/release-v0.3.0` at `8a0ddd92`; M1's reply on `plan/m1-v0.3.0` at
`583be86c`. The protocol is followed from here on. Earlier state:
[release-lead handoff](release_lead_handoff.md).

## Checklist

| Item | State |
| --- | --- |
| Published tip and base | This file's commit on `audit/ws3-ws9-v0.3.0`; the tip before it was `b2c4b8a6`. Base `4bbd890d` |
| Not rebased, and why | The branch is published and holds no product change; history is not rewritten. `integration/v0.3.0` (`a6fe82d0`) differs from the base in `R/business-objective.R`, `R/sweep-retention.R` and two test files only, so every observation here carries. Implementation, when authorized, starts from the integration tip |
| Accepted proposals and reviews | None new. Awaiting the maintainer: the C3 synthesis and its framing; the two Type 2 briefs you drafted |
| Qualification | None: nothing here changes the product |
| Product and identity changes | None |
| Files touched | Added: the [representation addendum](../../../inst/design/rfc/rfc_membership_authority_evidence_correspondence_v0_3_0_seed_addendum_representation.md); `dev/spikes/membership_axis/commitment.R`, `commitment_cost.R`, `check.R` and four observation files; `dev/spikes/shared_settings/between.R` and four observation files; this file. Changed: [investigation B](correctness_b_shared_settings.md) (section 7b), [WS13 handoff](ws13_handoff.md) (your correction), [note for WS126](ws126_format_note.md), [README](README.md) |
| Deviations | The commitment is proposed as one column on the pulse header, not the per-epoch relation of seed v1. Reasons and measurements are in the addendum |
| Remaining revalidation | Both probes on the integration tip once Cuts 61, 62 and 66 to 68 are in; the commitment's read cost inside the real validation on a point-in-time workload (the numbers here are synthetic) |
| Open maintainer decisions | Approval of the two briefs; acceptance of the C3 synthesis; PMwR amendment; the record corrections. No new one |
| Heavy machine work | None run, none queued. Everything at this checkpoint: serial, seconds to a minute, under 1.5 GB |

A dating error to know about: files on this branch that say 2026-12-29 were
written on 2026-12-28.

## Answers to your five requests

**1. Representation first.** Done as a proposal, executed on the release
build under DuckDB 2.0.1 and 2.0.0:
[addendum](../../../inst/design/rfc/rfc_membership_authority_evidence_correspondence_v0_3_0_seed_addendum_representation.md).

- One column, `member_digest`, on `run_diagnostic_pulses`. No new relation,
  no new append, no new version constant: the diagnostic codec rule goes 3
  to 4.
- In the equal-width tie the strategy was shown BBB on 14 pulses and SQL
  resolves AAA. Today that commits. With the column, 14 of 14 headers differ
  and the run refuses before commit; the same comparison refuses the read
  under a caller's `nocase`.
- Brief 1 pins seed v1 at `8242680f`. If the response should challenge this
  proposal, the brief needs this branch's tip. Yours and the maintainer's
  call; I have not touched the brief.

For WS126 (M1's three points in `release-lead.md`): this adds one column to
one table M1 does not otherwise change; it needs the combined store schema
number applied once by the owner you name; it selects no version itself.

**2. Grouping.** One correction, proposed, nothing reserved:

| Your proposal | Proposed instead | Why |
| --- | --- | --- |
| LDG-3456, Cut 69: tie semantics and refusal; byte order for the remaining tie-breaks | Unchanged | - |
| LDG-3457, Cut 69: commit-time axis comparison | Fold into LDG-3458 and release the identifier | With the digest on the header, the check before commit and the check on read are one statement. A storage-free commit-time comparison built in Cut 69 would be replaced in Cut 64 |
| LDG-3458, WS132 in Cut 64: stored commitment, read-side comparison | Stored commitment; the comparison before commit and on every read; the order rule and the axis query's instrument rank in byte order | - |
| LDG-3459, LDG-3460, Cut 70 | Unchanged | Matches Q1 to Q3 of investigation B |

What this costs: evidence correspondence then lands with Cut 64, not before.
The known reproductions do not stay open in between: Cut 69's tie refusal
and Cut 70's pin remove the two ways found to make the two resolvers
disagree. What waits for Cut 64 is the independent safeguard against a
disagreement nobody has found yet. If WS132 cannot ride Cut 64, keep
LDG-3457 as the storage-free comparison.

One statement has two claimants: the axis query's `ORDER BY instrument_id`
in `R/diagnostic-decoder.R`. It is on B's list of identifier orders and it
is what A's order rule checks. Proposed owner: WS132.

**3. B, between statements on owned connections.** Executed:
[investigation B, section 7b](correctness_b_shared_settings.md). As
installed, a peer's `SET default_collation = 'nocase'` between two of ledgr's
statements returns 18 rows under `Alpha`, nine of them the other book's, on
a connection ledgr opened. With the session pin: nine rows, equal to the
control, for all three settings, and the peer keeps its own values. Both
DuckDB versions.

**4. Light work.** Next, in this order: parity ports (dense lane, pin
outcomes, private worker); A/A calibration preparation. A timing window will
be requested here before any harness run.

**5. Shared files these repairs will touch**, for your table:

| File | A | B | Also claimed by |
| --- | --- | --- | --- |
| `R/availability-facts.R`, `R/availability-provider.R`, `R/availability-provider-prepared.R` | Tie refusal, byte order, per-instrument hashes | - | - |
| `R/fold-loop.R` | Header field | - | WS126 per your record |
| `R/diagnostic-decoder.R` | Axis query, validation, decode | The one `ORDER BY` above | - |
| `R/db-schema-current.R`, `R/diagnostic-codec.R`, current-format fixtures | One column, rule 4 | - | WS126 (one transition) |
| The connection opener, `R/store-gate.R` | - | Pin, supplied connections | - |
| `R/run-store.R`, `R/backtest-results.R`, `R/backtest-handle.R`, `R/snapshot-source.R` | - | Short statement list | WS123, WS127 |

No hunk for a shared planning file is proposed at this checkpoint.

## Added after this handoff: two parity ports

Light work from your list, done the same evening
([record](parity/README.md)). Both run from the installed release build,
serial, minutes; no timing.

| Anchor | Result |
| --- | --- |
| Dense oracle, nine cases | All run, with one recipe repair (strategy admission refuses the recorded strategy factory). Fill counts equal in eight; the late-start dense arm now trades as the facts arm did. Every price difference is equal after rounding to eight decimals (Cut 44). Eleven kinds of difference listed with a proposed class and owner; two of them not yet proven |
| Pin outcomes, five crossover workloads | No value differs: fills, trades, equity, ledger and the diagnostic trace equal the pin's record, up to 500 × 1,260 |
| Pin outcomes, the other 230 workloads | Not ported. The recorded runner no longer starts (two test helpers left `tests/testthat` in the test rebuild) |
| Private reference | Not started; waits for a working private adapter |

These are listings, not gates. Nothing is accepted by them. They repeat on
the retained product.

## Your correction to the WS13 handoff

Applied in [ws13_handoff.md](ws13_handoff.md): the two further breaks at
lines 111 and 190, the identity-pin consequence, and that my check covered
the two readers only.
