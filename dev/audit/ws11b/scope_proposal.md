# WS11b proposed implementation scope (unnumbered)

> **Superseded** by [implementation_proposal.md](implementation_proposal.md)
> and [deferrals.md](deferrals.md) after the independent challenge. Kept as
> the pre-challenge record.

**Status:** proposal; no implementation, ticket, cut or workstream number is
authorized. M1 holds Cuts 59–65, WS120–127 and LDG-3440–3451; numbers for
anything below wait for the next allocation. Agent-drafted by Claude.

The v0.3.0 scope freeze admits only (1) correctness or data-integrity
defects, (2) material obstacles to one of the six research tasks, and (3)
requirements for reliable certification or publication.

## Necessary before v0.3.0

### P1 · By-ID promotion reader refuses unknown and foreign runs (correctness)

- **Defect:** `ledgr_run_promotion_context(exp, id)` returns `NULL` for a
  nonexistent run and returns the audit of a run that belongs to another
  snapshot in the same store file; the help says `NULL` means a direct run,
  although a promotion whose audit write failed also reads `NULL`.
  Evidence and five-case table: [promotion_context/README.md](promotion_context/README.md).
- **Repair:** resolve the run in the experiment's snapshot with the existing
  run-store lookup and refuse `ledgr_run_not_found` before reading; reword
  the `NULL` meaning in all three readers' help ("no promotion audit is
  stored: a direct run, or a promotion whose audit write failed"). No new
  class, persistence requirement or function.
- **Witnesses:** cases 4 and 5a refuse; cases 1–3 unchanged; planted fault
  removes the lookup. Topic file `test-promotion-commit-and-audit.R`.
- **Affected contract:** `contract-promotion-commit` (one sentence on the
  reader's refusal and the meaning of `NULL`). NEWS line.
- **Review:** Type 1 (implementation against an accepted direction);
  independent of the implementer.
- **Dependencies:** touches `R/promotion-context.R`, which M1's Cut 62
  (promotion audit equality, stricter admission) may also touch: sequence
  after or coordinate with Cut 62; revalidate after Cut 63.

## Candidate v0.3.0 items needing a maintainer decision

| Item | Evidence | Classification | Proposed handling |
| --- | --- | --- | --- |
| P2 · Sweep and review prints can show a constant setting and hide a varying one at 80 columns (Cut 58 F17 order takes the first three settings in declaration order), so two rows can look identical with different metrics | [workflows W8](workflows/README.md), task 5 evidence | Presentation defect introduced by Cut 58; values intact | Small presentation repair: among settings, prefer those that vary across the printed rows before taking declaration order. Display only; no value or contract change beyond the Cut 58 printing sentence. Type 1. Otherwise teach in WS12. |
| P3 · `print()` of a history frame fails after dplyr `select()`/`mutate()`; the header goes stale after `filter()`/`head()`; metadata helpers refuse or adapt correctly | [workflows W1](workflows/README.md), `history_verbs.csv` | Discoverability/teaching; no silent wrong value | Recommended: help sentence plus WS12 teaching of `as_tibble()` first. A presentation-only print fallback can wait for v0.3.1 unless you judge task 2 obstructed. |
| P4 · NEWS does not name the `provenance` argument removed from the fact constructors (Cut 57); both private adapters broke on removed public inputs | [surfaces E3](surfaces/README.md) | Publication accuracy (companion-facing) | One NEWS line through WS12; adopt the NEWS rule in the [C10 proposal](c10_decision_proposal.md) item 5. |

## Recommended deferrals

| Item | Route |
| --- | --- |
| Fold-to-run function; `close(wf)` | Not justified: the verified recipe is `wf$folds$test_run_id` then `ledgr_run_open()` live and reopened ([navigation](navigation/README.md)); teach in WS12. |
| Name `wf$test_runs` elements by `fold_seq` (positional trap) | v0.3.1 convenience; WS12 warns against positional access now. |
| Pulse snapshot built from a stored run (indicator recomputation without the author's objects) | v0.3.1 convenience ([workflows W2](workflows/README.md)). |
| `candidate_summary` as a bindable table | v0.3.1 convenience; revalidate with M1's format transition. |
| Narrower catalogue-edit invalidation of precomputed features | v0.3.1 indicator work if a representative workload shows real rebuild cost ([boundary](boundary/README.md)). |
| Provider-attestation consolidation | v0.3.1 indicator certification (Cut 58 referral). |
| Pre-CRAN export retirements and consolidations: `ledgr_run_promotion_context()`, `ledgr_run_fills()`, `ledgr_opening_from_broker()`, `ledgr_indicator_dev()`, folding `ledgr_walk_forward_scores()`/`_folds()` into `open()`, return-projection consolidation, renaming the extracted `strategy_identity` digest field | C9 export decision before CRAN ([surfaces H1/H4](surfaces/README.md)); none meets the v0.3.0 freeze except P1. |
| `ledgr_indicator_dev()` help: windows are raw last-N bars, not the engine's session-aligned, gap-treated window | WS12 help fix now; retirement pre-CRAN. |
| Diagnostic column meanings (`sizing` stage, `target_before_risk`, `target`, `quantity`) only in contracts | WS12 help text ([workflows W3](workflows/README.md), [analysis C5](analysis/README.md)). |
| Sparse parameter-search research (revision 66) | v0.3.1 private study; strict-lattice eligibility is M1's Cut 62 correction. |

## Outside WS11b but found in passing

- The CI minimal job installs without TTR, and `test-native-run-record.R:55`
  calls `ledgr_ind_ttr()` without an optional-provider guard; the blocking
  formatting lint reports 386 findings on the pre-Cut 58 base. Both predate
  Cut 58. The Cut 58 CI record names them; a small guard is a certification
  item for the maintainer to route.
