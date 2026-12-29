# WS123 · Cut 61 qualification handoff

Role: record
Status: draft
Authority: For the release lead. Independent review remains provisional
pending maintainer acceptance of the brief and responses together.

[fix/m1-ws123 at 3e47ed893c1241aa070154dbf17a2ce880388f36](https://github.com/blechturm/ledgr/commit/3e47ed893)
merged dc0d9b4a into 0344f5d4 before qualification under lead update 35.
[Cut 61](cut61.md), [review](cut61-review.md), [amendment](https://github.com/blechturm/ledgr/commit/7e4f1d81),
[technical record, provisional review and commands](https://github.com/blechturm/ledgr/blob/3e47ed893/dev/audit/m1/reopen/technical-123.md).
The [product delta](https://github.com/blechturm/ledgr/compare/dc0d9b4a...3e47ed893)
covers stored clock derivation and use, external locator comparison,
public reader help, contracts and regression witnesses. No schema,
binding, execution identity, economics or publication change. Keep Cut
70's recovery hunk after this one and repeat with Cut 68 and Cut 64.
The RFC's two artificial proof limitations remain unchanged.

## Installed production and alias evidence

Windows 11 x64 build 26300, UCRT R 4.6.1, installed ledgr 0.3.0, DBI
1.3.0, DuckDB 2.0.1. Logs on E:/ledgr-tmp/M1-WS123-3e47ed893.
Private merged-lib first. Debug set before load. Ran the seven
technical probes and the installed correspondence check
and the historical completion-reader substitution, debug off, exit 0
throughout. No existing research store used.

- Both clocks reopened, copied, reconstructed and recovered zero and
  two valuations without replay. Lost prefix rows and contradictory
  completion refused as terminal evidence, removed stop as corrupt.
  The funded rotation, split intraday continuation, declared P2,
  prepared clocks, missing and restored external sources passed.
- Original DONE and PARTIAL reuse kept research evidence without test
  execution. Successful rescoring rewrote the session. Refused alternate
  IDs, injected failure and later refusal preserved the prior publication
  including both native grid tables. Later refusal kept 18 test scores,
  restart returned 36 scores, final append rolled back in full.
- [Windows controls](reopen/windows-source.md) under the approved
  exception only. Run windows-cases.R at each debug setting, setting
  TEMP, TMP and TMPDIR before R starts to the same fresh long user temp
  directory and then its distinct short alias. The printed temp roots
  confirmed M1-WS123-Windows-3e47ed893 and M1-WS1~1. Each of four runs
  completed both unchanged cases with 21 and 66 passing expectations.
  Checked both reports in each log because the runner continues on
  failed expectations. Also ran windows-source.R in each mode using the
  long parent. Removed the empty temporary directory after the runs.
- With both modes and spellings the missing original returned
  ledgr_snapshot_source_unavailable, keeping DONE and marking matching
  unfinished attempts FAILED. Other absent and moved copies gave
  ledgr_run_hash_mismatch, contradictory declaration ledgr_invalid_config,
  substituted root ledgr_run_snapshot_mismatch. Restoring the original
  returned DONE. Read-only reconstruction and conflicts kept the prior
  state. No change to DONE open's existing limited binding check.

**Provisional Type 1 PASS for merge and local evidence.** review123
independently checked 341 inputs against the merge and staged source,
the patch against dc0d9b4a, the installed controls and all Windows logs.
No material finding. Resolves the local 8.3 gap.

## Combined and dedicated qualification

The lead's q4 at bb32b44e5 merges this exact WS123 commit onto 51dec905e.
The combined debug suite passed 17,708 expectations. Windows UCRT R 4.6.1
and WSL Ubuntu 24.04.4 R 4.6.0 checks both reported Status OK including
tests and vignettes. Windows installed comparison matched all 63 outputs
on 12 workloads. Same tarball SHA256
88727c1cfe50954b5db69ce0cc084bc5b8a52bb4ffe5eaf4d079d2c7d4926ebd.
See the lead's q4 driver.log, 14:38:49 to 15:53:11 local on 2026-12-29.

[Dedicated dispatch](https://github.com/blechturm/ledgr/actions/runs/52531380345)
at the exact implementation merge. [Windows job](https://github.com/blechturm/ledgr/actions/runs/52531380345/job/162525686409)
passed on Server 2022 UCRT R 4.6.2 including cold README, package check
(0 errors, 0 warnings, three notes on incoming, top-level files and
long examples) and identical debug comparison. The Ubuntu minimum and
4.6.0 jobs passed. The Ubuntu release check and comparison passed.
The release job also completed successfully including coverage.

**The overall workflow is red.** Blocking lint reported 394 findings in
264 scanned files, one finding in a WS123 file on an unchanged line,
test-persistence-run-lifecycle.R:138 from 1ededc2562. No WS123 touched-line
findings. WS13 retains that scope.

**Provisional Type 1 PASS for WS123 qualification.** review123 independently
verified combined correspondence, checks, tarball digest and dispatch
including Windows. Recommend WS123 and Cut 61 close subject to maintainer
acceptance of the briefs and reviews. No release certification claim.
