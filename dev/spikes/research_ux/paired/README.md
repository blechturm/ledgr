# Paired research usability trial

**Question.** Can an R researcher investigating a price gap and the next attempted buy produce an analysis a colleague can read and explain correctly? The comparison is between a worked recipe for today's public API and two study-only readers over those same APIs. Both routes give the researcher the same columns and evidence. This tests assisted use and handoff readability. Discovering an API from scratch is a different experiment.

## Run the first session

Work from the ledgr repository root with its development dependencies, including pkgload and dplyr. Start a fresh R session for each round.

```r
source("dev/spikes/research_ux/paired/start.R")
trial <- start_trial(participant = 1, round = 1)
source(trial$worksheet, echo = TRUE)
```

Open the printed folder. Follow `author.md`, inspect `series` and `decisions`, and edit that folder's `analysis.R` as you investigate. Supply your interpretation in `author.md`. The two starter tables use the same field names in each round. The series comes from the experiment and the decision table comes from the recorded run. Call `trial$finish()` when done. Your worksheet and cards persist under `.tmp/ledgr-ux-study/` in this checkout. Relaunching the same assignment preserves your edited worksheet and responses.

Save round one before opening round two. In a fresh R session, use the same commands with `round = 2`. Share each finished worksheet and its two input files with a colleague, together with the blank `reader.md` card. Ask the colleague to write their answer before running the code or seeing yours. Keep the two interpretations for comparison.

## Facilitating a comparison

Assign sequential participant numbers. The first four assignments balance both case order and recipe order, then repeat. Each author receives two different but comparable fixtures. Both are tiny single-instrument, daily UTC studies with one missing session and one attempt per decision at most. Each researcher investigates the same question twice. A single pair gives qualitative feedback, and practice on the first round can influence the second.

Score each worksheet and read-back on the same facts: gap date, first subsequent valid average and value, decision date and target, execution date and price, outcome and resulting shares, and the distinction between reconstructed and recorded evidence. Check supporting rows and capture uncertainties in the reader's own words. Record discovery and bookkeeping grievances separately from correctness. Ask for the preferred worksheet and the specific line that inspired that choice. Include disagreements and advantages of the existing recipe.

Before sharing the cases, the facilitator can run `Rscript dev/spikes/research_ux/paired/verify.R`. It compares every column of both tables and the economic outcomes against the facilitator's saved reference. Its `--gut` option drops unobserved sessions in a scratch implementation and should fail on the series comparison. The reference under `facilitator/` is for scoring after read-back. The scripts use temporary DuckDB stores. No participant responses are collected automatically.
