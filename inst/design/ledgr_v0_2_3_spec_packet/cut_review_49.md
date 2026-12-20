# Cut 49 review, round 1

Role: record, independent ticket-cut review under `inst/design/rfc_cycle.md:268-324`.
Status: accepted, 2026-12-20 (round 1 review framing).
Authority: the maintainer accepted the Codex-drafted brief and response
together. See [Cut 49](tickets.yml) for the revision 2 proposal. This
review grants no implementation authority.
Mode: Type 1
Reviewer: Claude CLI 2.1.346, Claude Opus 5.5, fresh read-only session.
Date: 2026-12-20.
Verdict: CHANGES_REQUIRED

## Brief supplied to the reviewer

Mode: Independent ticket-cut review, Type 1 then Type 2. Brief drafted by Codex for the maintainer, who requested a fresh Claude CLI review.

Review ledgr v0.3.0 Cut 49 revision 1 on release/v0.3.0 at C:/Users/maxth/Documents/GitHub/ledgr, base fd2c2398dfe1b7b3d059b2787a490b87f88a0c5b. The draft is uncommitted in inst/design/ledgr_v0_2_3_spec_packet/tickets.yml (blob 3e42807c, lines 10084-10210, 11179-11185, 21352-21477) and its sibling README.md (76cc90a1).

Type 1: Are the inputs right, how do you know independently, and does every accepted requirement have an owner? Apply the NEEDS_TYPE_2 stop rule for design concerns.
Type 2: Are the grouping, scope, review points and proposed limits on updating the oracle sound?

Read AGENTS.md, inst/design/rfc_cycle.md and the applicable release plan, contracts and playbook. Test the proposal against the actual runner, checker, package and records. The directory %TEMP%/ledgr-cut49-review-f418da8eedd14e718e3cffecedbfc63c contains draft.diff and the three referenced R files from tag v0.2.2. Ignore unrelated untracked work.

Read-only file inspection. No shell, edits, implementation, delegation, commit or push. Use absolute paths. Return one Markdown review with a single verdict, numbered actionable findings if any, severity, file:line evidence and verification limits. Do not write a file.

## Independent review

This is not NEEDS_TYPE_2. The design direction holds up against the code. The cut can't be accepted yet because it pre-authorizes changes to the frozen oracle before anyone has measured what those changes are, and because some parts of LDG-3363 are left for the implementer to decide.

## Type 1: inputs and ownership

**Inputs I checked independently and found correct:**

- **The failure mechanism.** `D/terminal_release.R:111` reads `ctx$vec`. `vec` is a retired field (`R/pulse-context.R:84`) and is refused at `:224`. No code under `R/` reads `ledgr.interrupt`; a search found it only under `dev/`.
- **The sizing mapping in decision (1).**
  - `ctx$buyable` is `member & !target_restricted` (`R/pulse-context.R:150-159`). That is the same as the old admissible plane (`v0.2.2/R/pulse-context.R:960`).
  - The old sizer took `equity_fraction` of equity minus the reserved holdings (`v0.2.2/R/strategy-helpers.R:397-418,435`). That equals `capital_base = "remaining_equity"` (`R/strategy-helpers.R:898-904`).
  - Frozen holdings get the restriction reason `valuation_frozen` (`R/availability-economics.R:182`). So T05 at rebalance session 127, T10 at 274 and T25 at 484 are the reserved holdings, and `total_equity` would size differently.
  - T10 at session 253 is buyable but has no close, so it is targeted to zero (`R/strategy-helpers.R:807-815`). That sale can't execute on the next session, which is consistent with the single `execution_bar_missing` count in `expected.json:64`.
  - The rebalance sessions (1 + 21k) never include the disposition sessions 280, 301 or 332. So no held index leaver reaches the helper, and `index_leavers` is never needed.
