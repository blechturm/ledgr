# Inspection and reporting · Stage 4 reader checks

2026-12-22 · Windows R 4.6.1 · ledgr 0.3.0 · debug on · UTC · 80 columns.
[Probe](probe.R) uses the [WS11a fixtures](../../audit/ws11a/capture.R#L75-L93)
and temporary stores. All 148 R files matched the checked WS95 package source
at `90fd1b91` ignoring line endings. Run with `Rscript --vanilla` and the
absolute path to `probe.R` against that installed package. The script reuses
line ranges from the gallery producer on this revision and leaves its captures alone.

**Question.** What must survive if the spelling of a focused read changes?
The probe exercises today's public API only. No proposed reader was built.

- 184 exports. On the refused order, `summary(bt)` printed 60 lines and
  invisibly returned the handle. Passing `what = "actions"` gave identical
  output and return value. Passing `"actions"` positionally raised
  `ledgr_invalid_args`. The existing second argument is `metrics`.
- The focused answers were one primary cash refusal, valuation
  `not_applicable`, action fidelity `not_supplied` and three retained decisions.
  The four values were identical after closing and reopening the run handle.
  The Jan 6 decision led to a Jan 7 attempt. A separate R subsetting check
  aligned that diagnostic with the three dates, leaving two missing attempt
  times. Plain equality indexing returned three rows including two missing
  rows. Excluding missing times returned one. The proposed column does not
  exist on today's explanation.
- The stopped account printed 80 lines with either named call. Completion
  was `INCOMPLETE`, the pre-stop valuation state `current`, and both readers
  recorded `valuation_horizon_exhausted`. The cash count was zero.
  The `withheld` attribute survived assignment. Both `m[1]` and `unlist(m)`
  lost it. The public completion record has 15 fields including three
  affected-exposure fields and the primary cash count.
- On a verified reopen of the one-fold store the by-ID score and fold
  answers each matched the corresponding open-result component exactly.
  Scores had 27 rows and 28 columns. The fold had `test_run_id`, scores had
  neither run-ID column. Total return was 1.2% for training candidate two,
  0.6% for one and −1.2% on the sole test row for that metric.

These examples establish neither call cost nor discovery, display preference,
cross-platform parity, absence of ambiguous matches or general corruption
behavior. The separate [recipient exercise](../../audit/ws11a/round2.md#L158-L180)
covers handoff without TTR. No timing campaign or comparative prototype ran.

## Field inventory for seed v2

[Additional probe](probe_fields.R) · [Observed output](fields_observed.txt).
Run it the same way. It uses the [synthetic audit producer](../../audit/ws11a/json/probe.R#L71-L106),
a named SMA, a schedule, three candidates, a filtered sweep, a promotion and
a flat-test walk-forward session. The first attempt omitted the required
ranking expression. The recorded run supplies `desc(annualized_return)`.
The opening-state warning is expected. Output omits trailing spaces.

- The scan follows list fields and attributes (`@`), using `[]` for an
  unnamed element. It stops at functions and environments. A bare object
  label means no matching field in this example. The two explicit decodes
  of plan records and other shape checks are private research observations.
- Parent strategy identity and candidate alias maps already have native
  names. Replacing the adjacent strings by dropping their suffixes would
  collide. Promotion records, candidate views and reproduction keys
  propagate embedded plans. Filter metadata retains the objective plan.
- Both empty fingerprint collections had length zero. The live value was
  character and the reopened one a list. Align the public type and exercise
  nonempty, named and failed cases before relying on that projection.
- This inventories the suffixes of current objects. The source and
  [physical audit](../../audit/ws11a/json/README.md) cover other cases and
  fields hidden in text. No proposed shape, speed or general parity was tested.
