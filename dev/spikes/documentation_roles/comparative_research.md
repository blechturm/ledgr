# R2 · Comparative documentation research

Role: Stage 1 research input to the [R2 seed](../../../inst/design/rfc/rfc_documentation_roles_v0_2_3_seed.md).
Non-binding. Collected 2026-12-26 by a Claude subagent briefed with seven
design questions; pages were read through a fetch-and-summarise tool, so
quotations other than the tune source are reported, not seen verbatim.
External facts carry their primary URL. The "Transfer to ledgr?" lines are
the researcher's recommendations, not observations, and the seed weighs them
independently.

Observations (facts with sources) are kept apart from the "Transfer to ledgr?" lines, which are recommendations. Pages were read through a fetch-and-summarise tool. Facts reported only by that tool, and not seen verbatim, are worded cautiously. UNVERIFIED marks anything I could not confirm.

## Q1. First-use experience

- **tidymodels Get Started** has five articles in order: Build a model, Preprocess with recipes, Evaluate with resamples, Tune, Case study. The data changes from page to page:
  - *Build a model*: urchins, a CSV read from a URL.
  - *Recipes*: nycflights13.
  - *Resampling* and *Tuning*: modeldata `cells`. Tuning says outright that it continues: "In our previous *Evaluate your model with resampling* article, we introduced a data set…".
  - *Case study*: a hotel-bookings CSV, which "use[s] all of the previous articles as a foundation".
  - Sources: https://www.tidymodels.org/start/ , https://www.tidymodels.org/start/tuning/ , https://www.tidymodels.org/start/case-study/
- **broom** starts from data that ships with R: `lm(mpg ~ wt, mtcars)`. There is no setup before the first `tidy()`. https://broom.tidymodels.org/articles/broom.html
- **mlr3book ch. 3** starts from a bundled task, `tsk("penguins")`. It then changes to `german_credit` and `sonar` for benchmarking. https://mlr3book.mlr-org.com/chapters/chapter3/evaluation_and_benchmarking.html
- **targets walkthrough**: once the project files exist, the first result takes two commands, `tar_make()` then `tar_read(plot)`. The input is a local CSV built from `airquality`. https://books.ropensci.org/targets/walkthrough.html
- **ML4T**: the path to a first result is long.
  - Steps: clone the repository, `cp .env.example .env`, choose Docker or `uv sync`, then download data (about 4 GB in about 12 minutes; a smaller start of about 75 MB is possible) and run a verification script.
  - The README names no first notebook.
  - Pre-computed artifacts are an optional download.
  - Source: https://github.com/stefan-jansen/machine-learning-for-trading
- **PMwR**: the `btest` examples start from prices typed into the script. Bundled datasets (DAX, REXP) appear in the returns chapter. https://enricoschumann.net/R/packages/PMwR/manual/PMwR.html
- **Diátaxis**: "Every step the learner follows should produce a comprehensible result, however small", and "Aspire to perfect reliability". https://diataxis.fr/tutorials/

**Transfer to ledgr?**
- Transfers:
  - A result within a few calls, from bundled data that is already prepared (the broom, mlr3 and targets pattern).
  - One recurring example across the core pages, as tidymodels does for resampling, tuning and the case study.
- Does not transfer:
  - The tidymodels habit of a new dataset per concept. A ledgr result depends on its snapshot, and changing the data would hide that the snapshot is the thing being reused.
  - The ML4T download-first start. It is right for a book, but too heavy for a package vignette that must run offline.

## Q2. Progressive disclosure of result inspection

- **broom** has a three-verb grammar, one verb per level of detail:
  - `glance()` gives one row for the whole model.
  - `tidy()` gives one row per component, such as each term.
  - `augment()` gives one row per input observation, with new columns prefixed by a dot.
  - Source: https://broom.tidymodels.org/articles/broom.html
- **tune** has a summary-to-detail ladder: `collect_metrics()` (mean, n, std_err), then `show_best()` (top 5 by default), then `select_best()`, then `last_fit()`. https://www.tidymodels.org/start/tuning/
- **tune's print method names the next function.** When notes exist, `print.tune_results()` calls `summarize_notes()`, which ends with `cat("\nRun `show_notes(.Last.tune.result)` for more information.\n")`. With no notes it prints nothing. https://raw.githubusercontent.com/tidymodels/tune/main/R/tune_results.R
- **mlr3**: `print(rr)` shows a table and the footer "2 variables not shown: [warnings, errors]", so it lists hidden columns rather than naming methods. The book then walks down the levels:
  - `$aggregate()` gives one score.
  - `$score()` gives a score per iteration.
  - `$predictions()` gives per-row predictions.
  - `as.data.table(bmr)` and `$resample_result(i)` handle benchmarks.
  - Source: https://mlr3book.mlr-org.com/chapters/chapter3/evaluation_and_benchmarking.html
