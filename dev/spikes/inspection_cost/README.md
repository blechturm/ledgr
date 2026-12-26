# Cut 55 inspection cost investigation

**Red for freezing the wide public trace.** The [charter](charter.md)
requires a maintainer decision on material growth. At one million decisions
the seven additional columns raised retained R memory from 164.38 to
220.26 MB. Only 1,000 rows needed them. No supported duplicate attempt
surfaced in this limited probe. No change to package or accepted rules.

**Recommend** storing the typed numbers on the existing physical residual
rows and exposing them separately through `ledgr_results(bt, "reconciliation")`.
Keep every logical row in diagnostics. A keyed table avoids expanding the
trace to inspect cash alone. Nested records avoided wide vectors but more
than doubled retained memory against today's trace on one long single-name
run. The [choices](inspection_choices.md) spell out the trade and pending
amendment. [Measurements and limitations](observations/notes.md) accompany
the raw observations.

**What else survived.** Two folds cost no more grid records than one.
Explicit retrieval took ~314 ms on repeat. Ordinary open did not load them.
The comparison projection cost ~2 ms on repeat, with no reads. Point
explanations remained selective. Fetching folds and scores by ID repeated
the whole session check. Prefer opening once. Normalizing completion does
not guarantee smaller files. Price keys and indexes as well as payloads.

## Inventory and replay

- [Prerequisite](probe_findings.md), `probe.R`, `fixtures.R`. Synthetic
  bars only. `core.R` projects public evidence and reuses the typed owner
  relation on disposable copies. The session role shim is research only.
- `runner.R` generates [three candidate evidence CSVs](evidence/) from a
  run and a copied walk-forward session. `check.R` replays them, diffs the
  rows and guards package scope. Reversing the sequence links in `gut`
  changed cash.csv line 13 from 986 to 1,000 cash before at sequence 26.
  The checker failed on that file. Normal replay matched all three.
- `cost.R` drives `build.R`, `prepare.R`, `layout.R`, `measure.R`, `parts.R`
  and `collate.R`. Run separately. Demoted clocks, sizes and counters to
  observations. Excluded unchecked SQL from reader comparisons. Deleted no
  product path. No migration, published API, new engine or frozen evidence.

Use the checked df69f65b installation on R_LIBS, R 4.6.1 x64 on Windows,
DuckDB 2.0.1, TZ=UTC and LEDGR_INTERNAL_DEBUG=0. In PowerShell, `$probe` is
the absolute path to this directory, `$rr` the absolute Rscript.exe path,
`$empty` an existing empty disposable directory. Run each in a fresh process.

```powershell
& $rr --vanilla "$probe/check.R"
& $rr --vanilla "$probe/check.R" gut  # expected nonzero with a cash.csv diff
& $rr --vanilla "$probe/cost.R" $empty
```

The expected rows await independent review. The scale run is descriptive
and does not replace cut proofs for faults, copied-file integrity, field
parity, publication or economics.
