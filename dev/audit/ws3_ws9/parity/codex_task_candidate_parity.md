# Task: integrated parity comparison on the release candidate

Authority: release update 136 (2027-01-02). You repeat, for the release
candidate `ebc9cb24af6697e3e1bf00c7e744aa56fefc07c6`, the integrated parity
comparison that was last run on `5bec69a3e` on 2026-12-30, and compare the
candidate's results with the recorded `5bec69a3e` results.

Work in `<home>/ledgr-wt/prep-parity-candidate` (branch
`prep/parity-candidate`). If git refuses the folder, use
`git -c safe.directory=* -C <home>/ledgr-wt/prep-parity-candidate ...`
and carry on. Do not commit; I commit.

## Boundary

Public, synthetic workloads only. Open, list or search nothing in any path
containing `ledgr-research` and nothing under `E:/ledgr-data`. Do not load
or list `<home>/ledgr-wt/ws3-ws9-env/lib-research*`.

## What exists

- The record of the last run:
  `<home>/ledgr-wt/prep-parity-candidate/dev/audit/ws3_ws9/parity/integrated_comparison.md`
  (read its "Execution" section first), with the review answers
  `integrated_review_answer.md` and `integrated_review_answer_2.md` beside it.
- The launcher `pin_integrated_run.R`, the extra reads
  `pin_integrated_opened.R` and the comparator `pin_integrated_compare.py`
  in the same folder, and the recipes they source (`pin_port_all.R`,
  `pin_port_capture.R`, `pin_direct_*`, `pin_owed_*`, `pin_identity_replay*`,
  `pin_exact_replay.R` and the others named in the record).
- The recorded `5bec69a3e` outputs: `E:/ledgr-tmp/pin-port-all/prep22` and
  `E:/ledgr-tmp/pin-port-all/prep23/review-2/integrated`. Stage names and
  wall seconds of that run: `E:/ledgr-tmp/pin-port-all/prep22/times.csv`.
- Installed builds: candidate `<home>/ledgr-wt/ws3-ws9-env/lib-ebc9cb24`,
  previous `<home>/ledgr-wt/ws3-ws9-env/lib-5bec69a3` (each has
  `SOURCE_COMMIT.txt`). If the candidate library does not load or its marker
  does not start with `ebc9cb24`, install a fresh one from
  `git archive ebc9cb24af6697e3e1bf00c7e744aa56fefc07c6` into
  `E:/ledgr-tmp/pin-port-all/prep41/lib-ebc9cb24` with
  `R CMD INSTALL --no-docs --no-html` and write the marker.
- Rscript: `C:/Program Files/R/R-4.6.1/bin/x64/Rscript.exe`. Dependencies
  from the user library, as on 2026-12-30.

## What to do

1. Copy the launcher to `pin_candidate_run.R` in the same folder and change
   only what names the build and the folders: the marker check
   (`ebc9cb24`), the scratch folder (`E:/ledgr-tmp/pin-port-all/prep41`),
   and the reference for the condition check, which is now the recorded
   `5bec69a3e` run list. Recipes, seeds, run IDs and workloads stay exactly
   as they are. Keep the path redaction.
2. Run every stage of the 2026-12-30 integrated comparison on the candidate,
   in the order of `times.csv`: the 87 capture sets, the full port with its
   condition check, the opened runs and their extra reads, crossover and
   restart reruns, direct events, the identity stages, union inputs and
   precompute, exact replay, fact endpoints and constructors, stored cells,
   recovery. Do not rerun the pin `7f65733f` or `40343f75`; their recorded
   results are reused as they are.
3. Compare the candidate's outputs with the recorded `5bec69a3e` outputs,
   key by key, with the existing comparator (adapt a copy,
   `pin_candidate_compare.py`, only where it names builds or folders). Keep
   the five states of the record apart: agreement, both missing, difference,
   unavailable, untested. A pair missing on both sides earns no agreement.
4. Give every difference an owner: the cut, ticket and commit between
   `5bec69a3e` and `ebc9cb24a` that explains it. Sources:
   `git log --first-parent 5bec69a3e..ebc9cb24a`, the changed files
   (`git diff --stat 5bec69a3e ebc9cb24a -- R DESCRIPTION NAMESPACE`) and
   `inst/design/ledgr_v0_2_3_spec_packet/tickets.yml` at `ebc9cb24a`
   (`git show ebc9cb24a:inst/design/ledgr_v0_2_3_spec_packet/tickets.yml`).
   A difference with no such owner is `UNOWNED`. Do not explain one away:
   an owner needs the changed rule or line, not a plausible story.
5. Plant one defect to show the comparison can fail: change one value in a
   copy of one candidate output and confirm the comparator reports it. Keep
   the planted copy apart and say so in the report.

## Rules while running

- One R process at a time. No power plan or affinity change. Temporary
  files under `E:/ledgr-tmp/pin-port-all/prep41` (set `TMPDIR`, `TMP`,
  `TEMP`). Stop the run if free memory falls below 8 GiB.
- The drivers' own clocks run as always; no time from this run is evidence.
- The only reasons to stop: a step needs a forbidden path; free memory
  below 8 GiB; the candidate cannot be installed at all. Anything else that
  cannot be done as written: skip that case or stage, record the class and
  the fixed part of the message, and carry on with the rest. A run whose
  outcome changed against `5bec69a3e` is a finding to record, not a reason
  to stop; make the condition check record it and continue.
- Change no file under `R/`, no recipe and no recorded output.

## Deliverables

- `dev/audit/ws3_ws9/parity/pin_candidate_run.R`, `pin_candidate_compare.py`.
- `dev/audit/ws3_ws9/parity/candidate_comparison.md`, at most 70 lines:
  first line the number of `UNOWNED` differences; then one paragraph that
  says what this comparison does not cover and never counts as agreement:
  the 499 whole-column attributions against the pin, the internal
  assertions and unported recipes, the missing endpoints, deltas and worker
  evidence, the two original union sweeps, the 139 open walk-forward
  differences against the pin, and the private real-data comparison. These
  stay open or coverage limits, as `remaining_pricing.md` and
  `maintainer_table.md` record them. Then a table by evidence group
  with the five counts for `5bec69a3e` to `ebc9cb24a`; every difference
  class with count, example key and owner; what was skipped and why; the
  planted defect; stage wall seconds; DuckDB and R versions loaded; links
  to the files under `E:/ledgr-tmp/pin-port-all/prep41`. No path containing
  the user's home folder: write `<home>/`.
- Your final message: at most 25 lines, `UNOWNED` count first.
