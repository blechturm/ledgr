# Codex task, campaign preparation 10: redraft the measurement decisions against the independent check

Role: task brief for one Codex run in this checkout
(`audit/ws3-ws9-v0.3.0`). A document task: read and write only. Run no R,
no measurement, no test.

## Why

[measurement_decisions.md](measurement_decisions.md) sorted the open
decisions of [measurement_scope.md](measurement_scope.md) into owner
settings and maintainer questions. An independent check found the sorting
does not stand: owner settings that narrow owed evidence, three budgets
exceeded, questions stated inaccurately, items missing. The owner wrote
several settings from memory instead of from the accepted text. The
redraft is written from the sources, with each claim quoted.

## Read first, in this order

1. The check, verbatim: `git show
   origin/plan/release-v0.3.0:dev/release/v0.3.0/campaign_decisions_check.md`.
2. `../campaign_minimum.md` revision 3, whole. It is the accepted campaign.
3. `../obligations.md`, `../measurement_matrix.md`, `../campaign.md` (the
   full campaign; revision 3 overrides it where they differ),
   `measurement_scope.md`.
4. The maintainer's records, with `git show
   origin/plan/release-v0.3.0:dev/release/v0.3.0/<file>`:
   `maintainer_decisions_2026-12-29.md` and
   `maintainer_instruction_minimum_campaign.md`.
5. Every file and line the check cites. Open each one; do not take the
   check's reading on trust either.

## The owner's dispositions

These are the direction for the draft. For each, find the accepted text,
quote it with file and line, and write the item accordingly. **Where the
sources do not support a disposition below, do not conform: say so in your
report and write the item as the sources require.**

Restored as owed (stay in part 1, now stating the full evidence):

- **C attribution.** C is kept in full. State everything obligations 6, 7,
  13 and 17 and matrix S4 to S7 ask: the separate phase profile, rows by
  evidence category, isolated transaction and checkpoint costs where
  obtainable, storage bytes, and interruption controls on both sides of
  each commit. Counts and profiles have no window.
- **G1/G3 parity.** Exact candidate economics, seeds and order: the whole
  candidate result compared across worker counts, with only explained
  product-generated identity and time fields allowed to differ.
- **G4.** The split is fixed per-candidate cost against per pulse and per
  diagnostic.
- **Reader counts.** The accepted trigger stands as written: a statement
  count that differs from Cut 58's closeout beyond the statements Cuts 64
  and 70 add by design reinstates the R3 to R7 timings. An unexplained
  difference fires the trigger. State what the reinstated timings cost,
  from `campaign.md`.
- **Instrumentation.** Counts and profiles outside timed processes, by
  tracing, without assigning into a namespace. A figure that cannot be had
  that way does not become "not obtained": it becomes a maintainer question
  naming the figure, the obligation and the seam it would need.

Budgets, refit to the accepted launch counts (part 1). Derive how revision
3 composed each count from its own table and from `campaign.md`; if the
full campaign fixed a design for a step, use that design:

- **V2:** at most 14 launches (H's 302 less V1's 288). Proposed: per tiny
  fixture, four processes that clock the first verified open and then, in
  the same process, the warm second use; and three processes that clock a
  forced verification. Tracing is a count, outside the window.
- **J:** 10 launches. Proposed: M8 four (two per workflow), M4 two (one at
  two workers, one at four, first job against later jobs inside each), the
  sampler check four.
- **G:** 19 launches. Proposed: R1 five, real lifecycle five, fill-heavy
  warm reads five, stopped-run reads two, no-action reads two.
- **C:** 16 paired slots and four reset series; show the 16 in the harness
  subtotal.

Moved to the maintainer (part 2), each with the source quoted, the options,
the price in launches and minutes, and a recommendation marked as the
owner's:

- **M3 overlap (obligation 29).** One sample a second does not establish
  the frequency and peak of two-worker overlap. Owner first: a rehearsal
  reports the gap between the sampled maximum and the native job peak.
  Question: what gap, or what other evidence, establishes overlap.
- **E parity at 1,000.** The owner's subset idea compared across two
  windows and is withdrawn. Options to state: untimed one- and two-worker
  runs of the 1,000-candidate five-year grid by day, for results only
  (price them from the priced four-worker run); the same for the
  ten-candidate five-year cell; or an explicit exception. The amendment
  forbids a speedup claim without a measured one-worker reference: an
  untimed parity run is not that reference, and the document must say so.
- **E memory.** Keep parent and concurrent-worker evidence. Question: how
  window and candidate-count effects are judged before the record is
  accepted. The ten-candidate cell runs on both windows at four workers;
  say what that does and does not separate.
- **M8.** One ledger size cannot show chunk-bounded reconstruction.
  Question: the evidence needed (a second size, priced), and confirm that
  "x two" is two processes per workflow.
- **Q1 H1 baseline,** restated: the last passing record's candidate was
  `e9b46a70`, before the `5359b7d3` correction; a baseline there also
  measures the correction. State the candidates for "pre-change" that the
  sources support and what each comparison would qualify.
- **Q2 Schur,** restated: a confirmation and referral rule for all three
  comparisons, a composed-only regression included. The checker's ratio is
  a screening rule only.
- **Q3 sampler record,** restated: how a same-build record made with the
  sampler running passes the checker's `--aa` mode and shows the sampler
  was on; the alternative of a separate compatibility record beside the
  four-launch neutrality check.
- **Q4 dispatch,** restated: the trigger is material dispatch, measured
  apart from start-up and replication. The staged-copy line is a share of
  job commit. Propose no number the sources do not support; state the
  options.
- **Q5 obligation 18,** restated and priced with its warm and plain signal
  controls and the isolation of repeated promotion's connection cost.
- **Q6** (a) growth companion slot; (b) digests: the failure is recorded on
  `4bbd890d`; the retained build was not rerun.
- **Missing items:** owners and commands for the V3 rebuild record and the
  V5 allocation counts (the owner takes both unless a source assigns them
  elsewhere; say what must be written); V4's owner and the disposition of
  its behaviour prerequisite (obligation 16); acceptance of
  `ws3-integrated-1` and its exact A/A subset; registration of the six-cell
  V1 protocol; pricing and scheduling of the fallback M3 window.

## What to write

1. Replace `dev/audit/ws3_ws9/night/measurement_decisions.md` (mark it
   revision 2 and say what it replaces and why, in two sentences). Parts:
   - **1. Settled by the campaign owner.** Only settings that narrow no
     owed evidence and fit an accepted budget. Each row cites the accepted
     text it rests on.
   - **2. For the maintainer.** The complete list. Per item: the source
     quoted exactly; the options; the price of each in launches and
     minutes and which night or day slot; the owner's recommendation,
     marked as such, or "no recommendation" where the sources give no
     basis.
   - **3. Budgets.** Per campaign C, G, H, J: accepted launches and
     minutes, part 1's allocation, and the total if every part 2
     recommendation were taken. Then the two night totals. Arithmetic
     shown.
   - **4. Answer to the check.** One row per item of the check: restored,
     moved to part 2, or rebutted with the accepted text quoted.
2. `dev/audit/ws3_ws9/night/codex_report_prep_10.md`, at most 40 lines:
   where the sources contradicted a disposition above; any item of the
   check you could not verify at the cited lines; any budget you could not
   derive.

## Rules

- Plain language, short sentences. Tables for parts 1, 3 and 4.
- Every quotation is exact and carries file and line. Nothing from memory.
- No new gate, threshold or number unless a source states it; an option
  may name a number only as an option.
- Do not edit any other file. Do not commit, push or change git
  configuration. No path that names a user.