- **PMwR**: the `btest` result is a list whose components "are not printed. Instead, a simple print method displays some information": `initial wealth 100 => final wealth 1779.84`. The manual then uses `journal(bt)` for trades, `position(bt)`, and `summary()` on the NAV series extracted from the backtest. I saw no print output that names those functions. https://enricoschumann.net/R/packages/PMwR/manual/PMwR.html

**Transfer to ledgr?**
- Transfers:
  - A small fixed grammar with one verb per level: overview, components, per-row detail, plain data frame.
  - Print output that names the next call, as tune does, but only when there is something to look at.
  - PMwR shows the economic version of the ladder: one-line wealth, then journal, then position, then NAV summary.
- Does not transfer:
  - The model words of broom ("terms", "residuals"). ledgr's per-row level is fills, events and positions, not observations.

## Q3. Diagnostics and failure discovery

- **tune** built up layered failure discovery over several releases:
  - The `.notes` column and `collect_notes()`, which returns a tibble (0.2.0).
  - `show_notes()`, which shows unique notes, and saving to `.Last.tune.result` "even when models fail" (1.0.0).
  - A summary of unique issues instead of a stream of warnings (1.1.0).
  - A `trace` column (2.0.0).
  - Sources: https://tune.tidymodels.org/news/index.html , https://tune.tidymodels.org/reference/show_notes.html
  - While tuning runs, a progress line reads "There were issues with some computations {catalog_summary}". https://raw.githubusercontent.com/tidymodels/tune/main/R/logging.R
- **The tidymodels guides do not teach failure.** In TMWR's grid-search chapter every `.notes` value is empty, and `show_notes()` is never mentioned. Failure discovery lives in reference pages, NEWS and print output. https://www.tmwr.org/grid-search
- **mlr3book** has a dedicated section, 10.2 "Error Handling", covering encapsulation, fallback learners, `aggregate(conditions = TRUE)` (error and warning counts per learner) and `rr$errors`. It calls ignoring failed iterations "not statistically sound". The tuning archive (`as.data.table(instance$archive)`) also lists errors and warnings for each configuration. https://mlr3book.mlr-org.com/chapters/chapter10/advanced_technical_aspects_of_mlr3.html , https://mlr3book.mlr-org.com/chapters/chapter4/hyperparameter_optimization.html
- **targets** has a dedicated debugging chapter:
  - `tar_meta(fields = error, complete_only = TRUE)` and the same call with `warnings`.
  - Workspaces saved on error, opened with `tar_workspace()` and `tar_traceback()`.
  - Source: https://books.ropensci.org/targets/debugging.html
- **ML4T**: a notebook with missing data stops with a `DataNotFoundError` that names the download command. https://github.com/stefan-jansen/machine-learning-for-trading/blob/main/docs/running-notebooks.md

**Transfer to ledgr?**
- Transfers:
  - A data-frame accessor for recorded failures and warnings by candidate, keyed like the results.
  - A deduplicated "show" view.
  - Print output that names the accessor.
  - One dedicated troubleshooting route, as in mlr3 and targets. tidymodels shows what happens without one: users find failure discovery only through reference pages and NEWS.
- Does not transfer:
  - mlr3's fallback learners. Swapping in a featureless model would conflict with ledgr's rule against silently substituting targets.

## Q4. Information architecture

- **R Packages 2e**:
  - A vignette ships with the package; an article is "only available on the website" and is `.Rbuildignore`d by `usethis::use_article()`.
  - Stated reasons to make something an article: it shows the package working with packages "you don't want to depend on formally", or it "demands lots of graphics".
  - The trade-off: an article "will be less accessible than a vignette, for certain users".
  - Source: https://r-pkgs.org/vignettes.html
- **pkgdown**:
  - The vignette named after the package becomes the top-level "Get started" link.
  - The `articles` field in `_pkgdown.yml` defines sections (title, desc, navbar, contents).
  - Articles missing from the index trigger a warning unless placed in an `internal` section.
  - `build_articles()` renders with the installed package.
  - Source: https://pkgdown.r-lib.org/reference/build_articles.html
