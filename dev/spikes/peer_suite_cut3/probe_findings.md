# Cut 3 planning prerequisite

Question: can the current public API supply the remaining lanes' ranking and
point-in-time inputs without a benchmark engine? Yes on these small probes;
this is not suite qualification, timing or a peer agreement claim.

Executed installed product 891c23c8: the 12x90 rank-of-return rule produced
139 native fills across 90 pulses; the four-instrument public PIT input
bundle sealed and ran with four fills, 22 valued pulses and 117 diagnostic
rows. Inputs/fills/diagnostics use public constructors and ledgr_run/results.
The PIT bundle remains a coherent calendar/fact/bar unit, not an overlay.
Full native values/types are in evidence/rank.rds and pit.rds. No target or
accounting was simulated by the harness. Source/environment is recorded.

`check.R` reruns into scratch, diffs both full native record lists by identical,
and checks protected package/test/design scope. Replacing the rank callback
with ctx$flat() executes zero rank fills and fails; no expected bytes change.
This probe does not establish the monthly portfolio, survivor counterfactual,
minute geometry, six peer workflows or memory sampler; the implementation
cut must qualify and execute those. It does not install a peer or retire code.

One setup attempt incorrectly applied an availability valuation policy to a
dense snapshot and refused for lack of a declared calendar; corrected to use
that policy only on the fact-bearing case before recording. This is not a
product defect or accepted benchmark result. Existing bt/PMwR authoring
records on spike/strategy-grammar are historical inputs, not current fills.

```powershell
& 'C:/Program Files/R/R-4.6.1/bin/x64/Rscript.exe' --vanilla C:/Users/maxth/ledgr-wt/ws3-peer-oracle/dev/spikes/peer_suite_cut3/check.R
```

Revision after cut review P1: `scaling_probe.R` generates all four declared
shapes. First repair only the synthetic low floor with min(low,open,close),
then apply the common geometry price map 100+log(price) to OHLC. All 8,395,200
stress bars are positive/valid; 197,574 raw rows needed the low-floor repair.
For a per-ID interleaved open/close path, G=I*max(price), V=total absolute
variation. One-unit zero-fee inventory plus all round-trip losses is bounded
by G+V; every shape passes 2*(G+V)<cash1e7. Stress bound is 266,935.278,
well below the fixed cash. This is input qualification, not native trades,
performance, a new generator or a C1 failure. Dense headline inputs stay raw.
`check.R --scaling` reproduces the small summary into scratch and diffs it;
no 8-million-row dataset is committed. Full numeric values are in
scaling_inputs.rds and readable scaling_inputs.csv.
