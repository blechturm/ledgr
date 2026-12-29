# Codex task, campaign preparation 14: measurement decisions, the maintainer's table in plain words

Role: task brief for one Codex run in this checkout
(`audit/ws3-ws9-v0.3.0`). A document task: read and write only. Run no R,
no measurement, no test. Another run is working on
`dev/audit/ws3_ws9/parity/` files; do not touch them.

## Why

Revision 3 of [measurement_decisions.md](measurement_decisions.md) is
"confirmed with minor corrections" by the independent check. This is the
last round. The maintainer decides from the table at the top, so that
table is rewritten in plain words and corrected; the content below it
stays as the reference.

## Read first

1. The confirmation, verbatim: `git show
   origin/plan/release-v0.3.0:dev/release/v0.3.0/campaign_decisions_check.md`
   (last part). Where this brief and the confirmation differ, the
   confirmation wins.
2. Revision 3, whole.

## Corrections (apply in the top table and, where the body lacks them, in the body)

- **Q1:** put the candidate change intervals and their baselines in the
  row. The choice is which changes the five binding limits qualify first;
  a second interval is optional.
- **Q2:** ask for an explicit confirmation rule covering all three
  comparisons and both clocks, with referral before release.
- **Q6b:** say how the port validates approved arm-specific digests and
  still returns a common work string (the workload embeds the digest in
  that string).
- **Q11:** the second size repeats both workflows and needs separate
  workspace evidence.
- **Q12:** separate the choice to authorize the direct driver's behaviour
  work (V4) from confirming owners and commands.
- **Q13:** put the exact three-cell A/A offer in the row; let him accept
  the protocol independently of the V1 registration.
- **Q15:** name the proposed warm workload (the whole durable book) as
  needing his confirmation.
- **Q16:** inadequate evidence calls for the confirmation, +2 launches and
  about six minutes.
- **Q17:** the choice is staged booking against booking the full cold
  inventory up front; both owe the remaining cold clocks and peaks.
- **Budget:** name the daytime payload counts (M7); the five reader-count
  launches sit outside G's 40 minutes.

## The new top of the document

Replace everything above "## 1. Settled by the campaign owner" with:

1. Two sentences: what this is and that nothing is approved by it.
2. **Decisions, one table, one row per question.** Columns:
   - the question in plain words: what is measured and why it matters for
     what the release can claim;
   - the owner's recommendation;
   - the strongest alternative;
   - what each costs: night minutes, daytime minutes, launches.
   Order: first the four that matter most for release claims, as the
   confirmation names them (Q1, Q2, Q9, Q13); then the questions that can
   be decided as a block (Q5, Q6a, Q7, Q12, Q14); then the rest. Keep the
   Q numbers.
3. **Budget, one short table:** accepted; with every recommendation; what
   a rehearsal must still price.
4. **To change once decided,** one list, nothing changed now: the V1
   companion's shared attempt ordinal; `attempt-1` hard-coded in night 1;
   night 2's sampler order and missing compatibility step; the sampler
   dependency in the driver; the A/A sheet's eight cells; the matched-grid
   and walk-forward reinstatement triggers in the pending commands. Check
   each against the files and name the file and line.
5. Then the dense table of revision 3 under the heading "Reference table",
   with the corrections above applied, and the rest of the document
   unchanged apart from those corrections.

## Plain words: the rules for the new table

The reader is the maintainer deciding quickly; he knows the project and
has not read the body.

- Every label is said once in words where it first appears, or dropped:
  H1 (the paired memory record with five limits), Schur (the Schur fold
  comparison), M3, M4, M5, M8, V1 to V5, G2, R1, A/A. Prefer the words to
  the label in the table.
- Full sentences. No arrows, no slashes standing for "and" or "or", no
  symbols in place of words. Numbers with their units.
- One question per row, asked as a question he can answer.
- Do not compress: a row may take three or four lines per cell.
- Change no content: no new number, option or recommendation.

## Also produce

`dev/audit/ws3_ws9/night/codex_report_prep_14.md`, at most 30 lines: any
correction you could not apply as written, and for the "to change once
decided" list anything you could not find in the files.

Mark the document "revision 4". Do not edit any other file. Do not commit,
push or change git configuration. No path that names a user.