- **mlr3** uses three layers: the book as a structured course (Fundamentals, Tuning, Pipelines, Advanced), the mlr3gallery "for case studies and how-to guides", and package sites for reference. https://mlr3book.mlr-org.com/
- **torch** uses three layers: a three-tutorial get-started sequence, a "Get technical" series, and a gallery of applied examples. https://torch.mlverse.org/start/
- **tidymodels**: Get Started is on tidymodels.org, separate from each package's pkgdown site. https://www.tidymodels.org/start/
- **Diátaxis**: "tutorials are learning-oriented, and how-to guides are task-oriented". A tutorial "doesn't offer choices or alternatives", while a how-to "must prepare for the unexpected". https://diataxis.fr/tutorials-how-to/

**Transfer to ledgr?**
- Transfers:
  - The R Packages 2e test for what ships: the core path and inspection must work offline, so they are vignettes.
  - Material that needs heavy graphics or optional dependencies becomes site-only articles.
  - A curated `articles:` index.
  - Separating the tutorial from how-to pages.
- Does not transfer:
  - A separate book or website, as mlr3 and tidymodels have. That is disproportionate for one package.

## Q5. Teaching a complex multi-step research workflow

- **tidymodels**:
  - Structure: a sequence of focused pages, then a capstone case study.
  - Resampling warns that training-set statistics are "unrealistically optimistic". The test set "is held in reserve until the end of the project".
  - Tuning ends with `last_fit()` on the test set.
  - Sources: https://www.tidymodels.org/start/resampling/ , https://www.tidymodels.org/start/tuning/
- **mlr3book ch. 4** names the trap and gives the fix in dedicated sections:
  - 4.1.4 "Overconfident Performance Estimates": reporting tuning performance "ignore[s] its optimistic bias".
  - 4.3 Nested Resampling.
  - 4.3.2 "The Right (and Wrong) Way to Estimate Performance".
  - Source: https://mlr3book.mlr-org.com/chapters/chapter4/hyperparameter_optimization.html
- **ML4T**:
  - Its workflow has an explicit "evidence boundary" separating tuning from evaluation.
  - Multiple testing and overfitting are covered with BH-FDR, the Deflated Sharpe Ratio (ch. 7 and ch. 16), White's Reality Check and the Rademacher Anti-Serum.
  - `ml4t-diagnostic` deflates the Sharpe ratio "by the number of configurations tried", a count the caller must supply.
  - Source: https://github.com/stefan-jansen/machine-learning-for-trading
- **PMwR**:
  - §5.6.7 calls `btest` recursively to choose a parameter: "We might want to test several values, and then keep the best one."
  - §6 runs many backtests in parallel.
  - The parts I read contain no warning about overfitting. I could not read the whole manual, so a warning elsewhere is UNVERIFIED.
  - Source: https://enricoschumann.net/R/packages/PMwR/manual/PMwR.html

**Transfer to ledgr?**
- Transfers:
  - Focused pages plus one capstone, reusing one example.
  - A named "right and wrong way" section at the point of selection, as mlr3 does, placed in the flow and not in an appendix.
  - ML4T's idea that the number of candidates tried is part of the evidence. ledgr's sweep record can supply that count rather than asking the user for it.
- Does not transfer:
  - Statistical machinery such as the DSR as documentation content. That would be product scope, not docs.

## Q6. Keeping examples correct across API changes

