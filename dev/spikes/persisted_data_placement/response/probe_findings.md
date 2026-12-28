# C3 response probe and inventory

Stage 3 evidence, 2026-12-28. Can ordinary reads change the recorded answer
when the store is unchanged? **Yes.** This is a correctness probe, with no
speed ranking or change to ledgr. Reproduce from the repository root in PowerShell.

```
Rscript --vanilla dev/spikes/persisted_data_placement/response/check.R <libraries root>
```

`<libraries root>` holds `lib-4bbd890d/` and `lib-v0.2.2/`, each an installed
ledgr with a `SOURCE_COMMIT.txt`. (Entry points made portable by the seed
author on 2026-12-29 at the maintainer's request; the first recorded version
named one machine's paths. The recorded CSVs are unchanged and the portable
checker reproduced them.)

[check.R](check.R) runs [probe.R](probe.R) serially in scratch directories,
diffs CSV lines, checks package scope by file list, size and modification time,
then reports the deliberate difference. To record a build, invoke probe.R with
`4bbd890d` or `v0.2.2` and an existing output directory. Installed libraries
under `ws3-ws9-env` report sources 4bbd890dea8bb6af5346f38cb29ade6b1a1013da
and 7539be452ad15f5ee39e408d14c25f83aa58389b. Windows x64, R 4.6.1, DBI 1.3.0,
duckdb 2.0.1. R warned about C.UTF-8 at startup. Both requested LC_COLLATE
settings succeeded explicitly. No worker pool. No timing inference.

- [Current](holds-4bbd890d.csv) and [prior](holds-v0.2.2.csv) use the same
  simulator arguments (AAA, BBB, Jan 2–12 2024, seed 7), separate stores,
  one seal per tied fixture. The strategy emits the names of its flat targets.
  First-cutoff resolution and all nine calls switch from AAA to BBB in English.
  v0.2.2 diagnostics follow. Current diagnostics remain AAA. Both current runs
  have nine omitted holds in nine cells. Compare identifiers across builds.
  `axis_close` comes from the input bars and v0.2.2 prices show rounding.
- [Caller settings](settings-4bbd890d.csv) change on a separate DBI connection
  to the same file. Reopening run2 changes all nine decoded IDs under nocase.
  A second snapshot with sessions alone isolates fixed-universe returns and
  case-distinct run IDs. DESC reverses time. Nocase matches both run keys.
  Reset restores each observation.
- **Gut.** The byte-keyed scratch equity read matches the public control's
  times and values under every setting. Dropping only ASC changes
  `explicit_matches` from TRUE to FALSE only under DESC. The checker reproduced
  all five recorded files and detected that change. These records capture
  defects and must never become expected product behaviour.
- [Prefixes](prefix-4bbd890d.csv) compare two reductions over the same stored
  AAA closes. Explicitly ordered SQL diverges from R sum at prefix six.
  [Fetch](fetch-4bbd890d.csv) inspects the driver's internal result frame for
  repeated, time-shifted bars. Doubling rows doubles retained data before
  fetch. Object size is neither an allocation trace nor a process peak.

Demote the checker-only classification, fixed-order sufficiency and the R
heap bound. Nothing deleted from ledgr. Other engines, hosts, workloads and
historical stores were not qualified. The maintainer owns tie semantics.
