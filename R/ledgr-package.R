#' ledgr: Deterministic Event-Sourced Backtesting
#'
#' Correctness-first, event-sourced backtesting with sealed data snapshots,
#' deterministic replay, no-lookahead strategy execution, and ledger-derived
#' results.
#'
#' @section Start here:
#' Installed vignettes can be discovered interactively with:
#'
#' `vignette(package = "ledgr")`
#'
#' Noninteractive `Rscript` and agent workflows can locate installed article
#' files with:
#'
#' `system.file("doc", package = "ledgr")`
#'
#' Core installed articles:
#' - `vignette("quickstart", package = "ledgr")`
#' - `system.file("doc", "quickstart.html", package = "ledgr")`
#' - `vignette("research-workflow", package = "ledgr")`
#' - `system.file("doc", "research-workflow.html", package = "ledgr")`
#' - `vignette("data-input-and-snapshots", package = "ledgr")`
#' - `system.file("doc", "data-input-and-snapshots.html", package = "ledgr")`
#' - `vignette("point-in-time-inputs", package = "ledgr")`
#' - `system.file("doc", "point-in-time-inputs.html", package = "ledgr")`
#' - `vignette("survivorship-bias", package = "ledgr")`
#' - `system.file("doc", "survivorship-bias.html", package = "ledgr")`
#' - `vignette("strategy-development", package = "ledgr")`
#' - `system.file("doc", "strategy-development.html", package = "ledgr")`
#' - `vignette("strategy-authoring-tools", package = "ledgr")`
#' - `system.file("doc", "strategy-authoring-tools.html", package = "ledgr")`
#' - `vignette("indicators", package = "ledgr")`
#' - `system.file("doc", "indicators.html", package = "ledgr")`
#' - `vignette("ttr-indicators", package = "ledgr")`
#' - `system.file("doc", "ttr-indicators.html", package = "ledgr")`
#' - `vignette("custom-indicators", package = "ledgr")`
#' - `system.file("doc", "custom-indicators.html", package = "ledgr")`
#' - `vignette("metrics-and-accounting", package = "ledgr")`
#' - `system.file("doc", "metrics-and-accounting.html", package = "ledgr")`
#' - `vignette("risk-and-cost", package = "ledgr")`
#' - `system.file("doc", "risk-and-cost.html", package = "ledgr")`
#' - `vignette("metric-contexts-and-conventions", package = "ledgr")`
#' - `system.file("doc", "metric-contexts-and-conventions.html", package = "ledgr")`
#' - `vignette("execution-semantics", package = "ledgr")`
#' - `system.file("doc", "execution-semantics.html", package = "ledgr")`
#' - `vignette("experiment-store", package = "ledgr")`
#' - `system.file("doc", "experiment-store.html", package = "ledgr")`
#' - `vignette("sweeps", package = "ledgr")`
#' - `system.file("doc", "sweeps.html", package = "ledgr")`
#' - `vignette("selection-integrity", package = "ledgr")`
#' - `system.file("doc", "selection-integrity.html", package = "ledgr")`
#' - `vignette("walk-forward", package = "ledgr")`
#' - `system.file("doc", "walk-forward.html", package = "ledgr")`
#'
#' @section Ecosystem:
#' ledgr connects to the R finance ecosystem through adapters. The core owns
#' the deterministic path from data to pulse, decision, fill, ledger event, and
#' portfolio state. Data vendors, indicator libraries, visualization tools, and
#' downstream analytics can plug in at adapter boundaries while the canonical
#' execution path remains unchanged.
#'
#' ledgr is not intended to replace every finance package. It is for workflows
#' where sealed snapshots, no-lookahead pulse execution, event-sourced ledgers,
#' and reproducible run identity matter more than an all-in-one interface. For
#' positioning detail, see the pkgdown-only "Who ledgr is for" article:
#' `https://blechturm.github.io/ledgr/articles/who-ledgr-is-for.html`.
#'
#' @useDynLib ledgr, .registration = TRUE
"_PACKAGE"

.onLoad <- function(libname, pkgname) {
  # The debug mode first, before any other side effect (internal-debug.R);
  # the namespace is not sealed yet, so the binding is assigned directly.
  assign(".ledgr_debug", ledgr_internal_debug_parse(Sys.getenv("LEDGR_INTERNAL_DEBUG")),
         envir = parent.env(environment()))
  assign(".ledgr_worker_build", ledgr_parallel_build_files(), envir = parent.env(environment()))
  ledgr_indicator_register(ledgr_ind_sma(50), "sma_50")
  ledgr_indicator_register(ledgr_ind_sma(200), "sma_200")
  ledgr_indicator_register(ledgr_ind_ema(12), "ema_12")
  ledgr_indicator_register(ledgr_ind_ema(26), "ema_26")
  ledgr_indicator_register(ledgr_ind_rsi(14), "rsi_14")
  ledgr_indicator_register(ledgr_ind_returns(1), "return_1")
  invisible(NULL)
}

