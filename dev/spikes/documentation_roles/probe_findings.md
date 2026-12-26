# R2 probe · What a reader can discover, run and verify

Role: probe for the [R2 seed](../../../inst/design/rfc/rfc_documentation_roles_v0_2_3_seed.md) under
[spike protocol Section 1](../../../inst/design/spike_protocol.md#1-probe-before-prose). Binds nothing.
Observed at `release/v0.3.0` `2b5a36fd` (Cut 55, WS103 committed), Windows 11, R 4.6.1, DuckDB 2.0.1,
pak 0.11.2. Two archives of that tree were built with `R CMD build` (with and without vignettes) and
installed into private libraries outside the checkout. [`probe.R`](probe.R) and
[`readme_source_probe.R`](readme_source_probe.R) write the CSVs in [`evidence/`](evidence/).

```text
Rscript probe.R articles|discovery|handoff|verify <repo> <lib> <fresh scratch> <evidence dir>
Rscript readme_source_probe.R <repo> <lib> <evidence dir>
```

## Findings

1. **The advertised install has no offline guides.** The README installs with
   `pak::pak("blechturm/ledgr")`. pak's own help says "By default vignettes are not built".
   On the no-vignette install `vignette(package = "ledgr")` is empty and all 42 help-page
   references to installed articles resolve to nothing. `?ledgr` gives no route to build or
   obtain the guides ([novig](evidence/novig/discovery.csv)).
2. **An archive with vignettes works but is heavy.** All 26 guides install, the two background
   articles stay out, and all 42 help references resolve ([archive](evidence/archive/discovery.csv)).
   The source archive grows from 2.2 MB to 11.2 MB. Each self-contained Quarto page is
   1.1–2.6 MB, mostly fixed theme and script overhead, 30.7 MB uncompressed in all.
   Installed size follows the number of guides, not their length.
3. **Checkout renders execute the source tree.** Every executable article and the README hide a
   setup chunk that calls `pkgload::load_all()` when `DESCRIPTION` is in `.` or `..`.
   Knitting `README.Rmd` from the root with the installed archive first on the library path
   left ledgr loaded from the worktree as a development package ([readme](evidence/readme_source.csv)).
   `tools/check-readme-example.R` runs that way, so its "installed-package semantics" check does
   not test the installed package. By reading, R CMD build and pkgdown render from the same
   directory layout; that was not instrumented.
4. **The contracted README discovery line exists only in the render.** Commit `e18b290e`
   hand-edited `README.md` to add `system.file("doc", package = "ledgr")`. `README.Rmd` never
   had it, and a fresh render omits it, so re-knitting fails `test-documentation-discovery.R`.
   `README.Rmd` also changed after the last render (`3a6dc7de` after `29188f87`).
5. **Six articles depend on hidden state.** Each article's visible, evaluated chunks ran in a
   fresh `--vanilla` process in an empty directory against the installed archive
   ([articles](evidence/articles.csv), about 100 s for all). 20 of 26 and the README succeed.
   Causal History and Minimum Variance need the hidden `snapshot_path`. Selection Integrity needs
   a hidden `objective_sweep`. Strategy Authoring Tools reads a file a hidden chunk writes.
   Corporate-Action Cash hides `library(ledgr)`. Adapter Authoring sources a helper located
   through `knitr::current_input()` and fails outside knitr even with all chunks. No visible
   chunk called an unexported function.
6. **Values detect a wrong explanation; text does not.** A two-instrument rotation sells 10 AAA
   at $10 and is refused 9 BBB after BBB opens at $12 ($108 against $101)
   ([verify](evidence/verify.csv)). Assertions on `ledgr_run_explain()` and fills accept the
   true claim and reject a planted wrong reason and a planted wrong instrument. A search for
   `insufficient_cash` in `print(bt)` supports the wrong-instrument claim equally. In the
   diagnostics print at width 80 the reason does not appear at all.
7. **A shipped closed store is costly.** The rotation's closed DuckDB file is 9.97 MB for two
   instruments and three bars. Marked read-only, as in a system library, it fails to open with
   a raw `duckdb_error` "Access is denied" before any ledgr condition ([handoff](evidence/handoff.csv)).
   Any bundled store would need copying before use and regeneration at every format bump.
8. **The inspection surface is pre-redesign.** At `2b5a36fd`, `ledgr_walk_forward_list()`,
   `ledgr_run_preparation()`, `ledgr_walk_forward_grid()`, `wf$candidate_comparison`,
   reconciliation and `summary(bt, what = )` do not exist. The three exports D1 retires are still
   exported. `x <- summary(bt)` prints the full report. The run print points to diagnostics,
   not to the explanation.

## What the seed may consume, and what stays open

Findings 1–7 are observations of this build. Finding 8 dates the inspection API; teaching must be
regenerated on the frozen candidate. Not established: whether R CMD build and pkgdown also render
through `load_all` (finding 3, by reading only), human usability, Linux and macOS behaviour, and
the size of a lighter Quarto HTML format. The rev 53 demo spike still owes the template and
repeat-use measurements. Finding 3 cost one local compile; `R/cpp11.R` and `src/cpp11.cpp` were
restored afterwards.
