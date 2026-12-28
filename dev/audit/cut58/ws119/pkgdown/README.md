# Cut 58 pkgdown exception: home page blocked, rest of the site built

**Disposition (maintainer, 2026-12-28).** Accepted as a documented Cut 58
exception, equivalent on the base tree. Resolution routes to WS12 before
publication. This folder preserves the reproduction and the successful
reference, article and NEWS build evidence.

## Failure

`dev/build-site.R` on a staged copy of the integration tree stops while
building the home page: `incorrect number of dimensions` in downlit's
highlighting of the README install block

```r
if (!requireNamespace("pak", quietly = TRUE)) install.packages("pak")
pak::pak("blechturm/ledgr")
```

The failing text is captured in [home-failure-capture.log](home-failure-capture.log)
by [site_probe.R](site_probe.R), which wraps `downlit::highlight()` to print
the text it fails on. The traceback ends in `build_home_index()` →
`render_page()` → `tweak_page()` → `downlit::downlit_html_node()`.

- Toolchain: R 4.6.1, pkgdown 2.2.1, downlit 0.4.5, pak 0.11.2 (all current on
  CRAN on 2026-12-28), Quarto and Pandoc from RStudio's bundle.
- The base tree (`d22beb29`, before Cut 58) fails identically with the same
  install block, so the failure is not introduced by Cut 58.
- Outside the full site build the same block highlights, `downlit::href_topic("pak", "pak")`
  resolves and `pkgdown::build_home()` on the staged tree succeeds, so the
  failure depends on state set up by `build_site()`.

## Successful parts

[site_parts.R](site_parts.R), launched by [site_parts_launch.R](site_parts_launch.R)
with the temp directory on the same drive as the staged tree (Quarto joins the
vignette and temp paths), builds the site without the home page:
`init_site`, `build_reference` (every reference page and its examples),
`build_articles` (all 28 articles rendered by Quarto) and `build_news`, each
**ok** ([site-parts-build.log](site-parts-build.log)). [site_tree.R](site_tree.R)
is the full-build wrapper that reproduces the failure.

Commands, from any directory:

```
Rscript site_tree.R <source tree> <out dir>            # full build, stops at home
Rscript site_parts_launch.R <staged package dir>         # reference, articles, news
```

The scripts take the local R library paths of the Cut 58 host; adjust them
for another machine.
