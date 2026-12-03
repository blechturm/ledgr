# LDG-3298: round 2 (speed, one restored witness, open review items)

Same bundles, same rules (`dev/test_cut/ldg3298/BRIEF.md`, `FIX_BRIEF_1.md`). Your worktree holds
the integrated state after round 1. Edit only the files your bundle owns
(`dev/test_cut/ldg3298/owners_after.csv`), your claims, ledger, preview and report. A round-2
re-review follows that checks round 1 and round 2 together, so finish every round-1 item your
response left open where it is yours.

## Maintainer decisions (2026-12-02, binding)

1. **Narrowings.** Every narrowing recorded in round 1 is accepted as recorded, except LCL-0171.
   Record the acceptance in your ledger notes ("accepted by the maintainer, 2026-12-02"). Don't
   add new narrowings in this round; if a speed change would narrow a claim, don't make it.
2. **LCL-0171 restored (F5).** Add a small review-profile witness: a fault injected at the
   terminal append commits nothing (no run, ledger, equity or completion rows; the run is not
   DONE). Declare LCL-0171 with its old scope.
3. **Speed: one targeted round.** The integrated fast profile measured 107.6 s locally on a quiet
   host (`C:/Users/maxth/ledgr-wt/l98-out/verify1/fast_d0_census.csv`, per block). The aim is
   85 to 90 s. Your target is the fast seconds of the files you own:

   | Bundle | Now | Target |  | Bundle | Now | Target |
   | --- | --- | --- | --- | --- | --- | --- |
   | N1 | 16.8 | 12 |  | N3 | 9.0 | 7 |
   | F3 | 13.3 | 10 |  | N2 | 8.3 | 6.5 |
   | F1 | 12.9 | 10 |  | F5 | 8.1 | 6.5 |
   | F2 | 12.3 | 9.5 |  | N6 | 4.8 | 4 |
   | N4 | 11.8 | 9 |  | N5, F4 | 4.5, 4.4 | hold |

   `dev/test_cut/ldg3298/fast_slow_blocks.csv` lists your fast blocks of 0.6 s or more. For
   each, in this order:
   - **Share setup.** Several blocks of a file building the same snapshot or run read one
     shared copy or one cached run (the helper's lifecycle rules; a tampering test still gets a
     fresh copy). Build the smallest input that carries the rule.
   - **Move the expensive part.** A part that needs a durable run may go to review only where
     another fast block still detects the same claim's smallest violation (name that block in
     the reason line). The cheap assertions stay fast (round-1 decision 4 still binds).
   - Otherwise leave it and say why in your report.

   Don't change an oracle or drop a case to save time. Measure with one R process at a time; the
   integrator re-times the whole suite on a quiet host.
4. **History words in shared helpers** (`ws42_*`, `ws43_*`, `cut24_certification_*`,
   `availability_v201_*`, the helper file names with versions): the integrator renames them
   across the suite after this round. Don't rename them yourself.

## Deliver

- Fixed files, claims, ledger, preview (rerun the preview for blocks whose assertions or inputs
  changed), report (updated numbers).
- `dev/test_cut/ldg3298/reviews/<B>-response-2.md`: what changed for speed (block, before and
  after seconds, how), the round-1 items you closed, and anything for the integrator.
- Don't commit.