- **The restart semantics in decision (2).** These match `inst/design/contracts.md:1872-1880,1892-1901`, `R/backtest-runner.R:289-315,514-526`, `R/run-resume.R:13-55` and `tests/testthat/test-persistence-completion-evidence.R:84-113`.
- **The historical control.** The WS54 record differs from the expectation only in `snapshot_id`; config hashes are equal even though `package_version` is 0.2.1.0 (`evidence/ws54_terminal/terminal_release.json:2-48`). H uses `terminal-release-v1` at 5fb8aad8.
- **The checker and write path.** The checker compares only three sections (`check_terminal_record.R:16-17`). `--accept` writes before failures are tested (`terminal_release.R:255-258` against `:269-272`).
- **Counts.** 675 fills + 3 dispositions = 678 events. 38 + 26 + 21 = 85 frozen instrument-sessions. 14433 + 602 + 85 = 30 × 504 decision rows.
- **Citations.** All cited line ranges resolve to the code described.

**Ownership.** Every WS13 early-release-check requirement (`macro_plan.md:1063-1073`) has an owner in LDG-3362 or LDG-3363. The rerun on the final candidate belongs to the release-gate ticket under `release_ci_playbook.md:227-229`. The helper audit is owned by LDG-3362 acceptance 5, but the audit is incomplete (Finding 4).

## Type 2: grouping, scope, review points and oracle limits

- **Grouping.** One workstream with two serial tickets is sound. Running "red pending LDG-3363" is never treated as a pass.
- **Scope.** The scope is correctly limited to tooling. The fault design is right: it is scoped to one invocation, keeps the parameters, and reads the failed row before retrying.
- **Oracle limits.** The limits are the right kind: an exact pin, preserved IDs and arm pairing, preserved parameter hashes, a stop on any other difference, and no `--accept` as verification. They are only as sound as the prediction behind them (Finding 1).

## Findings

**1. Major: the permitted oracle changes are predicted, not measured (rule 11).**

- **Evidence.** Macro rule 11 (`macro_plan.md:223-227`) requires a cut to run every oracle it relies on against the unchanged base and to settle surprises in the cut text. `measured_inputs` (1)-(4) only reproduce the first-decision failure, run two test topics and run the checker on old records. Nobody ran the repaired fixture. So LDG-3363 acceptance 2 lists categories (rule-5 and rule-7 hashes, sizing counts, warning wording) without knowing the actual difference.
- **Plausible differences outside the list:**
  - Cut 43 changed the stored diagnostic trace and its codec (`contracts.md:1830-1863`; packet `README.md:24-27`). The logical counts in `expected.json:59-71` could move.
  - `feature_set_hash` and `risk_chain_hash` may be affected by rule 7, and the cut forbids updating them.
  - Valuation summary fields may have changed shape.
- **Effect.** Any of these stops implementation for a new maintainer decision, which rule 11 exists to prevent. The probe is cheap: the product tree stays unchanged, a scratch copy of `terminal_release.R` gets the decision (1) strategy and decision (2) fault, and nothing is written to `expected.json`.
- **Required fix.** Run that probe on fd2c2398 and record the JSON-path-level difference from `expected.json` and H. Then replace the categories in LDG-3363 acceptance 2 with the exact paths and their causes.
- **Alternative.** If the maintainer won't probe now, add a review point between LDG-3362 and LDG-3363 so the comparison is reviewed before the pin changes. `rfc_cycle.md:293-294` asks for Type 2 first when a workstream chooses an oracle. This cut review can only fill that role once the difference is known.

**2. Moderate: the native code the gate loads has no recorded provenance.**

- **Evidence.**
  - `terminal_release.R:33` uses `load_all(compile = FALSE)`, so it loads whatever `src/ledgr.dll` is present.
  - `src/*.o`, `*.dll` and `*.gcda` are gitignored (`.gitignore:22-26`), so the guard at `helpers.R:341-353` can't see a stale or foreign binary.
  - The working tree currently contains `src/ledgr.dll`, `.o` and `.gcda` files. The `.gcda` files suggest a coverage-instrumented build.
  - A fresh clone has no DLL at all.
- **Effect.** LDG-3363 acceptance 3 only says "Build current native code first if required." That doesn't bind the certified commit to the code that actually ran.
- **Required fix.** In the disposable checkout, always compile from the committed sources. Record the build command and the DLL hash, and include that in the provenance check.

**3. Moderate: the "separate provenance check" has no defined form or owner.**

