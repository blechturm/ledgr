# Preparation 37 merge report

Nine of 14 conflict hunks resolved in the working tree. Five remain open.

- grid-phases.R inventory: ours requires readable results without digest sidecars; theirs verifies the reference input binding. Kept both.
- read-counts.R check: ours verifies the result digest and refuses read warnings; theirs verifies the input binding. Kept both before the count checker.
- read-counts.R run input: ours reads the original manifest, including an inline factory for promotion lookup; theirs requires a descriptor with a factory path, binds the input and stamps the installed build. Left open.
- read-counts.R publication: ours publishes with a digest; theirs rechecks and records the input binding. Kept both.
- reads.R lifecycle preparation: ours times ingestion and a verified reopen; theirs times a verified copy of a presealed descriptor and rejects inline callbacks. Left open.
- reads.R check: ours verifies the result digest and refuses read warnings; theirs verifies the input binding. Kept both before the reader checker.
- reads.R lifecycle publication and read input: ours publishes with a result digest and rejects experiment fields in timed manifests; theirs binds lifecycle evidence and requires an experiment path on the read descriptor. Left open.
- reads.R read publication: ours publishes with a result digest; theirs rechecks and records the input binding. Kept both.
- reconstruction-peak.R check: ours verifies the result digest and refuses read warnings; theirs verifies the input binding. Kept both before the reconstruction checker.
- reconstruction-peak.R run input: ours reads a timed manifest that forbids an experiment field; theirs requires an experiment path, binds the descriptor and stamps the installed build. Left open.
- reconstruction-peak.R publication: ours publishes with a result digest; theirs rechecks and records the input binding. Kept both.
- walk-forward.R fixture: ours used one synthetic builder and RDS loader; theirs splits synthetic descriptor preparation from loading. Kept the synthetic preparation entry used by the launcher.
- walk-forward.R check: ours verifies the result digest and refuses read warnings; theirs verifies the input binding. Kept both before the walk-forward checker.
- walk-forward.R sidecars and publication: ours checks warning-safe readback and an inline counts factory, then publishes a digest; theirs requires a counts factory path, binds the evidence and saves it. Left open.

The two automatic merges need the following decisions or corrections.
- common.R: use the warning-refusing RDS reader for validated descriptors. The scheduled inventory inherits digest verification even though grid and phase outputs and the walk-forward sidecars are saved without digest sidecars. Keep digest checks for reads-family results and readability checks for the other inventory entries.
- grids.R: the final inventory preserves readability-only checks and requires the new input binding. An old readable record without that binding cannot pass; the new evidence requirement and acceptance of those saved records need a disposition.
- grids.R and walk-forward.R: the automatic merge substitutes verified-copy work for the original timed opening and preparation work. Walk-forward originally built and sealed its timed study store. No decision was made to treat these observations as equivalent.
- reconstruction-peak.R: the automatically merged fill reference accepts finite nonnegative fees from our tip. Their helper refuses nonzero fees. The rule has no conflict marker and needs a disposition.
- The legacy reads-family manifests and counts factory cannot all remain usable under the single descriptor contract. No compatibility path was added.

Verification stopped at the unresolved requirements.
1. Parse: 0 files parsed.
2. Reads-family negative and fault cases: 0 run. Public rehearsals: 0 of 4 run.
3. Operator-input witnesses: 0 of 24 run across the four drivers. Clock-order witnesses: 0 run.
4. Saved or smallest-shape inventory checks: 0 of 3 run.
5. night_selftest.R: 0 cases run.

No R workloads, private inputs or full timing runs were used. No files under
dev/bench/timing/ changed. No Git index or history change was made.