- **R Packages 2e**:
  - Examples run in `R CMD check` and "must run without error".
  - `R CMD check` "exercises vignette code up to two times".
  - Code in plain ```` ```R ```` blocks is never run, so it can break silently.
  - `@examplesIf` is preferred over `\donttest`.
  - Sources: https://r-pkgs.org/man.html , https://r-pkgs.org/vignettes.html
- **tidymodels.org**:
  - Rendered outputs are committed through the Quarto freeze cache.
  - A weekday workflow, `check-cran-releases.yml`, compares versions with `data/_versions.json`, re-renders affected pages using a package-to-page map, and opens a PR.
  - Linux re-renders may show "numerical differences" that are reviewed before merging.
  - Source: https://github.com/tidymodels/tidymodels.org
- **testthat**:
  - Snapshots suit output that is hard to express in code, large output, binary output and "complex error messages".
  - Volatile parts should be normalised with `transform`.
  - It recommends skipping when platform or version differences make output irreproducible.
  - I found no explicit guidance against snapshotting incidental console output (UNVERIFIED that none exists elsewhere).
  - Source: https://testthat.r-lib.org/articles/snapshotting.html
- **tune** snapshot-tests its own user-facing notes output, for example "All models failed. Run `show_notes(.Last.tune.result)`…". https://rdrr.io/cran/tune/f/tests/testthat/_snaps/notes.md
- **mlr3book** has a "Session Info" appendix (E). I did not check its contents (UNVERIFIED). https://mlr3book.mlr-org.com/

**Transfer to ledgr?**
- Transfers:
  - Executed vignettes and examples under `R CMD check` as the main guard.
  - Snapshots only for printed output that ledgr deliberately designs, such as print methods and condition messages.
  - Keeping incidental tutorial output out of snapshots.
- Does not transfer:
  - tidymodels' freeze-and-re-render bot. It exists because of their multi-package site; ledgr's vignettes already re-execute on build.

## Q7. Inspecting someone else's recorded work

- **targets**:
  - The store is `_targets/meta/meta` plus `_targets/objects/`.
  - "`tar_read(target1)` is much better than" `readRDS()`.
  - `tar_meta()` reads errors, warnings, seconds and hashes. Its `store` argument takes a path, but the help does not say the store may be someone else's.
  - "A metadata row only updates when the target completes."
  - Sources: https://books.ropensci.org/targets/data.html , https://docs.ropensci.org/targets/reference/tar_meta.html
- **pins**:
  - Readers use `pin_read()` from a shared board.
  - `pin_meta()` exposes `pin_hash`, which can be passed back to `pin_read()` "to confirm you're reading exactly the expected data".
  - `pin_versions()` lists versions.
  - Source: https://pins.rstudio.com/articles/pins.html
- **ML4T** has the closest analogue:
  - An artifact release ships "the complete registered run logs for all nine case studies".
  - It includes `registry.db`, "the accepted metrics and provenance database".
  - Readers "Browse results immediately"; analysis notebooks load the stored artifacts.
  - Experimenting requires a writable copy.
  - Source: https://github.com/stefan-jansen/machine-learning-for-trading/blob/main/docs/running-notebooks.md
- **mlr3**: saving and reloading a BenchmarkResult was not checked (UNVERIFIED).

**Transfer to ledgr?**
- Transfers:
  - A dedicated "open a recorded experiment file and inspect it without re-running" page.
  - Pairing reading with a hash check, as pins does with `pin_hash`. ledgr's sealed snapshot hash plays that role.
  - Read-only by default with copying as a separate step, as ML4T does. ledgr's read-only interactive tools already follow this rule.
- Does not transfer:
  - targets' "re-run what is outdated" framing. A ledgr record is evidence, not a cache.

## Most decision-relevant observations

1. tune's print method ends with "Run `show_notes(.Last.tune.result)` for more information." only when notes exist. It is a concrete pattern for printed output that names the next call.
2. broom's glance, tidy and augment are a three-verb ladder with one row for the model, one row per component and one row per observation. It shows that a fixed grammar is enough for progressive disclosure.
3. mlr3book (section 10.2) and targets (debugging chapter) both give failure discovery a dedicated route. tidymodels guides never show a failure case, so discovery depends on reference pages and NEWS.
4. mlr3book ch. 4 has a named "Right (and Wrong) Way to Estimate Performance" section at the point of selection. PMwR teaches "keep the best one" with no warning in the parts I read.
5. ML4T ships recorded run logs and a provenance database so readers can browse results without re-running. This is the nearest precedent for inspecting a stored ledgr experiment.
6. pins' `pin_hash` lets readers confirm "exactly the expected data". This is a teaching hook for ledgr's snapshot hash.
7. R Packages 2e: vignettes ship and run in `R CMD check`; articles are site-only and justified by optional dependencies or heavy graphics. This gives a principled split for what ships offline.
8. tidymodels reuses one dataset only for resampling and tuning, then pulls the series together in a capstone. Other pages change datasets, which costs continuity.
9. Diátaxis: a tutorial is a single line with no alternatives and a visible result at every step. How-to guides handle the unexpected.
10. testthat endorses snapshots for designed output and error messages, with `transform` for volatile parts. No source I read endorsed snapshotting incidental tutorial output.