- **Evidence.** LDG-3363 acceptance 3 requires that a mismatched commit or version be rejected "by the separate provenance check". It also says to check the runner, checker and expectation "separately". The LDG-3363 scope names neither a file nor a mode, and `measured_inputs` (4) describes this as a check at evidence capture.
- **Effect.** The implementer would have to design it, which is another rule-11 decision deferred.
- **Required fix.** Name it. One option: a `--repo` mode in `check_terminal_record.R` that compares `commit` with `git rev-parse HEAD`, compares `package_version` with DESCRIPTION, and requires a clean `git status` for `dev/bench/v0_2_2_long_window_regression`. Give it corruption self-tests.

**4. Minor: the shared-helper caller audit missed a caller outside D.**

- **Evidence.** `dev/bench/v0_2_2_durable_run_memory/helpers.R:9` sources D/helpers.R and uses `lwreg_product_tree_status` and `lwreg_git_commit` (`:101-102`). The terminal path depends on both functions. `lwreg_run_native_identity` is also shared with `run_case.R:51`. The draft names only `run_case.R:51-52` and `check_record.R:397`.
- **Required fix.** Add this caller. State that shared helpers keep their signature and behaviour. Terminal-only needs, such as reading the failed row by run ID or adding guard coverage for dev files, go in `terminal_release.R` or in new functions.

**5. Minor: how the new pin gets written is ambiguous.**

- **Evidence.** The only existing write path, `--accept` (`terminal_release.R:255-258`), regenerates the whole record. The cut forbids "blanket regeneration".
- **Required fix.** Say how the pin is produced. For example: the repaired `--accept`, which refuses if any independent check fails, is followed by a recorded JSON-path difference against the prior pin, referenced by its Git blob. That difference must stay within the paths measured under Finding 1. Also state that new `sizing/*` keys may be added but no existing diagnostic key may change.

## Verification limits

- I could only read files; I ran nothing:
  - no fixture or probe;
  - no `testthat` run, so the 70/22 expectation counts are unverified;
  - no checker run;
  - no Git commands, so blobs 3e42807c, 76cc90a1 and d2f5c575 and the claim that nothing changed between b425098d and fd2c2398 are unverified.
- From the code alone, I couldn't confirm the current shapes of the diagnostics, valuation and warning output at runtime, or the current `feature_set_hash`, `risk_chain_hash` and `strategy_params_hash` values. This is exactly the gap behind Finding 1.
- I compared the WS54 and H records with the expectation on their identity lines only, not output by output.
- I used the extracted v0.2.2 files and didn't open `v022.zip`.

## Recorder's checks

The maintainer requested Claude CLI for this review. The one independent
verdict covers the Type 1 inputs and ownership check followed by the
Type 2 assessment of grouping, scope, review points and oracle limits.
Claude had file and search tools only. The temporary directory in the
brief is abbreviated here. It contained the uncommitted diff and the three
historical R files extracted from tag `v0.2.2` at `7539be45`.

- The reviewed blobs were `3e42807c` (tickets) and `76cc90a1` (packet
  README) both before and after the review. The tracked package sources,
  metadata and tests agree between `b425098d` and `fd2c2398`.
- In the draft, D denotes `dev/bench/v0_2_2_long_window_regression` and H
  denotes `dev/bench/v0_2_2_release_closeout/evidence/release_gate_terminal_5fb8aad8`.
  I parsed the JSON records and checked all three sections against
  `D/evidence/terminal_release/expected.json` (blob `d2f5c575`). H matched.
  WS54 differs within those sections only at the five snapshot ID fields.
  The historical comparison cannot tell us what the repaired run will
  produce. The possible differences in F1 remain hypotheses.
- The checkout contains one ignored DLL, three object files and two
  coverage data files. Their presence does not establish which binary
  ran. The product guard checks Git status. It cannot establish that the
  loaded native code was compiled from the reviewed commit.
- `D/check_terminal_record.R:12-19` excludes commit and version from its
  comparison. `D/terminal_release.R:255-272` writes the entire expectation
  before checking failures. In addition to the memory caller in F4
  (path at line 9, source at line 14), `D/run_suite.R:32-33` calls the
  shared product guard for both repositories.

No proposed fix, scratch repair or change to a frozen record was made
during this review. Cut 49 remains a draft.
