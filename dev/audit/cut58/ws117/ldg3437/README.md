# Cut 58 WS117 LDG-3437 evidence (stable short labels)

Track 1, branch `cut58/track1`, on top of the track 2 merge (`91824940`,
experiment store schema 136). No further schema bump: generated labels are
new writes under 136.

## Change

`R/param-grid.R` is the only product file. A generated label is `c` and
the first seven hex digits of the rule-1 hash of
`list("ledgr.candidate_label", 1L, strategy, feature)` over the constructed
records. A component grid row (`ledgr_feature_grid()`,
`ledgr_strategy_grid()`, a rectangular data frame) pairs with an empty other
side, which is the candidate crossing produces when that side is omitted,
so a pair has one label on every route. Only a label whose seven digits
repeat another generated label, or equal an authored name, in the same grid
grows, to the shortest prefix of its pair hash unique in that grid. The
executable grid gains `generated` (logical, one per label);
`ledgr_grid_add_baseline()` and every grid build re-resolve the generated
labels from the pairs, so adding an authored name can lengthen a generated
label, and crossing recomputes labels from the crossed pairs instead of
composing component labels. Authored names are kept; duplicates still
refuse with `ledgr_duplicate_executable_grid_labels`, identical generated
pairs with `ledgr_duplicate_grid_labels` (rectangular frames keep
`ledgr_duplicate_grid_rows`). The old `ledgr_grid_keys()` /
`ledgr_grid_labels()` (`ledgr.grid_label`, twelve digits, role prefixes,
`feature_x/strategy_y` composition, `features_empty`/`strategy_empty`) are
removed. Every stored label field takes the grid's labels unchanged, so no
other file changes; `ctx$run_id` in sweeps and walk-forward training is
the task label (`R/sweep.R`, unchanged) and follows.

## Files

| File | What it shows |
| --- | --- |
| `fault_check.R`, `fault-check.csv` | One planted fault per new witness in a scratch copy, its topic file run with debug on: 11 of 11 red. |
| `identity_compare.R`, `identity-compare.csv` | Base (`E:/ledgr-tmp/c58/base-lib`, `d22beb29`) against the installed candidate, each in its own process, on fixed pairs and a strategy that does not read `ctx$run_id`: crossed, rectangular-through-strategy-grid and mixed (authored baseline) grids. 21 of 21 rows as intended. |

Equal on base and candidate: every sweep row's candidate row, execution
seed, both parameter hashes, feature-set hash, status, final equity, trades
and Sharpe (three grids, seeded); seeded and unseeded walk-forward session
IDs, test run IDs, all score rows matched by fold, window and candidate key
(key, seed, both hashes, status, metrics), selections by fold (candidate key,
test run ID, source); `runs` (run ID, config hash, snapshot hash) for every
run, generated run ID included; `walk_forward_sessions` (session ID, grid
hash); a promoted run's equity. Different, as intended: the generated
labels and the selected labels (base `feature_3fa4b8f5d488/strategy_7af3cc2fd2e9`
style, candidate `cab0afd8` style). The authored name `flat` is equal.

## Witnesses

- `test-native-sweep-inputs.R`, "generated labels are c and seven pair-hash
  digits and grow only where one grid repeats them": the pair hash is
  computed independently (XDR v2 body, SHA-256). Every route (strategy grid,
  rectangular through `ledgr_grid_cross()`, both grid orders, feature grid,
  feature-only and two-sided crossings, a direct data-frame sweep), the same
  pair keeping its label in other grids, a controlled shared-prefix grid
  found offline (qty 75827/84552 share eight digits and grow to nine;
  28472/34294 share seven and grow to eight; the other label stays at seven,
  and each alone keeps its base), re-resolution under crossing, an authored
  baseline named with an existing generated label through
  `ledgr_grid_add_baseline()` (authored kept, generated grows to eight),
  mixed and author-named grids, duplicate authored names (named grid and
  baseline) and duplicate generated rows.
- `test-native-sweep-inputs.R`, "generated labels reach every stored label
  field and their bindings verify on reopen": sweep `candidate_id`, retained
  returns and trades, `sweep_parameter_map.label` (whole map) and
  `sweep_candidates.candidate_id` of a saved subset in its own order, the
  subset reopened; a changed label on an unsaved map row and on a saved row
  (both tables) refuses; the promotion context `candidate_id` on a reopened
  promoted run; `walk_forward_grid.candidate_label`,
  `walk_forward_evaluations.candidate_label` for training (test rows keep the
  test run ID), live and reopened `wf$selected$candidate_id`,
  `ledgr_walk_forward_grid()` labels, and a changed member label refused by
  the grid binding.
- `test-candidate-evidence.R`, "in sweeps and walk-forward training
  ctx$run_id is the candidate label and a promoted run sees its run ID": the
  strategy holds the last hex digit of `ctx$run_id` in shares and ignores its
  settings. The sweep sees exactly the independently computed labels and its
  final equities are `1000 + 7 * digit(label)`; the promoted run sees
  `promoted` (13 shares, 1091); in walk-forward training the labels decide
  the winner (the second row, digit 2), the test run carries that row's
  settings and sees its own test run ID (its digit in shares).

## Checked-in captures

Fresh renders of a scratch copy against the installed candidate; only
chunks whose labels changed were replaced (`splice_blocks_v1.R`), every
other line as it was.

- `vignettes/sweeps.md`: grid print, sweep print, candidate table, retained
  returns, external metric input, wide returns, reopened returns, failed
  sweep table, review top, selected row, promotion context
  `selected_candidate`. The per-process sweep IDs of the sweep print and the
  retained-returns table are kept at their old values; the two chunks that
  differ only by save time were not replaced.
- `vignettes/walk-forward.md`: fold table and candidate print (labels only;
  fold hash, session, seed and hashes unchanged).
- `vignettes/minimum-variance.md`: the sweep table.
- `vignettes/quickstart.md`: the sweep table and the candidate print. The
  candidate print was stale from earlier cuts (seed, strategy, snapshot and
  feature-set hashes, missing quantity-step lines); it is replaced whole by
  the fresh render, whose other chunks already matched it, so the example's
  identities agree.

Labels agree across examples (the walk-forward selection `cd7cc551` is row
5 of the sweeps grid).
