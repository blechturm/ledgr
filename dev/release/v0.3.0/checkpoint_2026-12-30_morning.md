# Morning checkpoint, 2026-12-30

Written 03:25 (machine clock) by the release lead. It replaces the
overnight messages, whose time headers ran ahead of the clock. Nothing here
is a maintainer decision; the five questions are at the end.

## Current state

Cut 64 is reviewed and qualified but not ready for acceptance. The one
authorized Cut 43 gate window gave no verdict, and its data put both
history-read gates outside their limits. The cost is localized to Cut 64's
membership proof in the read paths (WS132, LDG-3458). Nothing was retried
and no repair was written.

For a researcher: a decision-history read on the long-window run takes
about 2.7 s against 2.2 s, and a single decision read 0.87 s against
0.68 s. Runs and full-table reads are unchanged.

## Completed overnight

| Item | Result | Record |
|---|---|---|
| Final candidate | `candidate/v0.3.0-cut64` at `1c07054f8` = qualified tree `ab5e0794d` plus the reviewer's confirmation (a record file) | — |
| WS132 close review confirmation | PASS on all five patch points; the finding 3 witness passes 6 of 6 expectations with the correction; with the two lines reverted, 1 of 6 fails | `dev/audit/ws132/close_review.md` on the candidate |
| q10 on `7bdc7dc8` | Clean: Windows OK, WSL OK, debug comparison identical | `qualification_q10.md` |
| q11 on `ab5e0794d` | Clean: Windows OK, WSL OK, debug comparison identical | `qualification_q11.md` |
| Cut 43 gate window, 00:37 to 01:48 | **Attempt invalid; no verdict.** 160 of 160 slots ok, host clear, power plan restored | `cut43_gate_window_2026-12-30.md` |
| Read-cost localization | Arrives with Cut 64, in LDG-3458's read paths; checked against the code | `cut43_read_cost_check.md` |
| Identity rehearsal on the candidate | Same 25 identity paths as before Cut 64, none added | `identity_rehearsal_cut64.md` |
| Cut 65 amendment | Matches the maintainer's decisions; ready to register after Cut 64 integrates | `cut65_proposal_check.md` |
| Parity table | Fifth independent check holds; corrections applied and read | `parity_table_check.md` |
| Certification tooling | Found missing from the forecast; sized and drafted as a proposal | `ws13_tooling_sizing.md`, `ws13_tooling_proposal.md` |

## The gate result

- **Invalid attempt.** The shared checker refused the record: the two arms'
  stores carried different work labels, although their content is equal.
  WS3/WS9's untimed exercise had run one arm only. The gate script refused
  in turn.
- **For information only, without standing:** six of eight gates inside;
  later history 1.205 and first history 1.133 against 1.05.
- **Where the cost sits:** an R check of every decision pulse's view
  against its committed header (about 0.4 s of 0.46 s on a history read),
  and the proof statement on a decision read (0.19 s, inside its gate).
  The decision read's proof is required by the accepted design (MA3) and is
  not open for repair.
- **A repair may not be enough.** After a complete removal of the per-pulse
  cost the later-history gate would read between about 1.00 and 1.07. The
  diagnostic cannot say where.
- **A measurement gap let this through.** The history read was measured
  against a base once, before review rounds 1 and 2 enlarged the check.
  Neither WS3/WS9 nor the release lead asked for a base comparison
  afterwards.

## Correction to the forecast

The forecast of 2026-12-29 left out the certification tooling. T6 (measured
floors) and T7 (certification workflow, publication workflow, ruleset,
protected environment, rehearsal) are accepted obligations, unregistered
and unimplemented. Guessed size: 82 to 144 agent hours, 35 to 63 review
hours, 8 to 17 hours of attended maintainer time. It touches no product
code and can run beside the product work.

## Running

- **WS3/WS9:** the campaign reuse inventory, with Codex.
- **M1:** idle since its 22:40 handoff. **Needs the maintainer's nudge**
  once decision 3 is taken.
- **WS12, ledgr-bench:** idle; no nudge needed.

## Decisions required

| # | Decision | Recommendation | Strongest alternative | Consequence |
|---|---|---|---|---|
| 1 | The history-read cost | One bounded correction on LDG-3458 for the history read only: per-pulse work becomes work per run of identical views. Independent Claude review, full requalification | Accept the cost as the price of the proof and set new limits for the two history gates | The repair costs about a day and the later-history gate may still land just outside, which returns to the maintainer |
| 2 | A second gate session | Read the two stores as one work (equal snapshot root, 29 of 29 content digests equal) and authorize one session after the repair, its review and the requalification. It starts with a twelve-minute checker pass on two cells; if that fails, the window does not start | Defer the window to the consolidated assessment after Cut 65, WS136 and the lint cut | Deferring lets Cut 64 integrate with its gate obligation open |
| 3 | Cut 65 start | M1 starts Cut 65 on the candidate tree now. Its files (sweep files, `R/evaluation-completion.R`) do not overlap the repair (`R/availability-results.R`) | Keep the deferral until Cut 64 integrates | Starting now recovers the repair day |
| 4 | Certification route | All three parts of the tooling proposal: floors, certification, publication with rehearsal | Floors and certification, with publication by today's playbook for this release; sets aside D9 to D12 and needs a recorded disposition | With all three, publication on January 11–12 holds only if the tooling starts by December 31 and the rehearsal passes first time |
| 5 | Parity | Authorize WS3/WS9's four priced direct comparisons, unread stored values first; decide the unpriced residuals afterwards | Disposition the gaps now from the 63-row map and the current tests | The alternative saves about a day; the release then carries 39 of 118 kinds as stated coverage limits |

## Risks

- **Critical path.** Cut 64 holds up Cut 65, WS136 and the lint cut. The
  clean-path objective of January 4–5 is unlikely. A freeze on January 6–7
  is reachable if decision 3 is approved and the repair is small.
- **Publication date.** It now depends on the certification route as well
  as on the product path.
- **Parity.** No behavioural difference found in five checks. Outstanding
  coverage is 39 of 118 kinds and 75 of 235 workloads; 47 recorded union
  hashes are uncompared, two of them non-empty. The joint Cut 64
  comparison is owed.
- **Unsettled in the localization.** The second instrument's smaller
  increase in the window, and about 0.1 s of the history increase.
- **Owed by the release lead.** The row-by-row source check of the
  certification checklist and the rehearsal runbook, held until decision 4.

## Next milestone

The five decisions; then the repair, its review, the requalification and a
valid gate record for Cut 64, with Cut 65 and the tooling running beside
it.
