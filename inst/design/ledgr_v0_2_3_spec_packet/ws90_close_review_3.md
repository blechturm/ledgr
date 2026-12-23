# Workstream 90 close review, round 3

Role: record, independent Type 1 review, 2026-12-23.
Status: under review, subject to maintainer disposition.
Reviewer: Claude CLI Fable 5.2, high effort, fresh read-only session.
Authority: Cut 52 intermediate delegation, subject to green review.

## Brief

Mode: Type 1 focused independent WS90 re-review at fa684697. Codex drafted this brief at the maintainer's request under delegation. Review framing provisional. Inspect AGENTS.md, inst/design/rfc_cycle.md Briefs, inst/design/ledgr_v0_2_3_spec_packet/ws90_close_review_2.md and the WS90 tickets and Cut 52 amendments in tickets.yml. Verify the second evidence correction against the findings, including the scope claim, the artifact identification, original and new observations, and sender assertion. Independently challenge whether the probes answer the question. See dev/bench/v0_2_3_cut52_helpers/README.md (WS90 corrections 1 and 2), call-observations.txt, call-probe.R, call-boundary.R and second-host.R, the relevant timing/measure.R and protocols/cut52-helpers-1/workloads.R, and R/strategy-definition.R as useful.
Give a separate verdict on the evidence corrections and on WS90 and Cut 52 close. Neither a product fix nor a new gate attempt is presented. M1 and the two H1 failures remain unresolved as do the transport and repeat decisions and cold read. No waivers. Flag any remaining actionable defect with evidence and user consequence. A third correction would require maintainer disposition under the stop rule. Fresh read-only session. Only use Read, Grep and Glob on relevant repository files. No .tmp, .git, libraries, credentials, private research or H1 files, external files, shell, delegation, edits or network. State limits. Concise Markdown by stdout only.

## Independent response

# WS90 re-review at fa684697 (Type 1, focused)

**Evidence corrections: PASS.** Correction 2 answers round 2's findings, and I am not requesting a third correction. **WS90 and Cut 52: cannot close.** The framing is provisional until you accept it, and nothing here waives a gate.

## Correction 2 against the round 2 findings

| Item | Result | Basis |
| --- | --- | --- |
| Scope claim (gate cannot see the gap) | Holds for the shapes probed | `private-*.log`: both arms have no bytecode at the boundary or after warmup, and admitted cost is 6.17/6.00 against 6.00/5.83 µs, so the gap vanishes once compile state is equal. `boundary-*.log`: plain and transition stay interpreted, schur and both folds are compiled by call 25, on both arms, with identical work strings. |
| Probe mirrors the gate | Yes | `call-boundary.R:17-18` and `call-probe.R:5-8` load workloads the way `measure.R:54-55` does. The boundary probe runs the pinned `cut52` itself, so the candidate takes the real composed path. |
| Lock versus enclosure | Separated | `scope-*.log`: only the global environment itself warms to bytecode; children of global and of base stay interpreted, locked or not. The `call-probe.R:55-65` reparse avoids a shared body. |
| Original observations | Retained and consistent | All 24 medians in the correction 1 table match the twelve logs. The quoted 3.67, 4.83/5.00, 4.67/4.67 and 4.00/3.83 figures match the script-candidate logs. |
| Artifact identification | Adequate | `README.md:1663-1666` gives the archive SHA-256 and states 2f731471 and no change under R, src, DESCRIPTION or NAMESPACE. Boundary logs print the arm commit. |
| Suite versus check | Distinguished | `README.md:1659-1662`, `tickets.yml:24962-24964`. |
| Sender assertion | Present, correctly ordered | `second-host.R:18` asserts `dir.exists(folder)` before the path is emitted at line 20; line 22 also checks the marker and a non-empty path. |
| Ticket record | Accurate | `tickets.yml:13057-13060,24952-24957` |

## Do the probes answer the question?

Yes for the question asked: whether the frozen window can observe the top-level script regression. It cannot, and it could not certify a fix. The compile flags are deterministic observations, not timings, so one process per arm is enough.

