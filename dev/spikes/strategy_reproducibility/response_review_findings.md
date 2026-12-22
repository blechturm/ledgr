# When did the recorded strategy change its trades?

Role: executed input to the [Stage 4 review](../../../inst/design/rfc/rfc_strategy_reproducibility_v0_2_3_response_review.md), 2026-12-22.
Authority: observations only. No proposed analyser or helper composer ran.

Windows x64, R 4.6.1, English_United States.utf8, DuckDB 2.0.1, dplyr 1.2.1,
rlang 1.3.0. Install ledgr 0.3.0 from `28d8053d` into a separate library
on `R_LIBS`. Use that checkout with the [runner](response_review_probe.R)
and record present. From the repository root run
`Rscript --vanilla dev/spikes/strategy_reproducibility/response_review_probe.R --check`.
For new observations replace `--check` with a new directory. Four fresh
processes, debug on, synthetic inputs only. The original [probe](probe_findings.md)
remains separate.

## What ran

[Author](response_evidence/author.csv) and [reader](response_evidence/reader.csv)
use the **current public path**. Nine AAA closes and opens of 10 through 18,
1,000 cash, zero costs, seed 42, same parameters. Close, copy, verify, read
without trust, then recover the synthetic code with trust and run new IDs.
All eight pairs had matching source and configuration hashes. Each share
fills at 11 and gains 7. These are quantities, with final equity in parentheses.

| Changed between processes | Author | Reader | Control |
| --- | ---: | ---: | --- |
| Workspace `summary.lot` absent | 2 (1,014) | 1 (1,007) | Prepared author function already returned 1 |
| Direct user option 2 to 7 | 2 (1,014) | 7 (1,049) | Parameter stayed 2 |
| `digits` 3 to 7, target uses formatted length | 4 (1,028) | 8 (1,056) | Explicit digits stayed 4 |
| Treatment to sum contrasts, target uses fitted intercept | 1 (1,007) | 2 (1,014) | Explicit contrast stayed 1 |

The [scope rows](response_evidence/scope.csv) separate public classification,
internal WS85 preparation, and diagnostic calls to the existing builder with
an empty map or a supplied `stats::median` where needed. Those last two columns
show R lookup even for refused code. They confer no admission. The second
call reuses each function. WS85 refused both contrast strategies and the
ordinary formula controls, yet admitted the explicit global read in a formula.
Changing collation to C reversed character order. Radix order held.
[Registering a method](response_evidence/registered.csv) changed the very
same prepared function from 1 to 7.

## Other checks and limits

- [External lookup](response_evidence/fallback.csv) never read the active or
  delayed bindings. The verified median binding had a different environment
  label and the identical function. [Formula column](response_evidence/column.csv)
  tiers did not move when a workspace value appeared.
- [Helper definitions](response_evidence/helpers.csv) compare two closures
  using the package comparator. Only the replacement wrapper sees the new
  private leaf. The original listed functions and root expose no direct conflict.
- [Scanner counts](response_evidence/sizes.csv) cover 639 literal inputs on
  this checkout, including new WS85 tests. The [provider rows](response_evidence/corpus.csv)
  show the three of 509 admitted literals with unqualified mapped exports
  outside ledgr. The runner captures literals from the existing WS85 scanner,
  re-prepares them and never runs their bodies. This is no user prevalence estimate.
- [Namespace loads](response_evidence/providers.csv) are sequential deltas
  on this host. [Passive inspection](response_evidence/inspection.csv) left
  dplyr unloaded. This does not discharge WS85 F2's evaluation sentinel.

All eleven CSVs reproduced with the package and design scope unchanged.
Appending `--gut` removed the reader's direct option change. The checker
failed on that row alone (7 to 2 shares, 1,049 to 1,014). No workers,
cross-host, speed, general equivalence or complete sandbox claim.
