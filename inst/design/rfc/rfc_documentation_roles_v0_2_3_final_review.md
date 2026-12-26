# Documentation roles · Stage 8 final review

Stage 8 · Type 1 verification · Claude Opus 5.5, clean context, author of no R2 artifact · 2026-12-26
· at `67b4946a` · [brief](rfc_documentation_roles_v0_2_3_final_review_brief.md)

**Verdict: PASS_AFTER_PATCHES.** The [synthesis](rfc_documentation_roles_v0_2_3_synthesis.md), read
with [M1–M7](rfc_documentation_roles_v0_2_3_maintainer_decisions.md), carries seed v2 and the Stage 4
dispositions faithfully. Its worked numbers and behaviour claims reproduce. M7 leaves some
second-process wording in D2 and open question 3. M6 leaves one live contrary direction. Four
citations are wrong. No design problem was found.

## Findings

**F1. D2 and open question 3 keep separate-process wording that M7 replaces.** M7 replaces only
the "fresh recipient session" sentence. Synthesis L77–L78 still describe a "later visible sender
recipe … in a separate session". L80 says "Receipt itself uses the supplied file". Open question 3
(L247–L248) still names "sender/recipient invocation paths". A single rendered session must create
the file before it can receive it, so these lines contradict M7.
*Patch, synthesis L77–L80:* replace "The article's later visible sender recipe creates … Receipt
itself uses the supplied file." with "In the article's single R session, a visible sender recipe
creates the same fixture. D4 governs how that recipe is placed and shown. The article then closes
every handle, copies the file under a new name, deletes the original and reopens the copy to
recover the same answers (M7). One sentence says a real recipient does this on their own machine.
The article starts no second R process, and receipt reads only the copy." After the sentence
ending "identical file bytes" (L82), add: "The Stage 8 rerun repeated this inside one session
([single-session receipt](../../../dev/spikes/documentation_roles/final_review/receipt_one_session.txt))."
*Patch, L247–L248:* replace "and sender/recipient invocation paths under D2, then executes them
from the rendered instructions." with "and the in-session copy path under D2 and M7. WS13 executes
the second-host handoff from the rendered instructions."

