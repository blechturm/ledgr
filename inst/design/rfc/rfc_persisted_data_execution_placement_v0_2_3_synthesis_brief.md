# C3 placement RFC: the synthesis brief, as given

RFC stage 7 brief. **Agent-drafted, retained outside the repository until
2026-12-29.** Written by the seed author (Claude, Fable 5.2) because the
maintainer authorized an independently authored synthesis and supplied no
brief text. Published here at the maintainer's request so the framing can be
confirmed before Stage 9 acceptance. Under the brief rule, the synthesis it
produced stays provisional until that confirmation.

Two texts follow, each byte for byte as it was handed to the synthesis
author (Codex): the brief, and the later request to apply the final
review's patches. Nothing in them was edited for publication.

## 1. The brief (`c3_synthesis.md`)

````markdown
# Brief: C3 decision synthesis

**Drafted by the seed author (Claude), not by the maintainer.** The
maintainer authorized an independently authored synthesis on 2026-12-29 and
supplied no brief text. Under `inst/design/rfc_cycle.md` ("Briefs") the
synthesis this produces is provisional until the maintainer has reread this
brief and the synthesis together and accepted the framing. Say so in the
synthesis header.

## Mode

Decision synthesis (RFC stage 7).

## Question

What does ledgr bind about where work on persisted data runs, between R and
DuckDB, and what does it deliberately leave unbound?

Weigh the two seeds against the two independent responses and the
maintainer's recorded decisions. Choose. Record what was rejected and why.
You are free to disagree with how the seed author disposed a finding; if you
do, say so and bring it to the maintainer instead of silently following
either side.

## Non-negotiables

- The maintainer's decisions in
  `inst/design/rfc/rfc_persisted_data_execution_placement_v0_2_3_maintainer_decisions.md`
  (both rounds) bind you. Do not reopen them.
- No production placement migration, new execution path, new governance
  system or new release gate follows from this RFC.
- The two correctness findings are separate release obligations. C3 design
  closure closes neither.

## Required reading

In `inst/design/rfc/`, all with the prefix
`rfc_persisted_data_execution_placement_v0_2_3_`: `seed.md`, `response.md`,
`response_review.md`, `seed_v2.md`, `maintainer_decisions.md`,
`seed_v2_review.md`, `seed_v2_review_dispositions.md`. The executed evidence
under `dev/spikes/persisted_data_placement/` (including `response/` and
`review_3_5/`). `AGENTS.md`, `inst/design/rfc_cycle.md` (stages, "Open
questions vs future obligations", "Post-synthesis horizon entry pattern"),
and the pipeline entry `persisted-data-execution-placement` in
`inst/design/rfc/README.md`. Check load-bearing claims against the source
under `R/` and cite file and line.

## Logistics (not framing)

- You wrote both responses and did not write either seed. You are the
  synthesis author by the cycle's rotation rule.
- Write
  `inst/design/rfc/rfc_persisted_data_execution_placement_v0_2_3_synthesis.md`.
  Follow the shape of recent accepted syntheses in that folder (for example
  `rfc_native_representation_v0_2_3_synthesis.md`): header with role, status
  and provenance; bound decisions; what is rejected; contracts to amend on
  implementation; open questions promoted to the spec cut; future
  obligations and routes. Keep it as short as the content allows.
- Do not edit any other file. In particular do not edit the RFC index,
  `decisions.md`, contracts, the macro plan, tickets, the seeds, the
  responses or the decisions record: routing happens after the maintainer
  accepts. Do not commit or push. Do not touch other worktrees.
- No execution is needed. If you run anything, keep it small and serial, use
  only the installed builds under `../ws3-ws9-env/`, and write nothing
  outside `dev/spikes/persisted_data_placement/`.
- Final message: the synthesis path, the decisions you bound, anything you
  rejected from the seed author's dispositions, and anything you believe
  still needs the maintainer.
````

## 2. The patch request after the final review (`c3_synthesis_patches.md`)

````markdown
# Request to the synthesis author: apply the final review's patches

You wrote `inst/design/rfc/rfc_persisted_data_execution_placement_v0_2_3_synthesis.md`.
An independent Type 1 final review returned PASS_AFTER_PATCHES. It is at
`inst/design/rfc/rfc_persisted_data_execution_placement_v0_2_3_final_review.md`.
Read it in full.

Under `inst/design/rfc_cycle.md` ("Final review scope"), patches found at
final review go in place on the synthesis, with a revision note. A final
review opens no design space and neither do its patches.

Please, as the synthesis author:

1. For each of FR1 to FR5, decide whether you agree. Where you agree, make
   the smallest in-place patch to the synthesis. Where you disagree, change
   nothing for that finding and say why in your final message; the
   maintainer decides.
2. Add one dated revision note near the header listing which findings were
   patched.
3. FR4: the brief file is outside the repository. Refer to it as the
   agent-drafted synthesis brief kept outside the repository, or as you see
   fit; do not copy it into the repository.
4. FR6 was for the seed author and is already patched in seed v2. Leave
   seed v2 alone.

Do not edit any file other than the synthesis. Do not edit the final review,
the seeds, the responses, the decisions record, the RFC index, contracts,
plans or tickets. Do not commit or push. No execution is needed.

Final message: for each of FR1 to FR5, "patched" or "not patched, because".
````
