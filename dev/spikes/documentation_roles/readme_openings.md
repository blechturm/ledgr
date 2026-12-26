# R2 · Draft README openings

Non-binding drafts for the maintainer, written 2026-12-26 alongside the
[R2 seed](../../../inst/design/rfc/rfc_documentation_roles_v0_2_3_seed.md). Each draft states one
claim that the README's own example, a few lines below, must let a reader check. No slogans
([revision 49](../../../inst/design/ledgr_v0_2_3_spec_packet/macro_plan.md#revision-49)). The
scope sentence is the same in all three drafts. Examples use calls accepted for v0.3.0. They are
not yet observed behaviour.

## A. Lead with the question a backtest usually cannot answer

> **ledgr** is an R package for reproducible backtesting and quantitative investment research.
>
> A backtest normally gives you an equity curve and a list of trades. When a result surprises
> you, you also want to know why a trade happened, or why one you expected did not. ledgr
> records each decision with the prices, cash and rules in force at that moment. You, or a
> colleague with a copy of the file, can answer that question later without rerunning the
> strategy.
>
> ledgr v0.3.0 supports daily, long-only equity strategies that decide at the close and trade
> at the next open.

**Checkable below:** the example's refused purchase, explained with `ledgr_run_explain()` after
the run is reopened from its file.

## B. Lead with what the record contains

> **ledgr** is an R package for reproducible backtesting and quantitative investment research.
>
> Every run is kept in one DuckDB file with the sealed market data it used, every decision
> the strategy made, every fill and every refusal. You can reopen that file later, check that
> the data is unchanged, and see what the strategy asked for, what happened at the next open,
> and why.
>
> ledgr v0.3.0 supports daily, long-only equity strategies that decide at the close and trade
> at the next open.

**Checkable below:** reopen with `verify = TRUE`, then one explained decision. It is more
concrete than A, but it leads with storage, which may read as plumbing.

## C. Lead with the research situation

> **ledgr** is an R package for reproducible backtesting and quantitative investment research.
>
> It is for researchers who need to justify a result: to a colleague, a reviewer, or
> themselves six months later. Strategies see only information available at each decision.
> Costs and execution assumptions are explicit. Each run's data, decisions and accounting
> stay together, so a specific trade can be explained from the record rather than
> reconstructed from memory.
>
> ledgr v0.3.0 supports daily, long-only equity strategies that decide at the close and trade
> at the next open.

**Checkable below:** only partly. "Justify" and "information available at each decision" need
the Leakage and Causal History pages, so the first screen cannot verify every claim.

## Recommendation

**A.** It names a problem every backtester has met, and the example on the same page answers
it. B is a fallback if A reads as too rhetorical.

**Words to keep:** record, decision, explain, next open, refused.

**Words to defer until a reader needs them:** snapshot, pulse, fold, sweep. The README's short
example then has to show the refusal and the reopen. This is the shortened Quickstart's example,
with three extra lines that close and reopen the store.