**F2. M6 leaves a contrary direction live.** [R2 README L335–L336](README.md#L335-L336) still says
"For site-only depth under `vignettes/articles/`, verify exclusion in `.Rbuildignore`." Neither
M1's list nor the draft Revision 59 supersedes it.
*Patch, M1 list:* add "- the R2 review question's `.Rbuildignore` exclusion check for
`vignettes/articles/` ([R2 README](README.md#L335-L336)), replaced by M6's installed-guide and
`inst/doc` check;". *Patch, draft Revision 59, after the sentence on old article placements:* add
"It also supersedes the R2 direction to exclude `vignettes/articles/` with `.Rbuildignore`. Site-only
sources stay in the source archive and are checked as absent from installed guides and `inst/doc`."

**F3. M3 points to a check that D5 does not contain.** D5 has no copy-isolation row. Copy
isolation is taught by D2 (L90, "a separate write on a copy") and verified by WS13
([macro plan L2076–L2078](../ledgr_v0_2_3_spec_packet/macro_plan.md#L2076-L2078)).
*Patch, M3 last sentence:* replace it with "The copy-isolation part is covered by Experiment Store's
separate write on a copy (D2) and WS13's source-isolation comparison
([rehearsal](../ledgr_v0_2_3_spec_packet/macro_plan.md#L2076-L2078))."

**F4. Citation corrections in the synthesis.**
- L58, "Seed v2 routes": `seed_v2.md#L109-L121` becomes `#L128-L138`, where the symptom table is.
- L147, "House rules": `#L31-L72` becomes `#L36-L78`. The old range drops rules 9–13.
- L111, "Preparation and identity": `rfc_inspection_reporting_api_v0_2_3_synthesis.md#L138-L155` is
  §3.4, which explains a missing purchase. Point it to `#L107-L115` and relabel it "Feature
  identity source". Ruling 4 is at L114, and preparation is already cited at L185–L192.
- L85, "Receipt probe": `probe.R#L18-L59` becomes `#L19-L67`, so the cited range includes the copy
  and deletion at L64–L67.
- L258: [H141](../horizon.md#h141) is "Follow-up reads for inspection", not a thin evidence tool.
  Replace "an explorer or thin evidence tool" with "an explorer, follow-up inspection reads".

**Informational, no patch.** (a) M7's rename matters. The in-process proof cache keys on the
normalized path ([R/snapshot.R:90-96](../../../R/snapshot.R#L90-L96),
[R/snapshot-verification.R:24-42](../../../R/snapshot-verification.R#L24-L42)). A copy under a new name is
therefore verified again, while a copy restored to the original path would reuse the sender's
proof. (b) M5 has real work ahead. `?ledgr_sweep` and `?ledgr_walk_forward` have no examples.
`?ledgr_history_frame` has only a `\dontrun` example
([Rd:120-121](../../../man/ledgr_history_frame.Rd#L120-L121)). The fallback in D1 and M5, keeping
the guide installed, covers this. (c) M6's claim that tests still pass under `R CMD check` holds.
`documentation_root()` falls back to `00_pkg_src/ledgr`
([helper-data.R:253-259](../../../tests/testthat/helper-data.R#L253-L259)).

## What I checked

- **Right inputs.** The package tree (`R`, `src`, `man`, `vignettes`, `tests`, `tools`,
  `DESCRIPTION`, `NAMESPACE`, README sources and `_pkgdown.yml`) is identical between `2b5a36fd`
  and `67b4946a`, so the archive under test is the head. I checked the synthesis against shipped
  contracts (`contracts.md` 4046–4175), macro-plan WS12/WS13 and revisions 44–58, the R2 review
  questions, and the accepted inspection and portability syntheses, not only against seed v2 and
  Stage 4. That cross-check surfaced F2.
- **Consistency.** D1 matches seed v2 §4, §7 and §10 and F2. D2 matches the F1 note and M7 (except
  F1 above). D3 matches F3 and F4. D4 matches the seed's §2 rules and code-fold question. D5
  matches F5 and F6 with M6 applied. The TR dispositions match seed §1.8. M4 answers open question
  1. M5 answers open question 2 with the same four pages as D1 and seed §4. M6 amends open
  question 3.
- **Separation.** Binding decisions, open questions, pipeline and horizon are kept separate. The
  pipeline adds nothing and carries forward the existing triggers ([R2 README L187–L188](README.md#L187-L188)).
  The horizon cites only existing entries.
- **Behaviour, rerun on the installed archive**
  ([receipt](../../../dev/spikes/documentation_roles/final_review/receipt_one_session.txt),
  [routes](../../../dev/spikes/documentation_roles/final_review/archive_routes.txt),
  [fold](../../../dev/spikes/documentation_roles/final_review/fold_check.txt)):
  - The run produced 1,463 fills and 16 `insufficient_cash` refusals.
  - It bought 10 DEMO_02 at 65.5253658521718 on Monday 2018-01-29, equal to that day's open, from
    Friday's decision, which was `filled` with target 10.
  - DEMO_01 on 2021-12-14 had target 10, `quantity` 0, `no_fill`/`insufficient_cash`, position 0,
    and the run was `DONE`.
  - Receipt worked in one session (M7). The original was deleted (`unlink` 0) and the renamed copy
    reopened with `verify = TRUE`. Live and reopened fills and explanations were identical, and the
    file bytes did not change.
  - The archive installed 26 guides and the no-vignette install none. Both tarballs contain
    `vignettes/articles/*.qmd`, and neither installs them into `doc`. `?ledgr` gives no build
    direction. `src/*.cpp` ships (M4).
  - pkgdown 2.2.1 with Quarto 1.6.42 put the setup chunk in a `details` element when `code-fold`
    was on and left no `details` element when it was off. The chunk executed both times.
- **Surfaces and anchors.** Every other cited line range resolves and supports its claim. All five
  contract anchors exist, and Example Style forbids `inst/doc` copies (4057–4060). The help pages
  named in D1, D3 and M5 exist. `README.Rmd` lacks the `system.file` line that `README.md`
  has (221 against 217–218). `README.Rmd` calls `load_all` (21–23). purrr is absent from Suggests.
  pkgdown 2.2.1 exports `build_llm_docs`. Revision 53 is at macro plan L3903, so Revision 59 is the
  next number.

## What I could not check

- A full site, `llms.txt` and generated-Markdown build, or folded code on the browser-free route.
- Any second host or non-Windows platform, and CRAN example timing.
- Attaching the archive to a GitHub release (M4).
- APIs not yet built: Cut 55 attempt time, reconciliation and grid; WS11a summary, comparison and
  preparation. These are accepted design, not observed behaviour.
- Human readability.
