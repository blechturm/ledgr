# Brief · R2 Stage 3 response

**Mode: Type 2.** Drafted by Claude, the seed's author, at the maintainer's request. The
maintainer authorized it on 2026-12-26. The response stays provisional until the maintainer has
read the brief and the response together and accepted the framing.

**Question.** Is [seed v1](rfc_documentation_roles_v0_2_3_seed.md) the right answer to two
questions?
- How should ledgr organise, check and maintain its documentation for v0.3.0?
- How should the accepted inspection design be taught?

Challenge the framing, the evidence and the recommendations where you find reason to. That
includes the maintainer direction marked [D].

**Read first.**
- `AGENTS.md`
- [RFC cycle](../rfc_cycle.md) (Briefs; Review modes) and the [spike protocol](../spike_protocol.md)
- The seed, and everything under `dev/spikes/documentation_roles/`
- In the [RFC index](README.md): the R2 row and "Documentation roles and checks for R2"
- The [Documentation Contract](../contracts.md#documentation-contract)
- In the [macro plan](../ledgr_v0_2_3_spec_packet/macro_plan.md): WS12 and revisions 44, 47, 49, 52, 53, 57 and 58
- The [inspection synthesis](rfc_inspection_reporting_api_v0_2_3_synthesis.md) and its maintainer decisions
- The [vignette styleguide](../vignette_styleguide.md)

**Ground rules.**
- Cite file and line for claims about the repository.
- Where a claim rests on behaviour, run the installed package. An archive of `2b5a36fd` built with
  vignettes is installed at `E:/ledgr-tmp/r2-docs/run1/archive/lib`. Dependencies are in
  `C:/Users/maxth/AppData/Local/R/win-library/4.6`.
- For each finding, state which supported workflow is affected, what goes wrong, and which promise
  is at stake.
- Do not reopen accepted inspection, native-representation or portability decisions just because
  today's implementation differs. Escalate a genuine contradiction instead.
- Stay within the v0.3.0 scope freeze.

**Deliver.**
- `inst/design/rfc/rfc_documentation_roles_v0_2_3_response.md`, at most 300 lines, with a verdict
  (ACCEPT, ACCEPT_WITH_CHANGES or REVISE_SEED) and numbered findings.
- Any probe goes under `dev/spikes/documentation_roles/response/`.
- Edit no existing file, and do not commit.

**Environment.** Windows.
- Run R as `"C:/Program Files/R/R-4.6.1/bin/x64/Rscript.exe" <script> <args>`, with multi-step work
  in script files.
- Inside each script, set `TMPDIR` to a fresh folder under `E:/ledgr-tmp/r2-docs/codex/`.
- Never call `pkgload::load_all()` on the repository, because it rewrites tracked cpp11 files.
