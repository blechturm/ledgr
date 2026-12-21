# Workstream 84 focused re-review, round 2

Role: record, independent workstream review for v0.3.0.
Status: accepted, 2026-12-21.
Authority: The maintainer accepted the Codex-drafted brief and response
together under [the brief rule](../rfc_cycle.md#briefs). See [Cut 51](tickets.yml).
Mode: Type 1
Reviewer: Claude CLI 2.1.346, Claude Opus 5.5, fresh session with a fixed synthetic rerun.
Date: 2026-12-21.
Verdict: PASS_AFTER_PATCHES

## Brief supplied to the reviewer

Mode: Type 1 focused re-review of Cut 51 workstream 84, round 2. Brief drafted by Codex for the maintainer, who requested the usual Claude CLI review rounds.

Independently verify F1–F4 in inst/design/ledgr_v0_2_3_spec_packet/ws84_close_review.md and its disposition. Are the inputs right, and do the corrections close the findings without regression? Check both clocks and end-of-window events, rollback and interrupt propagation, aliases, RFC notices and tracked article. Review the shared durable sink change and any affected optimization shapes. Give NEEDS_TYPE_2 for a design concern. Limit to the findings and correction paths. Read AGENTS.md, the brief rule in inst/design/rfc_cycle.md, tickets.yml (workstream 84 at 12233, LDG-3371 and LDG-3372 near the end) and relevant contracts.

Repository C:/Users/maxth/Documents/GitHub/ledgr, release/v0.3.0. Read/search only this repository and C:/Users/maxth/AppData/Local/Temp/ledgr-ws84-review-fcf2cab1. Compare candidate.diff (315e7a05) to corrected.diff (852d2b28) against accepted WS83. RFC and routing changes are in the checkout. See defects.log, corrections.log and corrected-recovery.log. Both full checks run separately. Use only this exact Bash command to independently run the corrected recovery probe and the reconstruction and walk-forward topics with the installed package, timeout 300000 ms.
C:/PROGRA~1/R/R-46~1.1/bin/x64/Rscript.exe --vanilla C:/Users/maxth/AppData/Local/Temp/ledgr-ws84-review-fcf2cab1/focused.R

No other shell, private data, editing, implementation, delegation, commit or push. Return a single overall verdict with concise evidence and file:line support for each finding. Distinguish your own observations and limits. Do not write a file.

## Independent review

### Workstream 84 focused re-review, round 2 (Type 1): **PASS_AFTER_PATCHES**

F1, F2 and F3 are closed, and I found no product regression. The F4 correction updated the article's content but skipped the repository's renderer, so the tracked file still fails a release check. One new test also proves less than the disposition says. Both patches are small and need no third round. Nothing here calls for `NEEDS_TYPE_2`.

### Findings to patch

**R1. Low, required: the article was rendered with the wrong tool (F4)**
- `vignettes/experiment-store.md:10,21,511` now contains raw `<div class="ledgr-callout …">` blocks. Every other tracked article with callouts uses `> [!NOTE]`-style admonitions, as this one did before the correction (`corrected.diff:1071-1110,1198-1238`).
- `tools/render-vignettes-gfm.R:3-5,69-116` exists to convert those blocks. The disposition says plain Quarto GFM output was used instead.
- **Consequence:** GitHub readers lose the callouts. The release gate `render-vignettes-gfm.R --check --all` will report the file as stale (`release_ci_playbook.md:97-99`). I read this from the code and did not run the check.
- **Correction:** run `tools/render-vignettes-gfm.R vignettes/experiment-store.qmd`, then the same command with `--check`.

**R2. Low, required: the interrupt test cannot show a rollback (F2)**
- The test empties `equity_curve` before the interrupted recovery, then expects zero rows afterwards and after reconnect (`test-state-reconstruction.R:341,348,350`). A committed delete would pass the same check.
- The disposition's "verifies the unchanged projection after reconnect" is therefore not demonstrated.
- The product risk is low:
  - The error path is properly checked against surviving rows and row IDs (`test-state-reconstruction.R:239-250`).
  - The shared helper's rollback on interrupt is checked after a real write (`test-persistence-fold-evidence.R:442-464`).
- **Correction:** delete only part of the curve, for example `WHERE equity > 1000`. Compare `rowid, *` before the interrupt, after it and after reconnect.

### Status of the original findings

| Finding | Result | Evidence |
| --- | --- | --- |
| F1 | Closed | The bar-native clock now runs through the recorded final execution, read from the proven source (`R/derived-state.R:32-40`). |
| F2 | Closed in product; test gap R2 | Recovery and the durable sink share one helper that re-raises after rollback (`R/output-handler.R:78-93,110`; `R/public-api.R:219-230`). |
| F3 | Closed | The four notices and both headers name Cut 51 and link the receiving contracts (`rfc_snapshot_verification_policy_v0_2_2_synthesis.md:11-13,126,157,175`; `rfc_snapshot_hash_rule_5_v0_2_3_amendment.md:5-7,248`). |
| F4 | Content closed; format open as R1 | The write warning and closed-file example are present, with executed output (`experiment-store.md:458-467,542-634`). |

**F1 checks**
- **Next bar:** the shared calendar still requires the final execution to be exactly the next open after the last pulse (`R/availability-provider.R:454-464`). The terminal validator was not relaxed (`R/run-finalize.R:78-90`).
- **Valued prefix:** pulses, marks and replay still stop at the last valued pulse (`R/derived-state.R:48,87,95-96`). The extra bar cannot affect a valuation.
- **False refusals:** the added bar must cover every instrument, but preparation already requires that (`R/history-substrate.R:94-112`). I found no new refusal of a healthy run.
- **Test:** it uses literal values on both clocks: a fill at 18, equity of 1000 on four pulses and 982 carried forward. It covers equal, absent and partial equity (`test-walk-forward-fold-lifecycle.R:697-736`).

**F2 checks**
- **Shared sink:** the helper's logic is identical to the sink's previous code (`before/R/output-handler.R:93-108`), so fold behaviour is unchanged.
- **Error masking:** errors caught inside recovery are handled before they reach the helper, so they cannot replace the real cause.
- **Aliases:** they are released after the transaction ends, and the test confirms the original list survives (`R/public-api.R:218`, `test-state-reconstruction.R:347`).

**Routing for F3:** `decisions.md:26` and `rfc/README.md:128` agree with the notices. The bridge row correctly stays until release closeout.

**Optimization shapes:** none of the seven is reintroduced. The bar-native query gains at most one timestamp per instrument. The session frame is built once per recovery, and the transaction helper runs once per fold or recovery.

### Are the inputs right?

Yes for F1. The prices make the fill and cash checkable by hand. `defects.log:4-39` shows the old build failing for the two reported reasons. Its F1 failure came on the bar-native pass, so the declared-session pass is a control, not a reproduced defect. For F2, the empty starting table is the wrong input for proving rollback.

### What I observed, and limits

- **My run:** the supplied command passed. Recovery reported four hashes, no writes on equality, one repair and 1001 despite a concurrent close of 42. Both topics finished with no failures, warnings or skips shown.
- **Read, not rerun:** the 1,006-expectation result in `corrections.log` and the old-build failures in `defects.log`.
- **Not verified:**
  - the diff checksums, or that the installed library matches `corrected.diff` byte for byte; it does pass both tests the old build failed;
  - a line-by-line comparison of the original RFC text;
  - an interrupt landing inside DuckDB's own commit, which the helper does not cover and did not cover before.
- **Outside this review:** both full package checks, which are running separately.

## Disposition

R1. Rendered with Rscript --vanilla tools/render-vignettes-gfm.R
vignettes/experiment-store.qmd, then repeated with --check. The
repository renderer verified the tracked article. One NOTE and two
WARNING blocks use GitHub admonitions. No raw callout div remains.

R2. The split interrupt case now removes only the last equity row.
It requires exactly two surviving split rows and compares every equity
row including row IDs before the interrupt, immediately after rollback
and after reconnect. The separate empty-destination split and embedded
repair case still deletes all equity and checks both answers.
