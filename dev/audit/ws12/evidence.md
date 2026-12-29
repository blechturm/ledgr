# WS12 · Execution and rendering, 29 December 2026

[Three drafts at 508e9a01](https://github.com/blechturm/ledgr/tree/508e9a013d4226402b196e817015e23acfdbd1dc/dev/audit/ws12).
Reused the [private install and recipe](https://github.com/blechturm/ledgr/blob/6e38afe3/dev/audit/ws12/evidence.md#how-to-repeat-the-checks)
from integration `65ac3a8d818545390a63aa1dbe10083ac2883111`.
Windows 11 x64 build 26300, R 4.6.1 UCRT, ledgr 0.3.0, schema 136,
duckdb 2.0.1, DBI 1.3.0, dplyr 1.2.1, tibble 3.3.1. Serial
`Rscript --vanilla` sessions with fresh temporary working directories
outside the checkout. Checked installed path and namespace, no pkgload.
Executed every visible R chunk in order, including folded code.

| Each article | UTC decision → attempt | Before → target → after risk → held | Evidence |
| --- | --- | --- | --- |
| DEMO_02 | 2018-01-26 → 2018-01-29 | 0 → 10 → 10 → 10 | BUY 10 at 65.52536585 |
| DEMO_01 | 2021-12-14 → 2021-12-15 | 0 → 10 → 10 → 0 | insufficient cash, no matching fill |

- **Quickstart 4/4.** Both decisions, 1,463 fills, completed window and
  16 cash refusals. Each article closes its run and snapshot handles.
- **Reading a Run 15/15.** At the 14 December close, equity was
  17,733.21 and positions 16,978.65 (95.7%). Neither buy filled next
  open. Cash stayed at 754.55539518. For DEMO_01 the cost was
  1,106.86350211. Subtracting before rounding gives 352.31.
  Reverse lookup found the January fill, skipped missing attempt times
  and reconciled +10 shares with −655.25. Return, drawdown and closed trades
  matched the summary within 1e-10 (87.65%, −7.08%, 728).
- **Experiment Store 12/12.** Renamed writable copy, disposable original
  gone. Verified embedded snapshot, one run, quantity 10, native 20-bar
  average, source hash verified, no recovered function. Both purchases
  agreed. Only the working copy gained the revised snapshot. At 70 the
  same ten shares cost 700 and filled with the same starting cash.
  Reopened the original evidence and compared the full refusal row.
  Both files could be renamed and restored after closure.

**Independent control on this host.** Traced `ledgr_passed_warmup()`
before attachment. Counted 1,260 calls in creation, removed the local
rule, then counted zero during receipt and inventory. All four focused
summary reads agreed with the overview. Restored the local rule for
the explicit rerun and counted 1,260 calls again. The received bytes
matched before inspection, after inspection and after the extension.

**Rendering.** Used pkgdown 2.2.1, Bootstrap 5.3.8, Quarto CLI 1.6.42,
quarto 1.5.1, knitr 1.52, rmarkdown 2.32 and Pandoc 3.4. In scratch,
`init_site()` and one `build_article()` at a time used the package
DESCRIPTION, extra CSS, review navbar and local source links. Checked
the private namespace path on load. Pandoc made the index.
Checked all local links, anchors, assets, disclosure labels and parsed
the rendered code back to the same R expressions as the drafts.
Inspected static Edge previews at 1,200 and 390 pixels. Tables fit.
Long code and console lines scroll horizontally. No interactive browser
or external-link test, full-site build, installed-guide qualification
or second-host receipt. No pending API assumed.
