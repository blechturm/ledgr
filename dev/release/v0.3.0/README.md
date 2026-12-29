# v0.3.0 release coordination

Role: release lead record (Claude, appointed by the maintainer 2026-12-28).
Branch `plan/release-v0.3.0`. Authority: the [macro plan](../../../inst/design/ledgr_v0_2_3_spec_packet/macro_plan.md#remaining-order)
and [tickets.yml](../../../inst/design/ledgr_v0_2_3_spec_packet/tickets.yml).
This file reports and coordinates; it decides nothing the maintainer owns
and registers nothing. Protocol for the specialists: [coordination.md](coordination.md).

## 0. Decisions since the first record (maintainer, 2026-12-28)

| Decision | Implemented |
| --- | --- |
| Register Cuts 66–68 | On `integration/v0.3.0` at `6ee0b7b0`, after a final collision check |
| Establish `integration/v0.3.0` with the accepted M1 history | `d86b753e` merges `plan/m1-v0.3.0` `ca5462f6`, which already contains release `4168ab82` and integration `346216d7`. Additive only: 29 design files, 2,906 lines added, none removed. Product files identical to `346216d7` |
| A4: commit-time verification plus stored per-epoch commitment; A6: rebuild, no inference | Recorded; the membership RFC response brief drafted for approval ([briefs](briefs_for_approval.md)), representation first |
| WS132 inside Cut 64; Cut 69 / WS131 / LDG-3456–3457; WS132 / LDG-3458 | Supported, pending RFC acceptance and WS126 feasibility. Not registered |
| B4: prefer a derived, session-pinned connection for caller-supplied connections; B5: focused Type 2 first | Brief drafted ([briefs](briefs_for_approval.md)); Cut 70 / WS133 / LDG-3459–3460 provisional |
| Certification amendment; lint stays blocking with one later mechanical cleanup | Amendment being drafted; cleanup scheduled after integration of the affected surfaces |
| Terminal fixture migration, floor runner, diagnostic run, identity-transition ticket; TTR guard | [Cut 71 proposal](cut71_proposal.md), WS134 / LDG-3461–3463, for review and registration |

## 0a. Checkpoint 3 (2026-12-28, after fetching `plan/m1-v0.3.0` `583be86c` and `audit/ws3-ws9-v0.3.0` `b2c4b8a6`)

| Item | State |
| --- | --- |
| Type 2 briefs | Approved as operative. Both responses are running in fresh Codex sessions on the integration build `a6fe82d0`; the membership response answers representation first |
| Cut 71 | Registered on `integration/v0.3.0` `192d5511`. LDG-3461 and LDG-3462 are in implementation (Claude) on `fix/ws134-ws13-prep`. LDG-3463 is not authorized |
| Cut 66 | Implemented (`995b85bb`); Type 1 close review running |
| **Machine queue** | **Held by M1** through WS122's build and check, then WS124's full qualification. M1 announces the release of the slot. Waiting behind it, in order: Cut 66 final round; Cut 71's diagnostic fixture run and floor witness; integrated checks |
| **Cut 64 feasibility** (M1) | WS126 can carry a second, independently reviewed workstream if A's accepted design needs storage and is ready for one integration. Shared surfaces: schema, store gate and current-format marker; persistence fixtures (`schema-current-golden`). Q3 does not depend on A's representation. **Release lead decision:** WS126 applies the one combined format marker, version set and golden fixtures after both deltas are known; WS132 owns its own DDL, codec, validation and evidence. Neither selects a version alone |
| **Windows** (M1) | M1 takes technical ownership through WS123 preparation. New evidence: a matching unfinished retry can also escape failure recording. M1 asks for a separate bounded binding obligation, decided at the WS123 checkpoint. Maintainer decision below |
| **C3** (WS3/WS9) | Synthesis (Codex) and final review (PASS_AFTER_PATCHES, patches applied) exist. Both stay provisional because their briefs were agent-drafted. Awaiting the maintainer's acceptance of framing and synthesis; then the lead routes the obligations |
| WS3/WS9 measurement | A draft protocol for the matched v0.2.2 comparison gives identical fills and final equity on both builds. It needs maintainer review. Runner ports continue |
| Private adapter on schema 136 | Needed for private parity and real-data cells. It breaks on the removed `provenance` argument (WS11b E3). Repository authorization is a maintainer decision below |

## 1. Branch state (fetched 2026-12-28, verified)

| Branch | Tip | What it holds |
| --- | --- | --- |
| `release/v0.3.0` | `4168ab82` | Cuts 1–58 closed and integrated; revision 66 |
| `integration/v0.3.0` | `7e4f1d81` | **Common integration baseline:** release + accepted M1 history (Cuts 59–60) + registered Cuts 61–62 and 66–68 |
| `integration/m1-v0.3.0` | `346216d7` | Accepted M1 integration: Cuts 59–60 on the Cut 58 product. **Not yet in release** (release is not its ancestor) |
| `plan/m1-v0.3.0` | `583be86c` | M1 register: Cuts 61–62 registered (open); WS11b coordination |
| `plan/m1-cut61`, `plan/m1-cut62` | `f9aa2f1e`, `fc668128` | Accepted cut proposals and reviews |
| `audit/ws11b-v0.3.0` | `b31d7ce8` | WS11b accepted synthesis, Cut 66–68 drafts, C10 material, WS13 notes |
| `audit/ws3-ws9-v0.3.0` | `b2c4b8a6` | C3 to Stage 6 and focused review; correctness investigations A and B; campaign revision 2; WS13 handoff |
| `fix/m1-ws122`, `fix/m1-ws124` | reported `8237bf58`, `61ce108a` | **Not published.** Treated as reported only |
| `fix/ws128-presentation` | `995b85bb` | Cut 66 implemented (Codex); Type 1 close review running; final-round qualification queued |

## 2. Where each piece of work stands

| State | Work |
| --- | --- |
| Accepted design, ready for registration approval | WS11b Cuts 66–68 (reviewed: [dispositions](https://github.com/blechturm/ledgr/blob/43d4463b/dev/audit/ws11b/cuts/cut_review_dispositions.md)) |
| Integrated and closed | Cuts 1–58 |
| Closed, awaiting integration into release | Cuts 59, 60 (on `integration/m1-v0.3.0`) |
| Implemented, technical review passed, qualification pending (unpublished) | WS122 (Cut 61), WS124 (Cut 62) |
| Registered, not started | WS123 (Cut 61, after WS122 closes) |
| Accepted, reserved, not registered | Cut 63 WS125, Cut 64 WS126, Cut 65 WS127 (M1); Cuts 66–68 WS128–130 (WS11b; drafts under independent coverage review) |
| Direction accepted, design open | Correctness A (membership precedence), correctness B (shared DuckDB settings), C3 synthesis (blocked on the Roaring decision) |
| Prepared, awaiting maintainer decision | PMwR amendment, campaign revision 2, baseline record corrections |
| Accepted, preparation only | WS12 (R2, Diátaxis, P4, WS11a/WS11b handoffs), WS13 amendment and blockers, C10 recording |
| After freeze only | Lake rebuild, definitive performance records, final executable documentation, cold read, rehearsal, certification, publication |

## 3. Critical path

```
A RFC (representation first) ─► Cut 69 (A ties, commit check) ─┐
                         └─► WS132 (A commitment) ─┐            │
B route ─► Cut 70 (B pin) ─────────────────────────┤            │
Cut 62 ─► Cut 63 ──────────────────────────────────┴─► Cut 64 (one format transition) ─► Cut 65 ─► integrated candidate
                                                                         │
Cut 61 WS122 ─► WS123 ─► Cut 68 (P5) ───────────────────────────────────┤
Cut 62 ─► Cut 67 (P1) ──────────────────────────────────────────────────┤
Cut 66 (P3, P2), independent ───────────────────────────────────────────┤
                                                                         ▼
          definitive WS3/WS9 campaign (≈14 h machine) ─► material findings ─► FREEZE
          ─► lake rebuild ─► frozen-build records + WS12 executable docs + cold read
          ─► rehearsal ─► certification ─► approval ─► publish
```

The path is set by correctness A and B, not by the M1 cuts already in
flight. Cut 64 changes the stored format and voids every persisted
measurement before it. If A needs a durable change, it must ride with
WS126 in one transition. So A's representation decision gates Cut 64,
and Cut 64 gates the definitive campaign.

## 4. Can run in parallel now

| Work | Owner | Machine |
| --- | --- | --- |
| WS122 then WS124 qualification | M1 | Heavy (full suite, comparison); serialize |
| Correctness A and B Type 2 completion | WS3/WS9 | Light |
| Parity ports, runner repairs, calibration preparation | WS3/WS9 | Light; no timing window |
| Cut 66 implementation (after registration) | WS11b | Light, then one qualification |
| Cuts 67, 68 preparation | WS11b | None |
| WS13 amendment, TTR guard, lint proposal, terminal caller migration, CI policy | Release lead | Light |
| WS12 inventories, R2 dispositions, Diátaxis plan, link and supersession inventory, NEWS inventory, pkgdown investigation | Release lead | Light |

Executable examples, galleries, workflow demonstrations and the cold read
wait for the retained product.

## 5. Before and after freeze

**Before freeze:** Cuts 61–68 closed and integrated; A and B repaired with
installed red/green and independent acceptance; C3 accepted; WS3/WS9
definitive campaign on the retained product with material findings
dispositioned; integrated M1 and WS11b revalidation
([inventory](https://github.com/blechturm/ledgr/blob/b31d7ce8/dev/audit/ws11b/m1_revalidation.md));
WS13 blockers resolved (TTR guard, Windows source binding, lint disposition,
terminal fixture migration).

**After freeze:** one lake rebuild and its store verification; frozen-build
reuse or rerun per the WS3/WS9 invalidation sets, including PMwR; WS12 on
the frozen product (R2, Diátaxis, executed examples, NEWS with P4, cold
read); design and index reconciliation under the playbook; rehearsal;
certification of one commit and archive; promotion and publication.

## 6. Obligations that existing evidence discharges

| Obligation | Evidence | Remaining |
| --- | --- | --- |
| WS11b six workflows and export inventory | WS11b accepted synthesis | Repeat after M1 (inventory above) |
| Terminal fixture replacement fields | [WS3/WS9 WS13 handoff](https://github.com/blechturm/ledgr/blob/173cff96/dev/audit/ws3_ws9/ws13_handoff.md) §1 | Run on the committed candidate |
| Cut 58 read-boundary counts, staged-copy referral, append cost | WS3/WS9 reusable column | None |
| Lint comparison | [certification.md](https://github.com/blechturm/ledgr/blob/b31d7ce8/dev/audit/ws13_prep/certification.md) | Policy decision only |
| C10 boundary decision | Accepted 2026-12-28; [material](https://github.com/blechturm/ledgr/tree/b31d7ce8/dev/audit/ws11b/c10_acceptance) | Integration of the planning patches |

## 7. Timeline (from 2026-12-29)

Observed throughput: a small cut closes in 2–4 hours (Cuts 59, 60 on
2026-12-27); a six-workstream cut took about 25 hours from registration to
close (Cut 58). One closing qualification (whole suite in both modes,
debug comparison, package checks) takes 3–5 hours of exclusive machine time.
The campaign estimates 14.0 hours of exclusive time in four sittings and
warns of a factor of two.

| Milestone | Optimistic | Expected | Adverse | Driver |
| --- | --- | --- | --- | --- |
| Cuts 59–60 integrated; Cuts 61 WS122 and 62 closed | Dec 29 | Dec 30 | Dec 31 | Qualification queue |
| A4/A6, B4/B5 decided; Cut 70 (B) registered | Dec 29 | Dec 30 | Jan 1 | Four maintainer decisions |
| A RFC accepted (representation first); Cut 69 registered | Dec 31 | Jan 2 | Jan 4 | Focused Type 2 cycle; a third round escalates |
| Cuts 63, 66, 67, 68, 69, 70 closed | Jan 2 | Jan 4 | Jan 7 | Six small or medium cuts; serialized qualification |
| Cut 64 (one format transition, with WS132), Cut 65 closed | Jan 3 | Jan 6 | Jan 10 | Largest remaining change; waits for A's representation |
| Integrated candidate qualified | Jan 4 | Jan 7 | Jan 11 | Merge semantics, revalidation |
| Definitive campaign and findings dispositioned | Jan 6 | Jan 9 | Jan 15 | 14 h machine; a material regression adds a repair and a remeasure |
| **Product freeze** | **Jan 6** | **Jan 9–10** | **Jan 15+** | |
| Lake rebuild, frozen records, WS12 final, cold read | Jan 8 | Jan 13 | Jan 19 | WS12 executable docs; maintainer cold read |
| Rehearsal and certification | Jan 9 | Jan 15 | Jan 21 | Windows and minimal CI; one failure costs a day |
| **Publication** | **Jan 10–11** | **Jan 15–16** | **Jan 22+** | |

With both correctness repairs now in scope, a Jan 5 freeze is unlikely:
the optimistic path freezes on Jan 6. A Jan 10–11 publication remains
possible only on the optimistic path. That needs:
- A4, A6, B4 and B5 decided by Dec 30;
- the A RFC settling representation by Dec 31;
- no third correction round;
- no material performance regression;
- WS12 prepared well enough to finish within three days of freeze.

The expected path is about five days later than the targets.

What shortens it safely:
- decide A4 and B5 first;
- ask the A RFC for the representation answer before anything else;
- run WS12 and WS13 preparation now;
- qualify each cut once, in a serialized machine queue.

Maintainer time on the expected path, about 6–8 hours in all:
- A4, A6, B4, B5, the A RFC acceptance and the PMwR amendment (about 2–3 h);
- cut approvals and closures (about 10 short acceptances);
- the integration and push authorizations;
- the freeze;
- the cold read (half a day);
- certification acceptance and publication.

## 8. WS3/WS9 reconciliation (package `173cff96`)

### Maintainer decisions recorded 2026-12-28

- **Roaring.** The Cut 42 Roaring safeguard is the sole explicit exception
  to caller settings, and keeps its retirement trigger.
- **C3.** Revised Sections 3.5 and 5a are accepted; synthesis and
  independent verification are authorized.
- **Investigation A.** A focused Type 2 RFC is authorized. The preferred
  direction is the order-independent ambiguity rule (§4 of the
  investigation): refuse when two orders of tied declarations give
  different membership.
- **Investigation B.** The session pin is the preferred mechanism, subject
  to resolving borrowed-connection and between-statement risks.

### What the two defects mean for a researcher

- **A, membership ties.** A universe built from two point-in-time
  membership sets that share the same clocks can give the strategy one
  instrument while the committed record shows another. Renaming a set's ID
  can change the universe. Nothing refuses when the two sets have equal
  width.
- **B, shared DuckDB settings.** If another connection to the same file
  changes the default sort order or collation, ledgr can return a reversed
  return series and different drawdowns. It can also match the wrong run ID
  inside one transaction, or flip a decoded membership record.

### Remaining decisions, sorted

| # | Decision | Whose | Recommendation |
| --- | --- | --- | --- |
| A2 | Attribution of equivalent tied declarations | RFC, at acceptance | Cite every tied declaration in byte order |
| A3 | When a future tie refuses | RFC, at acceptance | At construction and seal, as other fact families do |
| **A4** | Commit-time comparison alone, or with a stored per-epoch commitment | **Maintainer, now**: a persistence guarantee that sets the critical path | Both. See below |
| A5 | Carry the commitment in the Cut 64 transition | Release lead | Yes, as a separate workstream inside Cut 64 |
| **A6** | Old records: rebuild, no inference | **Maintainer**, with A4 | Accept; it is already the pre-CRAN rule |
| B1 | Mechanism | Decided (pin) | Pin owned connections, plus Q2 for supplied ones |
| B3 | Scope of statement rewrites (Q3) | Specialist, in review | Short list: ID lookups and the equity and returns time order |
| **B4** | Caller-supplied connections | **Maintainer**: a new public refusal | Refuse on any differing value of the three pinned settings, before effects, and recheck after a strategy callback |
| **B5** | Route | **Maintainer** | Direct reviewed cut. The direction is accepted and the change is a repair with a refusal. Amend the persistence-connection contract in the cut. Independent Type 1 review; a design concern returns NEEDS_TYPE_2 |

**On A4.** The commit-time comparison stops a false record from being
written. Only the stored commitment detects a wrong reconstruction on a
later read, on another connection or engine. That is where research
evidence is rebuilt, and the maintainer's direction asks for independent
evidence there. The format change costs almost nothing if it rides on
Cut 64's bump, which already invalidates every older store. The strongest
alternative is the comparison alone, leaving the read path to the session
pin and to B's refusal. That keeps A off Cut 64's path, but leaves a
residual that needs an explicit disposition. **The cost of choosing both:**
the A RFC must settle the commitment's representation before WS126
implements the transition. I recommend asking the RFC for that answer first.

### Proposed allocation (collision-checked 2026-12-28 against all refs)

| Cut | Workstream | Ticket | Scope | Depends on | Owner |
| --- | --- | --- | --- | --- | --- |
| 69 | WS131 | LDG-3456 | A: tie semantics and refusal at settlement; byte order for the remaining tie-breaks | A RFC acceptance | WS3/WS9 |
| 69 | WS131 | LDG-3457 | A: commit-time axis comparison | LDG-3456 | WS3/WS9 |
| 64 | WS132 | LDG-3458 | A: stored per-epoch commitment, read-side comparison; WS126 owns the version bump (only if A4 = both) | A RFC; LDG-3457 | WS3/WS9, reviewed separately from WS126 |
| 70 | WS133 | LDG-3459 | B: session pin at the one opener; refusal for supplied connections; recheck after callbacks | Maintainer route decision | WS3/WS9 |
| 70 | WS133 | LDG-3460 | B: short list of statement rewrites | LDG-3459 | WS3/WS9 |

These are proposed only, from the specialist's own piece lists
(investigation A §9, B §4); nothing is registered. Cut 64 gains a second
workstream only with M1's agreement.

Sequencing:
- Cut 70 should land before Cut 64 and before the definitive campaign, so
  the format transition and every timing run use the pinned product. Its
  few milliseconds per open belong in the short-book measurement.
- Cut 69 runs in parallel with M1.
- Shared files to coordinate:
  - `R/run-store.R`: WS123 and B's ID lookups;
  - `R/backtest-results.R`: WS127 and B's time order;
  - `R/fold-loop.R`, `R/diagnostic-decoder.R` and `R/output-handler.R`:
    Cut 69, WS132 and WS126.

### Campaign, parity, PMwR

- **Campaign revision 2:** 14.0 hours of exclusive time in four sittings. I
  adopt it as the scheduling basis. Definitive sittings start only on the
  retained product: after Cuts 64, 65, 69 and 70 are integrated, since each
  changes timed paths.
- **Runs now:** the A/A calibration window (one build, harness noise) and
  campaign A's parity ports need no retained product. They can run now, in
  machine-queue gaps.
- **Parity:** three of four anchors need ports before they run (dense lane,
  pin outcomes, private worker). That is agent work and light machine time,
  so start it now. The dense-oracle meaning is already decided.
- **PMwR:** the draft reconciles revision 35 with the bench's actual method
  (PMwR 1.3-1, container clocks, Linux memory).
  - **Recommendation:** accept it after the bench's untimed qualification
    rerun confirms the labels.
  - **Alternative:** direct the bench back to the original clauses. That
    means requalifying on Windows-native clocks, which the bench does not
    support.
  - Only the maintainer can resolve a contradiction between two accepted
    texts. It is not urgent: it gates only the frozen-build PMwR record.
- **WS13 handoff:** taken into WS13 preparation. The terminal fixture's
  two-line replacement was structurally verified by WS3/WS9; the run on the
  committed candidate stays with WS13. The record corrections (mislabelled
  `14252ffb`, session-identity wording, the NEWS pointer) go to WS3, WS12
  and WS13 as listed. They are ordinary reconciliation, not decisions.

## 9. Risks

| Risk | Effect | Mitigation |
| --- | --- | --- |
| A needs a durable representation change | Pulls Cut 64 later or adds a second format transition | Decide representation before Cut 64 is cut; one transition with WS126 |
| B's repair touches broad SQL surfaces | Conflicts with M1 readers and WS11b P1 | Session pin first (it removed all 28 differences in WS3/WS9's control); coordinate surfaces through this record |
| Material short-book regression confirmed | Repair cut and remeasure before freeze | Campaign B and C early; bounded remedy already named |
| Windows source-binding defect | Windows certification red | Fix through WS123; never weaken the refusal |
| Heavy jobs collide | Invalid timing evidence, exhausted memory | One machine queue in [coordination.md](coordination.md#machine-queue) |
| Large final merge | Hidden semantic conflicts | Integrate each closed cut incrementally onto one integration line |

## Checkpoint 4 (2026-12-29; M1 `317e1a38`, WS3/WS9 `b633a6b0`, integration `7e4f1d81`)

| Item | State |
| --- | --- |
| Membership RFC | Response (Codex) REVISE_SEED with a concrete representation: a separate epoch relation, codec 3→4, one store bump. WS3/WS9's own addendum proposes one digest column on the pulse header. Seed v2 reconciles the two, then synthesis. **Critical path** |
| Caller connections (B) | Review REVISE: C2 plus statement-level protection plus init pin with RESET. Awaiting maintainer disposition |
| C3 | Synthesis brief located (outside the repository); final-review brief requested from WS3/WS9, not yet published |
| Cut 66 | Close review PASS_AFTER_PATCHES; implementer applying the five patches. Final round queued |
| Cut 71 | LDG-3461 and LDG-3462 implemented (`32e1d8f1`); CI dispatched on `fix/ws134-ws13-prep` (run 52396784180); diagnostic run and floor witness queued |
| Certification amendment | Revision 2 ready for final acceptance (`91a79df3`) |
| Cut 64 | M1 confirms: the number is fixed at the coordinated Cut 64 review; WS126 applies the integrated marker, version set and golden fixtures; no objection to a separate relation; single rebuild after both changes |
| Machine queue | M1 (WS122 build/check, then WS124) → Cut 66 final round → Cut 71 diagnostic and floor → integrated checks |

## Checkpoint 5 (2026-12-29 00:15) · handover note

Running at handover:
- **Cut 66 final round:** driver logs at `E:/ledgr-tmp/ws128-final2/driver.log`, testing `a2c5219e` (build, check, debug comparison, render check).
- **Membership final review:** clean-context Claude, writing `inst/design/rfc/rfc_membership_authority_evidence_correspondence_v0_3_0_final_review.md` on this branch.
- **Cut 70 coverage review:** Codex, writing `dev/release/v0.3.0/cut70_review.md` on this branch.

Next steps, in order:
1. On a Cut 66 pass: ask the maintainer for close acceptance, merge into integration, mark WS128, LDG-3452 and LDG-3453 complete.
2. Run Cut 71's diagnostic fixture run and floor witness (queued commands in `fix/ws134-ws13-prep:dev/audit/ws134/implementation.md`), then its independent close review.
3. Bring the membership final review to the maintainer (representation decision for Cut 64), then route MA1 to Cut 69 and MA2–MA4 to WS132.
4. Apply the Cut 70 review, then ask to register Cut 70.
5. C3 Stage 9 routing once WS3/WS9 redacts the brief's local paths.
6. Slot M1's WS123 window.

## Checkpoint 6 (2026-12-29 morning)

- **Cut 66 final round** (`a2c5219e`, logs `E:/ledgr-tmp/ws128-final2`):
  - build OK;
  - `R CMD check` Status OK (whole suite, debug on);
  - debug comparison identical (12 workloads, 63 outputs);
  - render check failed on 14 committed vignettes.
- **Render triage:** the same check on the integration base `53b96529`
  without Cut 66 fails on the same 14 files at the same first lines
  (`E:/ledgr-tmp/render-base`). The staleness predates Cut 66: prose
  re-wrapping and printed hashes under the current product and the
  RStudio-bundled Quarto. **Routed to WS12/WS13:** re-render once on the
  frozen product with the release toolchain recorded; the render gate stays
  blocking. Cut 66's own render change (the causal-history header) is
  correct.
- **Cut 66 is ready for close acceptance.** WS124 close is requested.
  C3 and membership Stage 9 are complete.

### Render classification (matched baseline, 2026-12-29)

The same 14 files differ at the same first lines on the integration base
`53b96529` and on Cut 66. Committed and rendered lines are taken from the
check log.

| Class | Files | What differs | Classification |
| --- | --- | --- | --- |
| Line wrapping | corporate-action-cash, custom-indicators, indicators, point-in-time-inputs, research-to-production, walk-forward | Prose re-wrapped | Toolchain: the bundled Quarto/Pandoc wraps differently |
| Typography | ttr-indicators | Straight versus curly apostrophe | Toolchain |
| Environment message | missing-data-and-sessions | "package 'qlcal' was built under R version 4.6.2" | Local library noise |
| Printed snapshot hash | causal-history, metric-contexts-and-conventions | Snapshot hash value | **Substantive, explained:** native snapshot rule 6 (Cut 57, `e8287b3b`, 2026-12-26) postdates those renders' hash lines |
| Printed cost-model hash | risk-and-cost, survivorship-bias | Cost-model hash value | **Substantive, explained:** typed experiment identity (WS103, `2b5a36fd`, 2026-12-26); `risk-and-cost` was last rendered 2026-11-01 |
| New printed line | experiment-store, reproducibility | "Inspect feature preparation with ledgr_run_preparation(…)" | **Substantive, explained:** the recorded-preparation hint added by LDG-3432 (`1cfc24c7`, 2026-12-27) |

Cut 58 deliberately restored unrelated render hunks to keep its diff narrow
(`848fc333`, WS114 re-review F6), so these renders stayed stale. None of the
differences is caused by Cut 66, and none shows an unexplained identity or
economic change. The check reports only the first difference per file, so
the full content is verified at re-render.

**Routing:** WS12/WS13 re-render all public articles once on the frozen
product, with a pinned Quarto and Pandoc version recorded. Each printed
identity must equal the frozen build's own output. No unrelated render is
regenerated now. The render gate stays blocking.
