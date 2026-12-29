# Proposal · clear the blocking formatting lint gate

Status: draft by a Codex session for the release lead, 2026-12-29, measured on `integration/v0.3.0` at `c9ee62fb`. Read by the release lead; the decision table at the end is put to the maintainer in a revised form (see `maintainer_decisions_2026-12-29.md` once decided). Not registered.


One bounded cut to remove whitespace-only findings from G1. On today’s inventory, that takes the gate from 399 findings to as many as 214 remaining. The gate is red on `integration/v0.3.0` at `c9ee62fb`. Run the cut after Cut 64, Cut 65 and WS136 have integrated, then qualify the result with the integrated candidate. This is a draft for maintainer review. Only `tickets.yml` can register or sequence it.

## Measurement

Ran the CI entry point from the clean checkout with Windows R 4.6.1, lintr 3.4.0 and styler 1.11.0. CI uses Ubuntu R release. The command, commit check, `.lintr` and blocking flag were the same. The output path points outside the checkout. The runner scanned 264 files and exited 1 for 399 findings. Raw rows are in `lint_raw.csv`. The unprojected runner record is in `scratch/lint-artifacts/`.

```powershell
& 'C:/Program Files/R/R-4.6.1/bin/x64/Rscript.exe' --vanilla tools/run-advisory-lint.R --output=E:/ledgr-tmp/ws13-prep/scratch/lint-artifacts --source-commit=c9ee62fbe31f4be3b9e9f16ded5c301e78d7ecb0 --fail-on-findings=true
```

| Linter | Kind | Findings | Recommended disposition |
| --- | --- | ---: | --- |
| `brace_linter` | Layout, 142 opening and 17 closing brace placement | 159 | Fix by moving whitespace around existing braces |
| `brace_linter` | Token changes, 27 `if`/`else` branch pairs and 60 multiline bodies | 87 | Separate decision |
| `commas_linter` | Layout, space after comma | 26 | Fix |
| `semicolon_linter` | Token changes, compound semicolon removal | 127 | Separate decision |
| Other six configured linters | Spacing and trailing whitespace | 0 | No changes |
| **Total** | **185 layout, 214 token changes** | **399** | |

| Area | Findings | Layout-only |
| --- | ---: | ---: |
| `R/` | 52 | 10 |
| `tests/` | 347 | 175 |
| `vignettes/` | 0 | 0 |
| `dev/` | 0 | 0 |
| `tools/` | 0 | 0 |
| Other | 0 | 0 |

The runner scans R files in `R/`, `tests/` and `tools/` and excludes generated `R/cpp11.R`. The other configured linters are `function_left_parentheses_linter`, `infix_spaces_linter`, `paren_body_linter`, `spaces_inside_linter`, `spaces_left_parentheses_linter` and `trailing_whitespace_linter`. There is no line-length, naming, assignment, implicit-integer, commented-code, unused-variable or `T`/`F` finding under this configuration. Wrap only when the token and comment stream still matches.

## Files still moving

The lists use `git diff --name-only origin/integration/v0.3.0...origin/<branch>`. Use the retained branch tips to repeat the overlap check before starting. The current forecasts put Cut 65 and WS136 after Cut 64 and put lint after both.

- **Cut 64, WS126**, `origin/fix/m1-ws126` at `9a8a4017a`. In `R/`: `backtest-results.R`, `evaluation-completion.R`, `promotion-members.R`, `sweep-persistence-schema.R`, `sweep-persistence.R`, `sweep.R`, `walk-forward-comparison.R`, `walk-forward.R`. In `tests/testthat/`: `test-native-selection.R`, `test-persistence-completion-evidence.R`, `test-promotion-commit-and-audit.R`, `test-return-panels-and-retained-evidence.R`, `test-selection-status-and-eligibility.R`, `test-walk-forward-fold-lifecycle.R`. Also `inst/design/contracts.md`, `man/ledgr_sweep.Rd` and `man/print.ledgr_candidate_comparison.Rd`. The joint format marker and golden fixtures are due in LDG-3449 and the final footprint can grow.
- **Cut 64, WS132**, `origin/fix/ws132-member-digest` at `355be16ef`. In `R/`: `availability-results.R`, `condition-reference.R`, `db-schema-current.R`, `derived-state.R`, `diagnostic-codec.R`, `diagnostic-decoder.R`, `diagnostic-records.R`, `fold-loop.R`. Also `tests/testthat/test-persistence-fold-evidence.R`, `tests/testthat/test-state-reconstruction.R`, `NEWS.md`, `inst/design/contracts.md`, `man/ledgr_condition_classes.Rd` and 53 audit files under `dev/audit/ws132/`. Forecast §1 says correction round 2 had yet to be pushed.
- **Cut 65, WS127**, `origin/plan/m1-cut65` at `cb9d68e56`. The triple-dot diff contains the WS126 list above plus `dev/audit/m1/cut65.md`, `dev/audit/m1/cut65-review.md` and `dev/audit/m1/exports65.R`. The WS126-to-Cut-65 proposal diff is those three files. The implementation is pending. Its proposal points to `R/sweep-retention.R`, `R/evaluation-completion.R`, `R/sweep-persistence-schema.R`, `R/sweep-persistence.R`, `R/sweep-filter.R` and the native-inputs, retained-evidence and deliberately saved-subset tests. Cut 72 names `R/backtest-results.R` as a shared reader surface. Recheck the implementation diff once published.
- **Cut 72, WS136**, forecast and accepted proposal. `R/backtest-results.R` and `R/availability-results.R`, with `tests/testthat/test-completion-and-valuation-disclosure.R`, `test-result-reads-and-explanations.R`, `test-plan-and-result-disclosure.R` and `test-standard-metrics.R` identified for the run displays and D1 continuation. Also `man/print.ledgr_backtest.Rd`, `inst/design/contracts.md`, `NEWS.md` and `dev/audit/cut58/ws119/gallery_replay.R`. Implementation diff source not found. The proposal and Tickets bind the pre-lint overlap, including reconciliation on Cut 65’s retained readers.

