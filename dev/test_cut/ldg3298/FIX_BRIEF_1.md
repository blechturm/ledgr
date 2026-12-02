# LDG-3298: review round 1 fixes

You are the author of one or two bundles of ledgr's test-suite rework (an R backtesting
package). All eleven bundles are merged; a cross-reviewer reviewed yours. You now apply that
review. Every rule of `dev/test_cut/ldg3298/BRIEF.md` still binds: read it again first.

Your worktree holds the integrated state at the integrator's head. Edit only the files your
bundle owns now (`dev/test_cut/ldg3298/owners_after.csv`), your bundle's claims in
`tests/claims.yml`, your ledger, preview and report, your mapping rows, your pin selections,
fixtures and refusal cases, and your helper section. A finding that needs another bundle's file:
write it in your response under "For the integrator"; don't edit that file.

## Inputs

- Your review: `C:/Users/maxth/ledgr-wt/l98-out/review/<R>-review.md` (the reviewer and the
  bundles it covers are named in the table below). Apply every finding addressed to your bundle.
- The integrator's decisions below. They override any finding they conflict with.

## Integrator and maintainer decisions (binding)

1. **Maintainer, 2026-12-02.** The article lint keeps the population it had before (the
   articles the old per-article blocks checked); it no longer covers every article. The four
   vignettes with `eval: false` chunks go to the product cleanup cut. (N3.)
2. **Maintainer, 2026-12-02.** These merge targets move to the review profile, each with the
   comment "Builds a durable run its merges brought in; review profile by maintainer decision
   (2026-12-02).": N4's LTB-0549, LTB-0186, LTB-1701, LTB-1718, LTB-0093, LTB-1717 and F5's
   LTB-0206, LTB-0158. Their claims' profiles follow. Every other fast assertion stays fast.
3. **Maintainer, 2026-12-02.** Nine dead private functions were removed from `R/` (integrator
   commit). Nothing for you to do; don't reference them.
4. **No fast check leaves the fast lane by merging.** A fast block merged into a review or
   heavy target (or a fast target that moved to review because of a merge) loses its fast
   detector. Unless the moved assertion itself needs workers, real data or several durable
   runs, keep it fast: put the cheap fast assertions in a fast block under their own claim
   (the old claim if it fits, unchanged), and leave only the expensive part in review. The
   integrator has decided this for every such finding (F3-1, N1-1, N5-1, F4-2 and any like it).
5. **Claims are not narrowed silently.** For every `absorbed` end: the absorbing claim's scope
   covers the old claim, and the ledger's `assertion` names an assertion that exists in the
   target. Otherwise either restore the assertion (preferred where it is cheap) or record the
   row as `LCL-x:narrowed>LCL-y` with the lost clause in the ledger `note`, and list it in your
   report's narrowing table. The maintainer decides the narrowing table once, after this round.
   A claim still declared by a surviving block is `kept`, not `absorbed`. Never write an empty
   `assertion` for a merged or absorbed row.
6. **Disposition steps.** A disposition reason that adds an assertion to a target (for example
   "add the counter to LTB-1163") is part of the decision: apply it or name it as stopped
   with a reason that holds.
7. **Anchors.** Each block's `rule` is the contracts.md anchor whose text states the rule it
   checks. A claim whose source anchor changes moves with it.
8. **Form.** No ticket, cut, workstream, bundle, version or `spike` words anywhere in test
   files, identifiers, run IDs, snapshot IDs or claim scopes (`ws20_`, `ldg3091`, `v201`, ...).
   Every review or heavy marker has a one-line reason true for that block; no shared generic
   comment. "Not tested here" pointers name files and blocks that exist. Remove dead helpers,
   dead variables and duplicate helper definitions in your files. Keep comments that state a
   rule or a reason; don't strip them.
9. **Oracles.** A recorded fixture or a scan that defines an oracle is not edited to pass;
   revert such an edit (N3-2). Restore `testthat::skip_if_not_installed("pkgload")` where a
   child probe uses `pkgload::load_all` and the old block skipped (N1).
10. **Kept old blocks wrongly kept.** A block whose accepted decision is delete or
    fold_retire, kept on a reason that turns out to be false (F3-3), is removed; its claim
    takes the accepted end (for LCL-0401, the claims disposition's re-registration).

## Verification (as in the brief)

Run each file you changed with debug off and on against `C:/Users/maxth/ledgr-wt/cut29-lib`
(`testthat::test_file`, one R process at a time, from a directory outside your worktree). Note:
nine dead private functions are gone from the source but still exist in that installed build;
that's harmless. Rerun the fault preview only for blocks whose assertions you changed, and
update `dev/test_cut/ldg3298/preview/<B>.csv`. Check claims with
`"C:/Program Files/R/R-4.6.1/bin/x64/Rscript.exe" --vanilla tools/generate-claims-index.R`.

## Deliver

- The fixed files, claims, ledger, preview, report (update its numbers).
- `dev/test_cut/ldg3298/reviews/<B>-response-1.md`: one line per finding addressed to your
  bundle: the finding ID, `fixed`, `stopped` (with the reason) or `disputed` (with the
  evidence), and where; then "For the integrator" and your narrowing table.
- Don't commit; the integrator commits.

| Bundle | Author | Review |
| --- | --- | --- |
| F1, F2 | Claude | R1 (Codex) |
| F5, N2 | Claude | R2 (Codex) |
| N4, N6 | Claude | R3 (Codex) |
| F3 | Codex | R4 (Claude) |
| F4, N5 | Codex | R5 (Claude) |
| N1, N3 | Codex | R6 (Claude) |
