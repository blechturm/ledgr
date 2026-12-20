# Cut 49 review, round 2 (revision 2)

Role: record, independent focused ticket-cut re-review under `inst/design/rfc_cycle.md:268-324`.
Status: accepted, 2026-12-20 (focused review framing).
Authority: the maintainer accepted the Codex-drafted brief
and response together. This review grants no implementation authority.
Mode: Type 1
Reviewer: Claude CLI 2.1.346, Claude Opus 5.5, fresh read-only session.
Date: 2026-12-20.
Verdict: PASS_AFTER_PATCHES

## Brief supplied to the reviewer

Mode: Type 1 focused ticket-cut re-review. Brief drafted by Codex for the maintainer, who requested a fresh Claude CLI session.

Does Cut 49 revision 2 resolve F1-F5 of the accepted first review? Are the inputs right, how do you know independently, and does the revision introduce any new defect, including in its exact limits on updating the frozen record? Limit scope to the corrections and their interactions. Apply the NEEDS_TYPE_2 stop rule for design concerns.

Repository C:/Users/maxth/Documents/GitHub/ledgr, release/v0.3.0 at fd2c2398dfe1b7b3d059b2787a490b87f88a0c5b. Review the uncommitted inst/design/ledgr_v0_2_3_spec_packet/tickets.yml (b1a4c608, lines 10084-10299, 11268-11274 and 21441-21598), README.md (1b418da2) and cut_review_49.md (59176107) in that packet. Read AGENTS.md and inst/design/rfc_cycle.md. Verify against the relevant plan, contracts, playbook, source, checker and records. %TEMP%/ledgr-cut49-fd2c2398-7202065d/review-r2-36c03d39 holds the two draft diffs against the base, the scratch probe, logs, output records and comparison files. Ignore unrelated untracked work.

Read-only file and search tools only. No shell, edits, implementation, delegation, commit or push. Use absolute paths. Return a single verdict, a concise disposition for each F1-F5, file:line evidence and verification limits. If there are findings, return the Markdown review with severity and actionable reasons. Do not write a file.

## Independent review

Revision 2 resolves F1–F5 from round 1. The measured inputs check out against the probe records, which I read myself. I found two new minor problems, both in the provenance and update wording of LDG-3363. Each needs a small text fix, and neither is a design question, so this is not NEEDS_TYPE_2. The change limits for the frozen record are exact, they agree with the probe output, and they are tight enough.

## F1–F5

| # | Disposition | Evidence |
|---|---|---|
| F1 | **Resolved.** The scratch probe was actually run. The 16-path delta matches the output, and LDG-3363 now authorizes only those exact values. | `tickets.yml:10144-10212`, `:21485-21493`; my comparison is below |
| F2 | **Resolved.** The cut now requires a disposable checkout and a fresh `R CMD INSTALL --preclean` build. It records the build command, compiler and SHA, and records the loaded DLL's path and digest outside the frozen payload. It also drops the requirement that the two paths be identical, based on what run1 showed. | `:21509-21518`; `clean.log`; `run1.log:2`; `run2.log:1`; `run3.log:1` |
| F3 | **Resolved, with N1 below.** The checker now owns the check through `--repo`. It compares commit to HEAD and both versions to DESCRIPTION. It requires clean inputs under D, binds every script to the checkout and has self-tests for corruption. | `:21519-21534` |
| F4 | **Resolved.** The extra callers are now listed: the memory benchmark at `helpers.R:9,14,101-102`, `run_case.R:13,51,154` and `run_suite.R:32-33`. Shared helpers keep their signature and behavior. Terminal-only checks stay local. | `:10261-10268`; matches `dev/bench/v0_2_2_durable_run_memory/helpers.R:9,14,101-102` and D `run_case.R`/`run_suite.R`. `run_suite.R:29` (`git_commit <- lwreg_git_commit`) isn't cited, but "commit … helpers" covers it. |
| F5 | **Resolved, with N2 below.** Updates start from a pinned prior blob, write a temporary file, read it back and replace the original in one step. The cut also requires scratch proofs that a failure leaves the old file byte-identical, and says `--accept` never certifies a build. | `:21494-21508` |

