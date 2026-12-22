# Cut 52 focused re-review, round 2 (revision 2)

Role: record, independent ticket-cut review for v0.3.0.
Status: accepted 2026-12-22
Authority: review record accepted with the Codex-drafted
[brief and response together](../rfc_cycle.md#briefs). [Cut 52](tickets.yml)
records the disposition and implementation authority.
Mode: Type 1
Reviewer: Claude CLI 2.1.346, Claude Opus 5.5, fresh read-only session.
Date: 2026-12-22.
Verdict: CHANGES_REQUIRED

## Brief supplied to the reviewer

Mode: Focused Type 2 for the escalated locale question first, then independent ticket-cut re-review (Type 1 coverage and inputs, Type 2 for revised choices). Brief drafted by Codex at the maintainer's request for fresh Claude CLI review and iteration.

Review Cut 52 revision 2 in inst/design/ledgr_v0_2_3_spec_packet/tickets.yml SHA-256 618757c3 (lines 10966-11264, 12700-12742 and 23760-end), sibling cut_review_52.md (4c85d246), on release/v0.3.0 at 19c05266. Read AGENTS.md, inst/design/rfc_cycle.md, accepted inst/design/rfc/rfc_strategy_helper_bundles_v0_2_3_synthesis_v2.md, relevant decisions, contracts, macro plan, benchmark manual, current code and tests. Independently check the inputs and reasons.
First decide whether F12 is addressed within the accepted design or requires a new decision. Then check F1-F13 including any alternative dispositions against the actual rules. Is this draft ready to submit for maintainer acceptance, or is a correction still needed? Respect the Type 1 NEEDS_TYPE_2 stop rule. Challenge proposed M1 on its merits under the maintainer's no speed regressions requirement. The maintainer owns adoption of the proposed gate and acceptance of all briefs and cut.
Use read-only file and search tools inside this repository only. No shell, edits, delegation, implementation, commit or push. Return a concise Markdown review with a single verdict on draft readiness, findings by mode and severity with file:line evidence, and verification limits. Do not write a file.

## Independent review

# Cut 52 revision 2 re-review: focused Type 2 on F12, then Type 1 and Type 2 on the revised choices

## Verdict: not ready. One more correction round is needed before maintainer acceptance.

- **F12 does not need a new maintainer decision.** It falls under the accepted S5, S6 and S11 rules. However, the drafted mechanism only works for the one behaviour seen on one platform.
- **M1 should be revised, or the maintainer should adopt it knowing the consequences.** As written, a candidate that is no slower than the base will probably still fail some cell. Its within-limit block clause also has no evidence that could ever close a cell.
- **Everything else is resolved.** F3–F11 and F13 hold against the actual rules.
- **No `NEEDS_TYPE_2` items remain.** The open design points (F12 and M1) fall inside this brief's Type 2 scope.
- **This would be correction round 2.** If another round is needed after that, it stops for the maintainer.

## Focused Type 2: F12 (locale)

**Decision: F12 can be settled within the accepted design.**
- **Why it fits:**
  - S5 says "keep the current deparse as the only text form", requires an exact round trip and refuses otherwise (synthesis:143-147).
  - S6 requires one digest per effective strategy.
  - S11 says re-admission "must preserve … digest" and to "refuse inconsistent recovery evidence" (synthesis:233).
  - AGENTS.md:49 says divergence fails closed.
  - Disclosing locale alongside R version follows the §6 precedent (synthesis:460).
- **The refusal fixes a defect; it is not a waiver.** Today's trusted read parses without `encoding=` (`R/strategy-extract.R:239`). By the draft's own check (`tickets.yml:11026-11029`), that can silently return a function with different literals in a non-UTF-8 session.
- **"No locale key or alternate text form" is the right line.**

**F12-1 [Medium, Type 2] The draft's rule only catches a lossy round trip.**
- **The draft's rule:** refuse a lossy round trip at admission, or a trusted rebuild that cannot reproduce the stored text (`tickets.yml:11034-11037`).
- **Why that is not enough** (inference, not run):
  - The evidence covers one platform, with the locale switched inside one session.
  - On a platform whose non-UTF-8 deparse writes `\u00e9`-style escapes, the text parses back to the same function exactly.
  - Admission would then pass and store a second text form, and so a second digest, for the same function. That contradicts the draft's own "no alternate text form" and S11.
  - A UTF-8 session's trusted read of that run would then always refuse, with a "use a UTF-8 session" remedy that cannot help, because the user is already in one.
- **Correction:**
  - The canonical text is the deparse produced in a UTF-8 session.
  - At admission, and at every point where stored text is rebuilt into a closure, a session whose native encoding is not UTF-8 refuses any function with non-ASCII content. This covers string constants, symbols, formals and defaults, in the inner function, helpers and the composed result. Detect it from the parsed object, not from the deparsed text, and give the UTF-8 remedy.
  - ASCII strategies are admitted in every locale and get identical digests.
  - This rule does not depend on how a platform escapes, and it needs no locale key.
- **Evidence:** make the fresh-session recheck in both directions an acceptance item in LDG-3375. Run it on Windows and on Linux C/POSIX under WSL (LDG-3385 already runs WSL), including the escaped-form direction.

**F12-2 [Low, Type 1] The trusted-read refusal has no named condition class.**
- `ledgr_strategy_hash_mismatch` means inconsistent evidence (`tickets.yml:11097`), and this is not that.
- Name the class in `defaults`.

**F12-3 [Low, Type 1] Feature and indicator fingerprints use the same deparse.**
- `ledgr_static_function_signature` uses `ledgr_deparse_one` (`R/determinism.R:52-61`), so they have the same locale sensitivity.
- Record this in LDG-3383's interaction note (`tickets.yml:24112-24113`) without widening scope.

## Type 2: challenge to the proposed M1

**What holds:**
- One protocol per cut is the actual rule (AGENTS.md:116), so rejecting the round-1 F3 split is correct.
- Choosing the comparator by the commit stamp follows `cut28-switch-1/workloads.R:125`.
- The 1.02 cap follows cut17.
- The A/A replay reproduces the historical swap intervals (`tickets.yml:11121-11130`).

**M1-a [High] An equal-speed candidate will probably fail somewhere.**
- **The rule:** each cell's limit is the 97.5th percentile of its A/A swaps (`:11153-11158`), so an untouched cell fails 2.5% of the time.
- **Across the cut:**
  - `timing_cells` (`:11177-11194`) implies about 23 cells at the 90 close. Assuming independence, the chance of at least one false failure there is about 1 − 0.975²³ ≈ 44%.
  - The subset gates at 86–89 add to that, so at least one false failure across the cut is the expected case.
- **What a failure triggers:** a valid failure needs "a correction and a new identified candidate", with no retry (`:11168-11171`). A further attempt then needs the maintainer's disposition (`benchmark_methodology.qmd:341-345`). Noise therefore becomes a routine maintainer escalation.
- **Limits are frozen from one A/A day.** A noisier gate day raises the failure rate further.
- **Correction (recommended):**
  - Set each cell's frozen limit at the (1 − 0.05/k) quantile of its 4,096 swaps, where k is the number of cells gated in that record. For k = 23 that is about the 99.8th percentile, which 4,096 swaps can resolve.
  - Keep the 1.02 cap.
  - Rely on profiles and call counts to detect small added work, not wall time.
- **Alternative:** keep 97.5% and state the expected false-failure rate and how it will be handled in the cut text, so the maintainer adopts it knowingly.

**M1-b [High] The within-limit block clause has no evidence that can close a cell.**
- **The rule:** "Investigate every ratio above 1.000 … unexplained discrepancy … blocks close even within the limit" (`:11159-11162`).
- **How often it fires:** identical builds exceeded 1.000 in 3 of 6 and 5 of 16 cells (`:11126-11127`). Each gate will therefore investigate about a third to a half of all cells.
- **Why it cannot close:** the cut bans retries and claims of equivalence from noise. For an untouched cell at 1.004, no available evidence can close it.
- **Correction:** pre-register what closes an investigated cell:
  - per-function profile samples (manual, "Attributing A Change With Profile Samples") and call counts on that cell's path show no added candidate work; or
  - the added work is offset on the same path, with sample evidence.

  Otherwise the cell is unresolved and blocks. "Reproducible" then means shown by that evidence, not by reruns. The same fix covers "confirmed regressions" in the resource gate (`:11218-11219`).

**M1-c [Medium] Paying for new checks on the setup paths is the right call, but feasibility is unproven.**
- **Why I accept it:** gating preflight, construction, trust and save at ≤ 1.000, with offsetting improvements on the same path (`:11132-11137`), is a faithful reading of "no speed regressions".
- **The risk:** feasibility is first tested at the 86 close, after the whole switch.
  - On trusted recovery, some offset comes for free: S3 binds from the recorded provider map, which removes the `findGlobals` plus search loop at `R/strategy-extract.R:273-278`.
  - On preflight, no offset has been identified.
- **Correction:**
  - In WS85, measure descriptively the per-call cost the prepared components add on the preflight, construction and trusted-recovery paths.
  - Name the offsetting change, or escalate at the 85 close.
  - Reword "No optimization outside the cut" to: "offsetting changes stay on the affected path, within this cut's oracles and the seven shapes."

**M1-d [Low] The swap script needs a named, frozen home.**
- It cannot live in the four-file protocol folder (`benchmark_methodology.qmd:259`), and the shared checker only enforces 1.02.
- Name its path, as Cut 24 did with `dev/bench/v0_2_3_cut24_feature/exchange.R`. Freeze it before the A/A record and keep its verdict file with each gate attempt.

**M1-e [Low] The composed candidate branch is frozen before its API exists.**
- That branch is frozen at 85, but the helpers interface it calls arrives only at 89 (`:11197-11202`).
- Restrict it to accepted spellings: `helpers =`, `composed_helpers` and `strategy_identity`.
- State in advance that if the branch cannot run, that is a maintainer disposition, not a protocol edit.

## Type 1 and Type 2: F1–F13 dispositions

| F | Status | Evidence |
| --- | --- | --- |
| 1–2 | Correction needed (M1-a to M1-c) | `tickets.yml:11131-11164` |
| 3 | Different disposition from round 1, and correct: round 1's split would breach AGENTS.md:116 | `:11195-11206` |
| 4 | Fixed: base arm runs the same S10 body as an ordinary function; frozen and checked in 85 | `:11186-11189` |
| 5 | Fixed: H1 elapsed time reported, not gated (depends on M1-b for "confirmed") | `:11216-11220` |
| 6 | Fixed: 792 more expectations recorded (not verified by me). The remaining reference at `test-persistence-run-lifecycle.R:36` is a before/after stability check, not a pin | `:11016-11020` |
| 7 | Fixed. "Validate the stop even for zero rows" correctly reorders `R/derived-state.R:48-52`. The empty-DONE refusal matches `R/run-finalize.R:94-98` | `:24045-24052` |
| 8 | Fixed: teaching remedies moved into LDG-3377 | `:23933-23938` |
| 9 | Fixed, and stricter than proposed: only the maintainer can defer helpers | `:11076-11081` |
| 10a–e | Fixed | `:23954`, `:23918-23919`, `:23917-23918`, `:23883-23897`, `:23888` |
| 10f | Fixed, with one note (below) | `:11082-11099` |
| 11 | Fixed: admission once, version checks per entry and per worker | `:23924-23931` |
| 12 | Correction needed (F12-1, F12-2) | `:11021-11038`, `:23835-23837` |
| 13 | Different disposition from round 1, and correct: `tests/README.md:55-61` forbids closure-source hashes and body inspection | `:23870-23874` |

**Smaller findings:**

**T1 [Low, Type 2] Reusing `ledgr_invalid_strategy_helper` mixes two meanings.**
- The class already means bad input to ledgr's built-in helpers (`R/strategy-helpers.R:3-30`; `R/condition-reference.R:859`).
- Using it for malformed user declarations gives it a second meaning. Either use `ledgr_invalid_args`, or record the reason and document both meanings.

**T2 [Low, Type 1] The new version constants must match the fingerprint pattern.**
- They need to match `^ledgr_[a-z_]+_(schema|rule)_version$` (`contracts.md:3942-3944`) to count as store-format bindings under S17 (synthesis:312).
- State this in `identity` (`tickets.yml:11105-11106`).

## Verification limits

- I worked read-only, with no shell. I did not compute the SHA-256 values 618757c3 or 4c85d246, and I ran no test, probe, checker or harness. The 792-expectation run, the locale check and the A/A replays are unverified by me.
- The `\u`-escape behaviour behind F12-1 is an inference about R that I have not run. The recheck I recommend is what would settle it.
- The false-failure arithmetic assumes independent, symmetric noise per cell. The cell count (about 23) is my reading of the `timing_cells` prose, because no `matrix.csv` exists yet.
- I read only the relevant parts of the synthesis, contracts, code and tests.
