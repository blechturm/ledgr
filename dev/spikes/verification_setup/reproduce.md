# Reproducing the setup diagnostics

Role: record, non-binding reproduction notes.
Status: working, supplementary to the diagnostics.
Authority: [WS113 setup evidence](README.md).

Use absolute paths and Rscript --vanilla, with debug off. Use the focused
installation on R_LIBS unless indicated. No script invokes the timing
harness. Never write into a timing record or modify the original inputs.

1. [Probe](probe.R) checks the installed seams. [Check](check.R) requires
   no arguments, private input or additional timings. It diffs the
   [answers](evidence/answers.csv) from [run](run.R), [held-driver cases](driver.R)
   and the original Cut 57 records against retained CSVs. The two defective
   metadata cases use injected catalogue results. The status fixtures
   derive from typed family rows including modified revisions and times
   at the resolver seam. A deliberate empty grouping changes mixed and
   reversed results under both grouped variants. The package and design
   trees must match their entry state. The earlier order spike is not required.
2. [Noise](noise.R) takes an existing output directory and optionally the
   local archive `ledgr-research/.scratch/ws14-cut33/f5930476-cold`.
   The second argument adds historical controls only. `busy1/2` are
   maximum overlapping-process CPU seconds divided by interval seconds
   for the next host sample. They may exceed one. No process names saved.
3. For optional descriptive measurements use an empty scratch directory
   S and the retained inputs CSV I from [Cut 57](../../bench/timing/protocols/cut57-snapshot/protocol.md).
   [Sample](sample.R) takes I and S/sample. It launches [components](components.R)
   on fresh local copies. Run [driver](driver.R) with S for the held
   controls and separately with I, index 1 through 12 and S, one fresh
   process per index. [Counts](counts.R) takes I and S, uses read-only
   connections and checks two scans against the installed result. Run
   [run](run.R) with S/first and `profile` for the local clocks.
4. For the original base use its separate R_LIBS. Run [baseline.ps1](baseline.ps1)
   in a dedicated Windows shell with Rscript path, I and S/base, in order.
   It sets only that shell's processor affinity for its [children](baseline.R)
   and restores it on exit. [Jitter](jitter.R) takes I and S on normal
   affinity. Only its private connections set thread counts. Then use
   [collect](collect.R) with S and an existing new output directory.
   Compare raw clocks descriptively. The reproducible diff concerns
   deterministic results and retained historical pairs only.
