# Executor inventory

Use the [audit install](../../audit/m1/README.md), debug off, from the root.
Commands below use Rscript --vanilla with paths relative to
dev/spikes/terminal_publication/ (prefix each script with that directory).

* probe.R runs the alias check. core.R selects records. fork.R extracts
  only the terminal helpers, forcing the view by indexing on entry.
* run.R <scratch> compares the installed path with the extraction before
  writing parity.csv. fixtures.R uses public facts and test data builders.
  The two arms use identical snapshot bytes. Only the sweep ID clock/counter
  is held constant. ORDER BY ALL normalizes database retrieval, while the
  ordered public ledger and diagnostic tables also compare in reader order.
  No projected time columns are part of the equality claim.
* check.R reruns in scratch, checks package scope against d22beb29
  before and after and diffs parity.csv. Observed exit zero. check.R --gut
  replaces only the detached publisher with a no-op. On done the package
  refused with "Fold status disagrees with terminal completion evidence."
  The checker exited 1. This is an executor demonstration, not independent
  review. The observed CSV is provisional until the maintainer names a
  separate reviewer. It is not a frozen oracle.
* pairs.R <scratch.csv> starts fresh Windows workers serially. summarize.R
  <scratch.csv> reports paired deltas. Only use in an available window.
  Measurements are deliberately not byte-diffed. Original and extracted
  arms both compile with identical timers around the terminal call, including
  handoff and validation. Cold includes creating and sealing the snapshot.
  Warm uses it unchanged. Both include experiment setup, execution and
  materializing fills and equity or retained returns and closed trades.
  A worker runs cold and warm sweeps then cold and warm runs on separate
  stores. Process startup and compilation are outside elapsed clocks.
  Each side uses a separate process. The two allocation pairs use Rprofmem,
  excluded from time and peak comparisons. publish_alloc counts stack lines
  containing loop_publish and excludes argument setup. allocated covers the
  whole timed region. vector_peak is reset R Vcells max in bytes. peak is
  cumulative Windows peak working set sampled after each workflow.
  Host inventory before and during the 18:26-18:28 CET window showed Cut 58
  correctness jobs, no other observed timing campaign. No exclusive window
  or independent rerun claimed.
* Nothing deleted from ledgr. Demote frame-name reduction as a success
  measure and apparent warm sweep gains as a shipping argument. Keep the
  publication cost breakdown and the independently reproducible reopen gap.
  No pulse-stage alternative, additional engine or provenance registry.
