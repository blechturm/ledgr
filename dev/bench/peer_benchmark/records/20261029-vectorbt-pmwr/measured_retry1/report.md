---
title: "PMwR and vectorbt: a matched-rule probe"
format:
  html:
    embed-resources: true
---

**Provisional internal measurement; independent review and full-suite integration remain pending.**

500 instruments,1,260 daily bars; native SMA5/10 transition, one share, USD10 million shared cash, zero costs. Both recipes execute next open and materialize native fills, equity, cash and full holdings.

![Warm research time](warm.svg)

| Framework | Clock | Valid pairs | Median s | Min s | Max s |
|---|---|---:|---:|---:|---:|
| pmwr | cold | 5.0 | 6.0587 | 5.9862 | 6.0729 |
| pmwr | warm | 5.0 | 0.2600 | 0.2500 | 0.2700 |
| vectorbt | cold | 5.0 | 6.9460 | 6.6091 | 7.0008 |
| vectorbt | warm | 5.0 | 0.1789 | 0.1758 | 0.1799 |

## Native result agreement

Classification: **same decisions only**. Native reported execution prices agree: **False**.
Maximum equity difference: USD0; maximum cash difference: USD0. Holdings agree: True; decisions agree: True.

PMwR1.3-0 reports closing prices in this recipe?s journal while its open-execution wealth agrees. This discrepancy remains visible; no trade-equivalent speed ratio or universal winner is claimed.

## Clock and scope

Cold includes launch/imports, CSV parsing, native preparation, first-use compilation and required results. Warm includes fresh indicators, signals, independent portfolio construction/execution and all required outputs on prepared OHLC. Export and correctness checks are untimed. No prior signals or finished portfolio enter warm. Process-cold does not claim an empty OS or persistent Numba disk cache.

PMwR1.3-0/R4.6.1/TTR0.24.4 versus vectorbt1.2.0/Python3.12.13/Numba0.68.1; core Num?ba backend explicitly selected, optional Rust/PRO not measured. High performance,0xFFFF affinity, external math threads1; existing process-tree sampler/host guard. Raw attempts retain every invalid/unrun slot.

Observed attempt statuses: {str(k):int(v) for k,v in pd.Series([a["status"] for a in attempts]).value_counts().items()}. This is an additional dense diagnostic; the required six-peer suite and WS4?s missing repetitions are unchanged. Internal preliminary evidence, not a publication-ready suite claim.

[Native vectorbt workflow](https://vectorbt.dev/getting-started/features/) ? [Portfolio API](https://vectorbt.dev/api/portfolio/base/) ? [PMwR btest](https://search.r-project.org/CRAN/refmans/PMwR/html/btest.html)