Keep overlapping files untouched by lint cleanup until all three integrations land. The layout findings already overlap `test-walk-forward-fold-lifecycle.R` (WS126 and the Cut 65 branch), `test-persistence-fold-evidence.R` (WS132) and `test-result-reads-and-explanations.R` (WS136). Ask each open owner for their diff before cutting, reserve one short layout-only merge window and rebase remaining work once on the integrated result. Mechanical line churn can still cause textual conflicts, especially in the fold, result reads and long topic tests.

## Proof and close

Recount on the retained tree. Edit only flagged spans and adjacent indentation or wrapping. Run `parse_equal.R` with the before and after copy of **every** changed R file. Reject additions, deletions and non-R changes in this cut. The checker compares ordered terminal token kinds and exact text, including comments, then compares the R expression trees with source references disabled. This also catches a changed expression boundary from a newline. Review the diff for whitespace only and UTF-8/ASCII, with the repo’s optimization style for hot paths.

**Self-test.** In `scratch/before/` and `scratch/after/`, rewrapped `R/determinism.R` and `tools/run-advisory-lint.R`, and spaced commas in `tests/testthat/test-native-run-record.R`. All three pairs passed with exit 0. Changing `500L` to `501L` failed with exit 1. An added comment, an altered 2,000-character string literal and a newline that changed the expression tree also each failed with exit 1. Results are in `scratch/parse-self-test.log`.

**Size.** 399 findings across 70 files and 228 distinct flagged lines. The layout cut starts from 185 findings across 29 files and 141 distinct flagged lines. Budget roughly 140–275 lines touched, allowing for displaced braces and adjacent reindentation. This is a planning estimate from the flagged lines. Recount after integration and spot-check longer hunks before accepting that estimate.

Run the whole suite in the combined qualification once for the retained tree, and run the debug comparison. The frozen release qualification covers both debug modes. Rerun the same blocking lint job on the integrated tree and retain the zero-findings record when it passes. If token-changing findings survive the recount, return their exact list before calling G1 clear. This proposal alone cannot clear the present inventory.

**Identity impact.** No product identity movement expected. Same parsed data, code and strategy expressions mean the same snapshot, config, native record and result inputs. The source-byte search used `rg` for file digests, SHA/MD5, `readLines`/`readBin`, strategy source and deparse in `R/`, tests, tools and terminal/pin harnesses. `R/strategy-identity.R` hashes prepared text and `R/determinism.R` deparses expressions. Strategy tests and the terminal fixture inspect or pin identity values. `R/parallel-workers.R` does hash package R files (or installed lazy databases) and the DLL and metadata for worker bootstrap agreement. Those bytes and the archive/commit digests can change. Check agreement within each build. Terminal build provenance binds HEAD, clean tracked inputs and native output digests. Pin-extraction digests cover independent references and test file hashes cover database evidence. The search found no expected literal hash of a changed package R file used as a durable identity. Any moved strategy source hash, changed snapshot/native/output identity or bootstrap disagreement on one build falsifies the expectation. Repeat the source-consumer check on the integrated diff and route any difference with the identity record. Cut 64 requires maintainer review of timing-gate applicability after any R/src edit.

## Maintainer decisions

| Decision | Recommendation | Strongest alternative and consequence |
| --- | --- | --- |
| Scope | One parse-identical cut after the affected work integrates. Accept the whitespace proof at cut close. Require zero findings for G1 before certification. | Expand the cut to include specific token edits. It can clear G1 in one pass, with a larger review and a different proof for those edits. |
| Non-layout findings | Leave all 214 out of this cut and seek a separate disposition if they survive the recount. G1 stays red until they are resolved. | Authorize both classes in this cut, with exact expected token differences and targeted identity checks. That combines the gate work but loses the pure whitespace claim. |
| Areas | Include linted `R/`, `tests/` and `tools/`. Leave `vignettes/`, `dev/` and other unscanned paths out. | Leave tests out too. Smaller source diff, but existing test findings keep G1 red. |
| Policy after cleanup | Keep G1 blocking with the existing configuration, as Cut 71 records. | Make the job advisory. CI would accept findings and the maintainer would need to amend the certification gate. |

Sources are Cut 71 “Lint,” Cut 72 “Sequencing,” the accepted forecast §1, the three branch diffs, the WS13 amendment rows 20 and T5, and `contracts.md#contract-verification-release-gates`.

