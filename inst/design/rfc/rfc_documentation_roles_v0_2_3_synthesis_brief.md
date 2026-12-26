# Brief · R2 Stage 7 synthesis

**Mode: Decision synthesis.** Drafted by Claude, author of both seeds and the Stage 4 review, at
the maintainer's request. The maintainer authorized it on 2026-12-26. The synthesis stays
provisional until the maintainer accepts it and an independent final review has checked it.

**Question.** What should ledgr bind for v0.3.0 about:
- documentation roles and placement;
- offline coverage;
- inspection teaching;
- code style in examples;
- the checks that protect them?

Weigh the challenge, choose, and record what you reject and why.

**Inputs, in order.**
1. [Seed v1](rfc_documentation_roles_v0_2_3_seed.md), historical
2. The [Type 2 response](rfc_documentation_roles_v0_2_3_response.md) and its [brief](rfc_documentation_roles_v0_2_3_response_brief.md)
3. The [Stage 4 review](rfc_documentation_roles_v0_2_3_response_review.md)
4. [Seed v2](rfc_documentation_roles_v0_2_3_seed_v2.md)
5. Both probes under `dev/spikes/documentation_roles/`

Also read:
- `AGENTS.md`
- the [RFC cycle](../rfc_cycle.md): stages, open questions versus future obligations, final review scope
- the R2 row and "Documentation roles and checks for R2" in the [RFC index](README.md)
- the [Documentation Contract](../contracts.md#documentation-contract)
- [macro plan](../ledgr_v0_2_3_spec_packet/macro_plan.md) WS12 and revisions 44, 47, 49, 52, 53, 57 and 58
- the [vignette styleguide](../vignette_styleguide.md)
- [snapshot portability](rfc_snapshot_portability_v0_2_3_synthesis.md), as a model of an accepted synthesis's shape

**Ground rules.**
- Items marked [D] are maintainer direction. If you conclude one should change, say so with
  evidence and route it to the maintainer; do not silently override it.
- Cite file and line for claims about the repository. Run the installed package where a claim rests
  on behaviour. An archive of `2b5a36fd` built with vignettes is installed at
  `E:/ledgr-tmp/r2-docs/run1/archive/lib`; dependencies are in
  `C:/Users/maxth/AppData/Local/R/win-library/4.6`.
- Separate four kinds of item:
  - binding decisions;
  - open questions for the WS12 spec cut;
  - future obligations for the RFC pipeline;
  - speculative horizon items.
- Name each contract amendment and each written direction it supersedes.
- Stay within the v0.3.0 scope freeze. Do not reopen accepted inspection, native-representation or
  portability decisions.

**Deliver.** `inst/design/rfc/rfc_documentation_roles_v0_2_3_synthesis.md`, as short as the
decisions allow. Edit no existing file, and do not commit.

**Environment.** Windows.
- Run R as `"C:/Program Files/R/R-4.6.1/bin/x64/Rscript.exe" <script> <args>`, with multi-step work
  in script files.
- Inside each script, set `TMPDIR` to a fresh folder under `E:/ledgr-tmp/r2-docs/codex-synth/`.
- Never call `pkgload::load_all()` on the repository.
