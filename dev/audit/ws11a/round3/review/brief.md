# WS11a proposed cut · independent cut review brief

Mode: Type 1 cut review. Report a design concern as Type 2; return NEEDS_TYPE_2 if it reopens accepted direction.
Authority: drafted by the proposal's author (Claude) at the maintainer's request, 2026-12-26, under
[Briefs](../../../../../inst/design/rfc_cycle.md#briefs). The review stays provisional until the
maintainer rereads brief and response together. No implementation authority.

**Question.** Is the cut in `dev/audit/ws11a/round3/cut_draft.yml` (reasoning in `cut_proposal.md`) ready
to be sequenced into `tickets.yml` as written? Does each ticket trace to an accepted requirement or a
recorded maintainer decision, would its acceptance evidence detect failure, and does it fit the release's
current state and the work it overlaps? Apply the product relevance rule in the Briefs section.

**Read.** `AGENTS.md`; `inst/design/contracts.md` by topic; the v0.2.3 packet's `macro_plan.md` and
`tickets.yml`; the accepted inspection sources the proposal names; the code under `R/` and `tests/`.
The audit and its evidence are in `dev/audit/ws11a/round3/`. Check its claims against code and
contracts, not against the report.

**Fixed.** The v0.3.0 scope freeze; accepted inspection, representation and R2 decisions; maintainer
decisions M1 to M6 in the round 3 README (challenge how a ticket implements them, not the choice,
unless it breaks a binding rule); no new dependencies or speculative exports; the three walk-forward
exports retained pending WS11b. Ticket IDs are local because another agent operates the shared sequence.

**Output.** Write `dev/audit/ws11a/round3/review/cut_review_1.md`: verdict PASS or CHANGES_REQUIRED,
then findings with type, severity, `file:line` citations and the change that would close each.
Edit no other file. Do not change R code, tests or any store. If you execute code, use the installed
build at `E:/ledgr-tmp/ws11a/lib` (Rscript at `C:/Program Files/R/R-4.6.1/bin/x64/Rscript.exe`,
`R_LIBS` set to that library) and keep scratch output under `dev/audit/ws11a/round3/review/scratch/`.
