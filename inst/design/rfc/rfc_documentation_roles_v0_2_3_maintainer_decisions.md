# Documentation roles · Maintainer decisions on the synthesis

2026-12-26 · decisions on the open points of the [Stage 7 synthesis](rfc_documentation_roles_v0_2_3_synthesis.md)
· recorded by Claude, the seed author, from the maintainer's answers in discussion.

The maintainer agreed to all seven recommendations below. M1–M5 settle points the synthesis
routed to the maintainer or left open for the WS12 cut. M6 and M7 change the synthesis text, in
D5 and D2. The [Stage 8 review](rfc_documentation_roles_v0_2_3_final_review.md) checked these decisions.
[Revision 59](../ledgr_v0_2_3_spec_packet/macro_plan.md#revision-59) records acceptance after the patches.

**Stage 7 framing accepted, 2026-12-26.** The maintainer accepted the synthesis framing with
M1–M7 and requested independent Stage 8 verification.

## Decisions

**M1 · Superseded written direction.** At acceptance, one macro-plan revision points the passages
the synthesis lists to R2 and records that R2 supersedes them. Those passages are:
- the WS12 Quickstart and reading-order text;
- styleguide §12;
- the R2 working map;
- the Markdown-twin directions;
- the R2 review question's `.Rbuildignore` exclusion check for `vignettes/articles/`
  ([R2 README](https://github.com/blechturm/ledgr/blob/84aa4d788f93e1aa98d15d781a81c09fa72189f6/inst/design/rfc/README.md#L335-L336)), replaced by M6's installed-guide and `inst/doc` check.

The playbook's twin regeneration and freshness steps are marked "replaced once the D5 output
checks pass on the candidate". They are not removed before then.

**M2 · Recording.** The same revision records the two WS11a candidates: `run_id` on every result
table, and compact settings in the sweep print. purrr joins Suggests in the WS12 cut, where it is
first used.

**M3 · Revision 53 spike retired.** Quickstart seals the bundled `ledgr_demo_bars` in one visible
line, and the demo helper is withdrawn, so the [first-use demo spike](../ledgr_v0_2_3_spec_packet/macro_plan.md#ws12-demo-project)
has no question left. The copy-isolation part is covered by Experiment Store's
separate write on a copy (D2) and WS13's source-isolation comparison
([rehearsal](../ledgr_v0_2_3_spec_packet/macro_plan.md#ws13-portability)).

**M4 · Offline route (synthesis open question 1).** The certified source archive is attached to
each GitHub release. README and `?ledgr` give one install command and state that ledgr compiles
code: Rtools on Windows, the Xcode tools on macOS, the same as installing from GitHub. WS13 tests
the route.

**M5 · Help examples (open question 2).** M5, the help audit, writes complete worked examples for
four pages, each run by `R CMD check`:
- `?ledgr_sweep` (compare and promote);
- `?ledgr_walk_forward` (held-out evaluation);
- `?ledgr_history_frame` (causal history);
- `?ledgr_run_strategy` (rerun prerequisites).

A guide stays installed if its example needs more than about 25 lines to show a real result. If
the release goes to CRAN, examples must also run within CRAN's example time.

**M6 · Site-only sources stay in the source archive (amends D5 and open question 3).** Files under
`vignettes/articles/` remain in the tarball as plain sources. R does not build or install them as
guides; the [response probe](../../../dev/spikes/documentation_roles/response/evidence.csv) observed
the built install omitting them. The tests that read them keep working inside `R CMD check`.

Replace D5's requirement to exclude site-only sources with `.Rbuildignore` and move dependent checks
to checkout verification. In its place, verify that no site-only source appears as an installed
guide or in `inst/doc`, as the [Example Style contract](../contracts.md#contract-documentation-example-style)
already requires.

**M7 · Receipt in one rendered session (amends D2).** Experiment Store demonstrates receipt inside
the article's single R session:
1. close every handle;
2. copy and rename the file;
3. delete the original;
4. reopen the copy and recover the same answers.

One sentence says that a real recipient does this on their own machine.

Do not start a second R process from the article. Replace D2's sentence that the render and
visible-code check "pass only its copy to a fresh recipient session". The independent
second-host handoff on rendered instructions stays in WS13.

## Draft macro-plan revision for the maintainer

The seed author supplied the draft below without changing the plan. For the adopted wording
and its local links, see [revision 59](../ledgr_v0_2_3_spec_packet/macro_plan.md#revision-59).

> **Revision 59, 2026-12-26 · Stage E · Documentation roles (R2).** The maintainer accepted the
> [R2 synthesis](../rfc/rfc_documentation_roles_v0_2_3_synthesis.md) with
> [M1–M7](../rfc/rfc_documentation_roles_v0_2_3_maintainer_decisions.md).
>
> The synthesis supersedes the WS12 Quickstart and reading-order passages, the R2 working map and
> styleguide §12 where they say a recorded example is inspected before one is built. It also
> supersedes the old article placements. It also supersedes the R2 direction to exclude
> `vignettes/articles/` with `.Rbuildignore`. Site-only sources stay in the source archive and are
> checked as absent from installed guides and `inst/doc`. Quickstart runs first; Experiment Store
> teaches receipt.
>
> The Markdown twin directions and playbook freshness steps are replaced once the synthesis D5
> output checks pass on the candidate.
>
> WS11a reviews two candidates: `run_id` on every result table, and compact settings in the sweep
> print, consistent with the walk-forward grid. purrr joins Suggests in the WS12 cut.
>
> The [revision 53 demo spike](#ws12-demo-project) is retired because visible setup on bundled
> data answers its question.
>
> This revision opens no cut and adds no release gate. The contract amendments land with the WS12
> cut.