- **The pattern fits R's JIT rule as I recall it.** Small loop-free closures compile only when their enclosure is the global environment; larger ones compile on the second call anywhere. My hand scoring puts plain and the nested transition below the threshold and schur and the fold rule above it, matching every boundary row.
- **Affected population.** The gap is confined to small loop-free strategies that the base arm compiled: those defined at top level, and those returned by compiled factories. That is the taught workflow; `experiment-store.qmd:451-455` is an example.
- **No user workaround exists.** `strategy-definition.R:52,63-64` rebuilds from formals and body, and the factory logs show a precompiled closure arriving interpreted on the candidate.

What the probes do not answer:

- **Whole-run magnitude.** No top-level A/B run exists. The roughly 1 µs per call was measured during a package build at 10 ms resolution. My inference, not measured, is that the whole-run effect sits below what the calibrated limits resolve.
- **Workers, sweep cells, other R versions and the size threshold.** These are unobserved and disclosed (`README.md:1636-1638`); the probe ran only `op=run, n=1` in the parent.

## Notes, non-blocking

1. **`run_signal` is registered but has no boundary log** (`matrix.csv:6`). The probe inspects the outer callable, which for a signal strategy is the package wrapper (`signal-strategy.R:77`) and hides the inner user function. By reasoning both arms should match there too. "The registered workloads miss" (`tickets.yml:13059`) is one shape wider than what was observed; the conclusion does not depend on it.
2. **The "stdout" label is not uniform** (`README.md:1620-1621`). The twelve original logs contain trace's "Tracing function" lines; the private, scope and boundary logs do not, though they call `trace` the same way. I believe those lines go to stderr, so the two batches were captured differently. Conclusions are unaffected.
3. **Earlier attribution reads stale.** `README.md:1484-1487` still places the transition gap in `move_book`, `limit_step` and context access. `helper-cost.R:3` and `inline.R:4` source at top level, so this is the same bytecode effect.

## Close disposition

- **WS90: cannot close.** Both tickets correctly stay `in_progress`.
  - LDG-3385: F1 is identified but not fixed (`strategy-definition.R:59-65`), and M1 blocks. The two H1 failures (1.132087 and 1.139224 against 1.10) and the 11.105% transport decision are open.
  - LDG-3384: open on your cold read.
- **Cut 52: cannot close.** The same items remain, plus the audited-repeat cost and acceptance of this framing.
- **Delegated acceptance does not apply.** The corrections pass; the workstream is not green.

## Maintainer decisions

1. **M1 disposition of F1.** A fix is a new candidate, so it needs recorded authority for new gate attempts (`tickets.yml:11334-11337`), and H1 cannot be reused after a code change (`tickets.yml:11397-11398`).
2. **How a fix is certified.** The protocol is immutable (`tickets.yml:11376`) and blind to this gap. A wall-clock witness may not resolve about 1 µs per call; a compile-state assertion at the live boundary on a top-level script would. You should set that criterion, not the fix's author.
3. **Any remedy that changes what admission builds** (for example compiling the admitted callable) touches identity, transport and recovery. I would return `NEEDS_TYPE_2` when one is proposed.
4. H1, transport, audited repeat and cold read, as before.

## Verification limits

- I ran nothing and had no git access, so I could not confirm the tree is fa684697, diff against 2f731471 or 22613550, or confirm the twelve logs are the originals rather than reruns. Their exact match to the correction 1 table makes reruns unlikely.
- The JIT rule, my body-size scoring and trace's output stream are from memory.
- The archive hash, the second-host rerun result and the suite counts are taken from the record; no output is retained for them.
- H1 files were not examined. Of the timing record I read only five rows of `verdicts.csv`.

## Author verification and routing

Accept the evidence assessment under the delegated review process.
No third correction requested. The observed scope is the five probed
run shapes. No conclusion about the inner signal callback, every
strategy or all R versions. The first logs include trace messages
alongside the printed results. Later captures contain stdout alone.
The earlier helper profile identifies where time was sampled. The
matched compilation controls give the stronger explanation of the gap.

Neither acceptance nor a new measurement follows. Preserve the frozen
protocol. Recommend a separate real-script witness at the live callback
with an economic comparison and construction cost check. Ask for
maintainer disposition before any new candidate or gate attempt. Retain
the two memory misses and route the transport and repeat-promotion costs
to the maintainer with WS9 follow-up. Obtain the cold read on the three
corrected articles. Both tickets, this workstream and Cut 52 remain open.