## How I checked the inputs

- **Identity paths and diagnostics.** I compared `out3/terminal_release.json` and `out2` against the checked-in `D/evidence/terminal_release/expected.json`:
  - Exactly 13 hash replacements: the top-level snapshot hash, plus snapshot, config and strategy-source hashes in each of the four arms.
  - Exactly 3 added `sizing/*` keys.
  - `feature_set_hash`, `risk_chain_hash`, both `strategy_params_hash` values, all IDs and all 11 existing diagnostic counts are unchanged.
  - The valuation block, terminal outcomes and warning lines are identical.
  - Round 1 worried that the feature-set and risk-chain hashes might move. They did not.
- **Delta file.** `delta.csv` agrees with all of the above.
- **Events.** I counted fills per rebalance: 30, 29, 30, 28, 30, 29, 28, 28, 29, 30, 30, 30, 23, 29. That puts the T10 disposition at zero-based index 403, as the cut says. The 23-fill rebalance at 1998-12-24 is missing exactly the T10 sale, which fits the single `execution_bar_missing`.
- **Delta (d).** `run3.log:34-45` shows 24 rebalance pulses whose rounded counts sum to 688. The liquidation is at 1998-12-23 (session 253), T10, going from 778 to 0. The one `sizing_intent_unavailable` is at session 2 with `raw_quantity_targets`. This matches `contracts.md:2193` and `R/fold-loop.R:975-977`.
- **Restart.** `run2.log` and `run3.log` show FAILED with "Run interrupted before completion." (`R/backtest-runner.R:299`) and no completion evidence. After the rerun, only ledger `event_id`/`run_id` and diagnostic `run_id` differ, across 678, 504 and 17,017 rows. Reopen is identical.
- **Probe fixture.** Compared with `D/terminal_release.R`, the probe changes only the strategy (lines 108-120), the DLL check and diagnostic prints. Lines 38-103 and 117-126 of the original and the oracles at 203-236 are preserved.
- **Strategy hash.** The strategy-source hash is a SHA of `deparse(fn)` (`R/strategy-provenance.R:59-77`, `R/determinism.R:48-50`). It ignores comments and formatting but includes string literals. Requiring "Preserve the measured strategy body" therefore correctly ties the hash to the probe's exact code.
- **Citations.** The cited contract, runner and helper ranges resolve as described: `contracts.md:815-825,1099-1107`, `D/helpers.R:341-353,433-448`, `D/terminal_release.R:130-164,238-274`.

## Findings

**N1. Minor: the F3 input check conflicts with F2's build outputs, and nothing automated compares the loaded DLL with the recorded build SHA.**

- **The conflict.** F3 requires "clean tracked and untracked source inputs under … src … before execution and at verification" and says the current guard "misses … ignored binaries" (`tickets.yml:21529-21532`). But F2 requires a build in place, which leaves the ignored `src/ledgr.dll` and `src/*.o` in the checkout. The probe's DLL comparison relied on exactly that file (`probe/terminal_release.R:36`). If the new check counts ignored files, it fails on its own build. If it doesn't, the sentence about ignored binaries means nothing. The existing guard also tolerates untracked `.gcda` files (`D/helpers.R:351`). The implementer would have to decide which reading applies.
- **The missing comparison.** F3 compares the loaded digest with "the fresh build file in that checkout" (`:21526-21527`). That is whatever file is present when the checker runs, so the comparison is circular. F2's "Require the loaded bytes to match that build" (`:21517`) is the real binding, but no check owns it.
- **Fix.**
  - Before the build, fail if anything ignored or untracked exists under `src`.
  - After the build, allow only the outputs of the recorded build command.
  - Have `--repo` verification compare the loaded digest with the build SHA recorded at build time, for example by passing it as an argument or reading it from the build record, not only with the file currently present.
  - Add a self-test where the DLL is swapped after the build.

