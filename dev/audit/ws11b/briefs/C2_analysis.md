# WS11b agent C2: sweep analysis, decision explanations, indicator discovery

Agent-drafted by Claude from the maintainer's brief. Read
`E:/ledgr-tmp/ws11b/briefs/common.md` (binding) and the maintainer brief.

You own maintainer-brief **C3, C5 and C6**. Area folder:
`dev/audit/ws11b/analysis/`; scratch `E:/ledgr-tmp/ws11b/analysis/`.

- **C3:** a realistic parameter sweep (strategy and feature parameters, at
  least a two-dimensional grid with missing combinations, overlapping names
  between strategy and feature parameters, a structured setting and a
  non-scalar parameter, plus failed and incomplete candidates). With public
  operations and ordinary R (base, dplyr, tidyr), do every task the brief
  lists, live and after `ledgr_sweep_save()` / `ledgr_sweep_open()`. Record
  the shortest code for each, where it needs internals, and whether a public
  projection is justified. The Cut 58 print-time parameter columns
  (`ledgr_param_columns()` is internal) are a presentation; keep the
  evidence-bearing selection population (sweep rows, review `ranked`)
  distinct from presentation tables.
- **C5:** a multi-instrument portfolio rebalance (several instruments, sizing
  with rounding, existing positions, a risk adjustment, a cash refusal).
  Reconcile every quantity the brief lists with public calls
  (`ledgr_run_explain()`, `ledgr_results()`, `summary(bt, what = )`, fills,
  equity) and compare with the single-instrument explanation workflow. Keep
  historical explanation separate from prospective preview. Gaps go to the
  existing v0.3.1 investigation unless they meet the scope-freeze criteria.
- **C6:** indicator discovery (`ledgr_indicator_list()`,
  `ledgr_ind_ttr_outputs()`, `ledgr_ind_ttr_warmup_rules()`, help),
  outputs and warm-up, recorded preparation of an existing run
  (`ledgr_run_preparation()`), and a multi-output indicator compared with
  price history using the current API (`ledgr_pulse_features()`,
  `ledgr_pulse_wide()`, `ledgr_history_*`). Preserve the brief's
  distinctions (restated prices, decision-time information, warm-up, missing
  sessions and carry, recorded preparation vs actual consultation). Use the
  existing TTR and native examples. No catalogue expansion.

M1 owns retained return/equity/trade export corrections and performance
admissibility: read their accepted decisions and tag dependent findings.

Deliver `README.md` with the findings table first, verified shortest public
examples (for the WS12 handoff), then a section per question, then the
evidence index.
