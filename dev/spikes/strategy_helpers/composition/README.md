# Composition spike inventory

Role: record, [WS11 composition charter revision 2](../charter_v2.md).
Status: working evidence and closeout by Codex, 2026-12-21.
Authority: the maintainer accepted the [focused review](../charter_v2_review.md)
framing and revision 2 on 2026-12-21. Spike only. No product decision.

**Green under [revision 2, lines 135-138](../charter_v2.md#decision-and-closeout).**
The two callers matched through the edit, workers and recovery, and the
[independent reviewer](review.md) reproduced the evidence and the capture
failure. The review framing awaits maintainer acceptance. Seed v2 can use
private scope inside one stored function as a feasible option for this pair.

## Reproduce

From the checkout root, use installed Cut 51 (`1ededc25`) on the R library
path, debug on, Windows x64, R 4.6.1 and the [recorded environment](evidence/environment.csv).
The checker accepts existing design edits and guards package scope across the run.

```powershell
$env:LC_ALL='C'
$env:LANG='en'
$env:LEDGR_INTERNAL_DEBUG='1'
Rscript --vanilla dev/spikes/strategy_helpers/composition/check.R
Rscript --vanilla dev/spikes/strategy_helpers/composition/check.R --gut
```

[run.R](run.R) takes a new output directory instead. Scratch contains the
author's copy of [research.R](../research.R), a sealed synthetic snapshot
(nine daily AAA bars at 10 through 18, 1,000 cash, zero cost, seed 42),
and the recipient's renamed closed copy. The fresh recipient has no script.
Both processes start with `--vanilla`. Worker startup files are suppressed.

## Evidence and fault

[inputs.R](inputs.R) checks the selected transition pair in a base-parent
environment, then [compose.R](compose.R) embeds the inner definition in a
private function scope on each call. The [stored text](evidence/source.csv)
shows both meanings of `limit_step`. The control inlines the arithmetic.
Default inspection returned verified text without a function. The inspection
branch precedes parsing behind explicit trust (`R/strategy-extract.R:201-249`).
Only the synthetic strategies were trusted.

[Author](evidence/author.csv) and [recipient](evidence/reader.csv) matched.
In the caller with a name clash, the inner edit changed fills from 2/2 to
1/1/1/1. In the other, 2/2/2 became six single shares. Each edit changed
source and configuration. [Comparisons](evidence/comparisons.csv) use all
columns of seven result tables before CSV formatting. They remove only run
IDs and the corresponding event ID prefix. Edit rows measure change. Different
source across forms is allowed. The source display trims line-end spaces.

[Candidates](evidence/candidates.csv) and [sweep comparisons](evidence/sweeps.csv)
cover both goals, identical execution seeds, retained returns and closed
trades. The fixture never sells, so closed trades are empty. [compare.R](compare.R)
excludes the three timing columns and generated sweep IDs. Strategy-specific
provenance is checked against its own run separately. No warnings or errors.

The ordinary [checker](check.R) reproduced seven CSVs. In scratch, `--gut`
removed the inner scope only for the baseline composed caller with the clash.
One purchase of four replaced two purchases of two, moving equity from 1,026
to 1,028. Recovery faithfully repeated the wrong trade. Both sweep paths
diverged from the control. Six CSVs differed and the checker exited 1.

Nothing was removed from ledgr. Flat insertion was demoted to fault injection.
No second resolver, custom provenance or package changes were needed for this
pair. General binding safety, per-pulse closure cost, MASK-1, SOURCE-1 and
unexercised product paths remain open.
