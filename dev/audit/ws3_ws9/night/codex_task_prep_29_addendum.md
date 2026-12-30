# Addendum to preparation 29: the budget becomes a budget with one consolidated amendment

Role: change to the task brief `codex_task_prep_29.md`, 2026-12-30. The
maintainer gave a direction at about 13:32 that changes what the document
must be. Read it first, in full, verbatim: `git show
origin/plan/release-v0.3.0:dev/release/v0.3.0/maintainer_instruction_campaign_deferrals.md`.
Where this addendum or the brief differs from that record, the record wins.

## What changes

1. **Section 6 of the brief (the figures that need observation inside the
   package) is replaced by the consolidated amendment his section 8 asks
   for.** One table, one row per affected measurement. Columns, in his
   order:
   - the measurement and its original governing obligation (number and its
     words from `obligations.md`, and the macro-plan or contract line it
     comes from where the sources give it);
   - what is already available through existing infrastructure (the
     drafts' reports say what each command gives today);
   - what remains required for v0.3.0 (his "Retain" lists, sections 2 to
     6);
   - what is proposed for deferral, and its Horizon destination as he
     names it (H007; H117, H126, H127; H092 and the parked
     sweep-architecture RFC; H110, H126, H128, H147). Read
     `inst/design/horizon.md` to quote each entry's present title; do not
     edit it and do not invent an entry;
   - the precise conclusion or claim the release gives up by deferring it,
     in one plain sentence a researcher would understand;
   - the acceptance wording, earlier maintainer decision (Q4, Q16, Q7 and
     any other) or reinstatement trigger it touches, with file and line;
     say explicitly where a deferral would stop a reader reinstatement
     trigger from being evaluated;
   - the remaining cost: instrumentation (none, if deferred), preparation,
     independent review, machine time;
   - the class of the row, exactly one of: binding numerical gate,
     required qualification evidence, investigative obligation,
     conditional optimization research.
   A row never says an obligation is discharged by moving to Horizon. Where
   an existing requirement would need amending, name the requirement and
   the amendment.
2. **Three points he singles out get their own short paragraphs.**
   - Schur: owed in full (three comparisons, both clocks, identical
     economics, the confirmation rule and referral). The fold clock is
     being investigated benchmark-only through the existing sweep
     telemetry (`t_engine`, `t_results` in `R/sweep.R`); write "under
     investigation" and leave a marked place for the result. No production
     instrumentation is proposed.
   - Dispatch (Q4, Q16): if the isolated measurement cannot be had without
     dedicated instrumentation, state the amendment that would be needed.
     An unavailable measurement stays unresolved: no immateriality is
     inferred, no batching saving claimed, no default changed.
   - Reconstruction workspace: establish from `inst/design/contracts.md`
     whether a binding contract rule requires an independently
     demonstrated chunk-bounded workspace. Quote what you find with its
     line, or say that you found none and which words you searched for. If
     none: present the option of keeping the two-size reconstruction and
     peak measurements while explicitly withholding the stronger claim.
     Nothing is inferred from lifetime peaks.
3. **The budget table and the dates are given twice**: with every
   obligation as it formally stands today, and with the amendment accepted
   as proposed. Until he accepts it the first is in force; say so in the
   answer at the top. The effect on night 1, night 2, the reserve and the
   freeze date is stated for both.
4. **Clearly retained work is not reduced.** Every item in his "Retain"
   lists stays in the budget at its full repetitions. Do not propose a
   deferral he did not name; if the drafts' reports show a figure that
   needs instrumentation and falls under none of his lists, put it in a
   separate short list "not covered by the direction" instead of deciding
   it.

The document may now run to 170 lines. Everything else in the brief stands:
the sources, the basis for every number, the rule that unknown is written
"unknown", no commit. The grid report now exists on `prep/ws3-grids`; the
short-book, reads, dispatcher and Schur reports have each gained a section
"After the first check" or will; read the branches again before you write.
