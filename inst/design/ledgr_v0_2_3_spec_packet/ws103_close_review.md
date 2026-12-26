# WS103 independent close review

Role: record, non-binding.
Status: accepted under delegated intermediate acceptance.
Authority: [Cut 55 and LDG-3404–3405](tickets.yml) govern.
Codex used the delegated Type 1 brief with fresh Claude CLI Fable at high
effort. Challenge the identity projection, shared components, interrupted
publication, copied-run answers and their inputs. Review was read only.
Codex ran the probes. Base 6f25eec9 plus the WS103 working tree.

## Round 1 · CHANGES_REQUIRED

- F1. The first review overlapped the last 31-topic debug-on pass. It
  finished green. Repeated the [two-arm control](cut55_baseline.md#ws103-installed-comparisons)
  with the corrected installation and fresh output directory. Both
  processes exited zero and the cross-build comparison printed PASS.
- F2. Confirmed. Removing all three metric fields changed a 365-day
  calendar to the 252-day default. Only registration can resolve omitted
  settings. The reader now refuses with ledgr_invalid_metric_context.
  [The copy test](../../../tests/testthat/test-native-run-record.R)
  also checks an explicit reporting override.
- F3. Confirmed. Changing close to volume in a committed attempt with
  interrupted publication still allowed DONE. The corrected recovery
  refuses with ledgr_invalid_run and retains FAILED. The
  [rollback test](../../../tests/testthat/test-state-reconstruction.R)
  compares every stored table including row IDs before and after refusal.
  Recovery checks version and metric evidence before publication too.
- F4. The interim saved-sweep probe passed on both sides of the fixes.
  Saved, reopened, extracted and promoted a candidate with fixed fee 1
  and maximum weight 1, then with the maximum supplied as ledgr_param("w")
  resolved to 1. Both charged exactly 1 and preserved both hashes.
  The sole schema-9 sweep carrier continues to be decoded at its existing
  boundary until LDG-3409. Hashing and promotion consume typed values.
  Linked walk-forward candidates consume native run plans directly.
- F5. Corrected the stale rule 8 reference in NEWS.
- F6. Unsupported internal records now report a run-record error with
  the original cause. No new parameter role or grammar. No reachable
  offending production value was found.

The corrected installation ran ten affected topics with debug on. The only
mismatch was a new test expecting an integer DBI update count where the
driver returned double 1. Corrected its literal type. The preceding
installation failed the new rollback witness by publishing DONE.
The corrected build passed the whole state-reconstruction topic plus
result reads and provider timing after two split-store fixtures supplied
their paths explicitly. Additional installed coverage included connections,
terminal markers, retention, compiled accounting, completion and fold evidence.
The 31-topic run above preceded these focused corrections.

## Focused confirmation (PASS)

Fresh Claude CLI Fable at high effort passed F1-F6. Codex matched all 158
installed R sources to the reviewed tree. The ten topics were candidate-evidence,
execution-and-feature-identity, native-run-record, persistence-current-format,
persistence-run-lifecycle, persistence-telemetry-and-recovery, standard-metrics,
state-reconstruction, verification-store-and-codebase-gates and walk-forward-fold-lifecycle.
The two split-store cases in result-reads-and-explanations and
provider-knowledge-and-timing were outside the earlier 31 topics.
Their test harness relied on a stored path which a portable config omits.
They now supply the source path like the production caller.

At the reviewer's suggestion Codex also damaged versions and context
bindings separately at interrupted publication. Both refused with the
expected class and left all tables unchanged. The installed debug-on
state-reconstruction topic passed again. Codex accepts both reviews and WS103.
