# Codex task, campaign preparation 12: measurement decisions, revision 3

Role: task brief for one Codex run in this checkout
(`audit/ws3-ws9-v0.3.0`). A document task: read and write only. Run no R,
no measurement, no test. Another run is working on
`dev/audit/ws3_ws9/parity/` files; do not touch them.

## Why

The independent re-check of
[measurement_decisions.md](measurement_decisions.md) revision 2 reads
"stands with corrections". Revision 3 applies every correction and puts
one decision table and one budget table at the top, for the maintainer,
who asked for "the corrected consolidated decisions and reconciled night
budgets after independent verification". No campaign amendment and no
reduction of evidence is approved; the document proposes, it settles
nothing that narrows owed evidence.

## Read first

1. The re-check, verbatim: `git show
   origin/plan/release-v0.3.0:dev/release/v0.3.0/campaign_decisions_check.md`
   (second half). It is the list of corrections; the summary below is a
   guide to it, not a replacement. Where they differ, the re-check wins.
2. Revision 2 of `measurement_decisions.md`, and the brief and report of
   preparation 10 (`codex_task_prep_10.md`, `codex_report_prep_10.md`).
3. Every source the re-check cites, at the cited lines.

## Corrections to apply

1. **Three refit counts become maintainer questions,** each with options
   and a price, because the count that fits the budget may not support
   what the measurement must show:
   - **V2:** three single forced calls per fixture cannot establish the
     repeated-verification comparison or a five-process descriptive
     baseline. Options: repeated forced batches or combined clocks inside
     the 14 launches; or a different design, priced. Define the warm work
     and how fixed setup is separated from hash work.
   - **M4:** one process per worker setting gives one start-up and staging
     observation per setting. Under Q4, ask whether that supports the
     materiality decision; price an independent confirmation.
   - **G:** say which R1 surfaces get genuinely cold processes and
     separately attributable peaks. A fresh handle in a used process
     supplies neither. Refer any shortfall, priced.
2. **Q3:** option A's arm-based toggling gives on/off/off/on under the
   harness's ordering and changes the accepted design; say so. Option B
   keeps the strict neutrality rule and adds a separate compatibility
   record (+16 launches, about +12 minutes). Require slot-bound proof that
   the sampler was on. Restate the recommendation accordingly.
3. **Q13:** the V1 companion ties calibration and comparison to the same
   attempt ordinal; resolve that before relying on separately approved
   later attempts. Reconcile the older all-cell run sheet with the
   three-cell A/A command.
4. **Q6b:** replacement digests change the oracle: require approved
   identity changes and unchanged economics, seeds and order; keep G2's
   1.000 bounds and the checker's common useful-work string.
5. **Q2, Q8, Q10, Q11:** state them as the re-check does: all three Schur
   comparisons and both clocks; what counts as adequate overlap evidence;
   how unexpected growth is investigated before acceptance; phase or
   workspace evidence separating output growth from reconstruction
   memory.
6. **Smaller points:** H1's separate-pass rule preserves V1's matched
   traces; assign sampled evidence for the moved D cell and keep phase
   coverage for private commit and working set; C's two resets per build
   show a within-series effect only.
7. **Missing:** the eight-worker feasibility outputs (free memory and
   margin, process counts, engine threads); the confirmed sampler sequence
   and the fallback carried into the night sheet.
8. **Budgets:** with recommendations the booked nights are 289 to 302 and
   372 minutes, 661 to 674 together; 668.2 to 681.2 with the recommended
   reserve; Q3 and Q5 add 80 harness slots (784 before triggers). Check
   each figure against the sources yourself. Add one explicit list of
   unpriced work: growth runtime, Q5's workload and daytime companions,
   qualification and registration, rebuilds and V3/V5, instrumentation and
   overlap work, C audits and controls, refit confirmations, and triggered
   V4, M5, Schur, memory and reinstatement work.

## Form of revision 3

Replace `dev/audit/ws3_ws9/night/measurement_decisions.md`. Order:

1. Two sentences: what this is, what it replaces and why.
2. **Decisions for the maintainer, one table.** One row per question:
   what is decided; the owner's recommendation; the strongest alternative;
   the consequence of each in a few plain words; the price (launches,
   minutes, night or day). Two groups, as the re-check sorts them:
   - "Can be decided as a block": Q5, Q6a, Q7, Q9, Q12, Q14.
   - "Need individual attention": Q1, Q2, Q3, Q4, Q6b, Q8, Q10, Q11, Q13
     and the three new questions (V2 design, M4 confirmation, cold R1
     surfaces).
   Say once what each group label means. Keep the Q numbers of revision 2;
   number the new questions Q15 to Q17.
3. **Budget, one table:** accepted; with every recommendation; unpriced
   (the explicit list). Then the two nights and the reserve, with the
   arithmetic.
4. The detail: part 1 (owner settings, now without the three refit
   counts as settled items), the questions one by one with sources quoted,
   the budget derivation, and the answer to both checks row by row (keep
   the first check's rows; add the re-check's).

Style: plain words, short sentences; define each label once and use it the
same way throughout; no abbreviations a first-time reader cannot resolve
from the table itself. Every quotation exact, with file and line. No new
gate, threshold or number unless a source states it; an option may name a
number only as an option.

## Also produce

`dev/audit/ws3_ws9/night/codex_report_prep_12.md`, at most 40 lines: any
correction of the re-check you could not apply as written and why; any
figure of point 8 you could not reproduce; any place where the sources
contradict the re-check.

Do not edit any other file. Do not commit, push or change git
configuration. No path that names a user.
