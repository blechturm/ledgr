# Night 1 sheet: independent confirmation

Role: record · 2027-01-01, 04:19
First pass on `47388e766`: `CHANGES_REQUIRED`, three findings. Two were in
the registered v0.2.2 comparison protocol (it demanded 24 threads although the
runner allows 16; side records named by process id), one in the launch note
(no Cut 43 declaration step, no morning checks). One correction round,
`9ac022358`, as a draft: the registered protocol is unchanged until the
maintainer decides. The closing confirmation (a fresh Codex session, Astra,
high) follows unchanged. `a5fb8943c` changed wording in the launch note
afterwards; the release lead read that diff.

---

**CONFIRMED**

| Check | Result | Evidence |
|---|---|---|
| 1. Diff scope | PASS | Only the three named files changed. Workloads, clocks, repetitions, work strings, matrix and thresholds are unchanged. |
| 2. Threads | PASS | Both v0.2.2 and `ac908393` accepted `book_12x90_cold` at 16 under `0xFFFF` and refused at 24 unmasked. Pinned DuckDB 2.0.0, TTR 0.24.4 and equal work strings confirmed. |
| 3. Side records | PASS | `measure.R` received `--slot=9` and `--slot=10`, producing the corresponding filenames. Repeating slot 10 returned an explicit error and preserved the original SHA-256. |
| 4. Declaration and environment | PASS | Both argument lists match `declare.R`. The captured command matches the sheet’s parsed arguments. Absent and empty report folders both predict `attempt-1`. Capture creates neither the report nor `steps.csv`. |
| 5. Morning checks | PASS | Generated plans on both sheets contain exactly 48 and 128 unique consecutive slots. Checker, label and receipt paths and arguments agree with their implementations. |

## Findings

No blocking finding under the stated reachability and evidence-loss rule.

## Notes

- **Connection identity.** Both builds reopen store connections. The post-clock check reads a fresh connection, so it does not independently prove every timed connection’s setting. Tracing confirmed the timed store connections also used 16 masked and 24 unmasked.
- **Side records.** Both workload paths write after their clocks. Refusal propagates through the raw error row to an invalid attempt. Sequential `seq_along()` numbering excludes zero, missing and repeated planned slots. Separate observation folders prevent cross-window collisions. Existing readers remain compatible.
- **Declaration.** Create the sibling records directory beforehand. The quoted command survives PowerShell and matches the actual argument vector. Section A’s literal all-arguments-quoted string comparison would require equivalent quoting normalization for the manual binding check. Compare the ten frozen files separately, since `declare.R` does not inventory them.
- **Restoration.** The added library and Rtools settings resolve consistently. The launch PowerShell remains masked after the runner exits. Check fresh-process affinity from an independently opened shell. I verified inheritance at 65535 and an independent shell at 16777215.
- **Limits.** I used the actual workload exercise and unchanged `measure.R` with scratch host-probe substitution. Declaration argument and path tests used synthetic inputs and extracted logic. I did not inspect operator registries, run full archive capture, exercise larger cells, replay live records, change power settings or run the night. The final candidate remains unverified.
- The deliberate registration difference remains for the maintainer’s decision. No checkout file changed.
