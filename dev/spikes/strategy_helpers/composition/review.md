# WS11 composition spike | Type 1 independent execution review

Role: record, independent review by Codex, 2026-12-21.

Status: draft. The reviewer did not execute the original stage.

Authority: provisional. Codex drafted the brief at the maintainer's request.
The maintainer must read the brief and review together and accept the framing
(`inst/design/rfc_cycle.md:356-360`).

**PASS.** The evidence supports green under `../charter_v2.md:135-138` for
the selected pair and both callers. No findings or disagreements. This
supports further design only.

**Independent check of inputs.** The standalone rule caps a purchase at two.
At goal six the local cap of four binds only in the first caller
(`../research.R:2-7`, `inputs.R:2-31`). With 1,000 cash and a final price
of 18, buying two each at 11 and 12 leaves 954 cash and 1,026 equity.
The plain caller buys two more at 13 for 1,036 equity. The separate edit
reduces each purchase to one and gives 1,022 and 1,027. Both forms match
these calculations and both identities change within each form
(`evidence/author.csv:2-9`, `evidence/comparisons.csv:2-25`).

**Scope and comparisons.** I reviewed Cut 51 at `1ededc25` and the local
spike. The pair qualifies before generation. The stored block preserves both
meanings of `limit_step` by lexical scope (`inputs.R:34-85`,
`evidence/source.csv:9-21,47-59`). Default inspection stays outside the
verified trust branch that parses source (`R/strategy-extract.R:180-193,225-249`).
The recipient used a closed copy, fresh process and new IDs (`run.R:10-25`,
`session.R:22-26,79-91`). All seven result tables, including timestamps and
diagnostics, matched across forms and on recovery. Fresh source and config
identities held. Both goals matched across forms and serial versus two workers
at the same execution seeds (`session.R:30-62`, `compare.R:6-54`,
`evidence/sweeps.csv:2-17`). Purchases exercise fills. Closed trades are empty.

**Rerun and fault.** From the checkout root in `evidence/environment.csv:2-3`
I ran `Rscript --vanilla dev/spikes/strategy_helpers/composition/check.R`
and repeated it with `--gut`. The first run reproduced seven CSVs exactly
and exited 0. The second exited 1 with six CSVs changed. Only the baseline
composed clash lost the private binding (`inputs.R:81-82`, `compose.R:4-11`).
Four shares at 11 left 956 cash and 1,028 equity. Recovery repeated the
error. Serial and worker returns both diverged from the control, with equity
of 1,028 and 1,021 for goals six and three respectively. Seeds and parameters
held. Both package scope checks passed (`check.R:6-37`).