**N2. Minor: the cut doesn't say where the authorized delta lives for the automatic refusal.**

- **Evidence.** In update mode, `--accept` must itself refuse any unexpected difference and leave the old file byte-identical (`:21503-21507`). So it needs the 16 authorized paths and values, plus blob `d2f5c575`, as machine-readable input. The cut doesn't say where that list is stored. It also doesn't reconcile the list with "No second accepted baseline at runtime" (`:21482`), or say what `--accept` does once the pin has moved.
- **Fix.** One sentence would do. For example: the authorized path and value list, keyed to prior blob `d2f5c575`, is read only in update mode, and ordinary runs never consult it. Once the expectation is no longer that blob, `--accept` refuses. The operator documentation records this.

**Optional, not a finding.** Because the strategy hash covers string literals, the probe's option name `ledgr.probe.interrupt` will stay in the committed fixture. Renaming it would change the strategy-source and config hashes and need renewed review. If a neutral name is wanted, re-probe with it before acceptance.

## Verification limits

- I only read files and ran nothing. That means no probe or checker rerun, no `testthat` run and no Git commands. I couldn't verify these blob IDs or file hashes: `b1a4c608`, `1b418da2`, `59176107`, `d2f5c575`, the output SHA `12a035e0…` or the DLL SHA `9be5576e…`.
- I compared the identity, diagnostics, valuation, terminal and warning sections field by field. I spot-checked the event and equity arrays (start, the three dispositions, the per-rebalance fill counts and the final values) rather than comparing every element. For full array equality I'm relying on `delta.csv`.
- `out2` and `out3` match on every identity and diagnostic line I extracted. I didn't compare them byte for byte.
- I didn't re-review anything outside the corrections and how they interact, such as grouping or authority, or the round 1 restart and sizing analysis.
- I relied on the round 1 citations for `R/backtest-runner.R:291-305,514-525`, `R/run-store.R:1002-1021` and `release_ci_playbook.md`, apart from the FAILED message I checked above.

## Recorder's checks

Codex verified the reviewed Git blob IDs in the brief and the prior expectation
`d2f5c5752a17d014ca90491812d13ab701467ca3`. The scratch path in the brief
is abbreviated above. D and H have the meanings in Cut 49's measured inputs.

Several LDG-3363 line numbers in the review are offset. In the reviewed
`tickets.yml` blob `b1a4c608`, see lines 21509-21515 for the single baseline,
21518-21535 for F1, 21537-21549 for F5 and N2, 21551-21560 for F2 and
21562-21576 for F3 and N1. The measured changes are at 10185-10212.

- The scratch build left `ledgr.dll` and three object files under `src/`
  (ignored by `.gitignore:22-23`). The draft already requires the loaded
  bytes to match that build. N1 asks when to check for unexpected files and
  how the checker obtains the independent build-time digest. N2 concerns
  how the updater enforces the list already specified in prose.
- The scratch probe also changes interrupt handling, reads the failed run
  and checks FAILED in place of RUNNING. See the changes against
  `D/terminal_release.R:167-198`. The reviewer's fixture summary above
  omits those changes.
- Codex compared the supplied JSON recursively, including the complete event
  and equity arrays. The historical control and frozen expectation agree on
  snapshot, native identities and outputs. The two scratch outputs share
  SHA-256 `12a035e0f6eb849930ffce18f1e02bbb357666f39ecd2dc00c30d75d06ac7fed`.
  All 16 differences agree with the recorded delta. The wrong-price control
  changes only event 403 (zero-based), leaving equity unchanged.
- The scratch DLL's SHA-256 was
  `9be5576e3f47d71f52946068006215f443548f3ddf0dc3ae3e813aa976e6adeb`,
  matching both successful probe logs. These checks used existing evidence.
  Neither reviewer reran the release gate or package suite in this round.
