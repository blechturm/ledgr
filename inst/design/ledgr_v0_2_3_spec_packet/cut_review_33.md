# Cut 33 independent cut review (Type 1)

**Reviewer:** Claude Opus, fresh read-only CLI session, 2026-12-07.
**Reviewed tickets.yml SHA-256 (checked by Codex):** `484eb5b55d130f2cd68663318bfa592890786e9d4137a5512d028390743b9e54`.

**Verdict: PASS_AFTER_PATCHES.** No design concern, so nothing is NEEDS_TYPE_2.

The exact patches below are enough without a further confirmation, provided they go in word for word. If Codex rewords F1, F2 or F3, those three need a focused confirmation.

**What I couldn't check:**
- I have no hashing or shell tool, so I couldn't confirm `tickets.yml` against `484EB5B5…9E54`. I reviewed the working tree as it is now.
- I made no edits, ran nothing and read nothing on E: or other private inputs. The research scratch folders outside the five allowed ones were blocked to me.

## Your direct questions

- **Faithful carry of the amendment:** yes, overall. Cut 33's opening, decisions and out-of-scope list match amendment §§1–5. So do macro WS14 items 1–2 and revision 26. The WS13 owner of the engine-dependency reassessment is recorded.
- **Rule 4 stays shipped:** stated in the authority and decisions text. The gap is the failure path: nothing says what happens to the code if a binding gate misses (F1).
- **No proof or thread-policy changes:** the scope says "no change to execution values or to thread policy" and keeps the proof. The real risk is that the one- and four-thread measurements have no mechanism. That gap invites a product setting being added just to benchmark (F3).
- **Installed rule 4 is the baseline:** yes. Acceptance 4 names installed `71d2684c` with matched settings. The scratch figures (10.16 s cold open; 10.59 s vs 6.94 s) are labelled as not adoption results.
- **One-thread loss:** routed correctly. It goes back to the maintainer even within noise, waits for their disposition and blocks downstream work. The prototype's 12.24 s vs 7.41 s is labelled as not a comparison against installed rule 4.
- **Metadata change:** narrow, no identity change, and measured against the build with only LDG-3328 applied. It needs patches on the shared helper's reach, the refusal order, and preregistering what counts as material (F8).

## Findings

**F1 — Nobody owns admitting the rule-5 intermediate, and a failed gate has no stated outcome.** Location: Cut 33 `sequencing` (tickets.yml:6025-6033); LDG-3328 acceptance 5 (:12394).
- Reason: "admitting the intermediate" and "exact admitted rule-5 intermediate" are not defined anywhere in the design docs.
- The only review comes after LDG-3329 and the reprofile. If it changes rule-5 code, LDG-3329's paired comparison and the reprofile go stale.
- Patch — in `sequencing`, replace "LDG-3328 first, then LDG-3329 against the exact admitted rule-5 intermediate. No downstream work if LDG-3328 awaits a gate disposition." with:
  > LDG-3328 first. The maintainer admits the rule-5 intermediate by recording its exact commit after every LDG-3328 binding gate passes, or after an explicit disposition of a reported one-thread loss; LDG-3329 starts from that commit. No downstream work while LDG-3328 awaits a gate disposition. A missed, tied or inconclusive binding gate leaves rule 4 shipped on release/v0.2.3: the candidate is not merged and the result returns to the maintainer. If the close review changes rule-5 product code, rerun LDG-3329's paired comparison and the final reprofile on the corrected build.
- In LDG-3328 acceptance 5, replace "before admitting the intermediate." with "before the maintainer admits the intermediate (Cut 33 sequencing)."

**F2 — The shared harness doesn't compute the binding statistics.** Location: LDG-3328 acceptance 3–4 (:12359-12384).
- Reason: the shared checker gates on candidate median ÷ base median (benchmark_methodology.qmd:341-346). In A/A mode it only reports ratios (:347-351).
- §4.4 binds absolute paired differences in milliseconds: A/A noise ≤5 ms, slowdown ≤10 ms, and a saving greater than the A/A noise. So who computes the verdict is unowned.
- A changed protocol must be a new folder (:265-267), and AGENTS.md allows one folder per cut. So LDG-3329's later paired cells have to be registered up front.
- The manual's short-cell rule (:312-315) lengthens cells by repeating inside one process. That would warm the engine check and the DuckDB instance on the tiny cold cells.
- §4.4 also requires the Sharadar pair count to be preregistered, and the ticket omits it.
- Patch — in acceptance 3, after "never a fork of the harness." insert:
  > Register in that one protocol, before its first record, every Cut 33 paired cell: LDG-3328's tiny, Sharadar and one/four-thread cells and LDG-3329's warm comparison; time subsets with --cells. The shared checker's median-ratio verdict establishes record validity only. Compute the Section 4.4 statistics (A/A median absolute paired difference, paired median slowdown or saving in ms, paired peak memory) from a checker-valid record with one script committed under the cut's dev/bench folder before the first slot and named in protocol.md. Preregister the Sharadar pair count. Each tiny cell times exactly one cold open per fresh process; do not lengthen it by in-process repetition.

**F3 — No harness-only way to run at one or four threads.** Location: acceptance 4, "Measure both installed arms at one and four threads by harness only."
- Reason: ledgr exposes no DuckDB setting. The only option hooks are `getOption()` for print and walk-forward interrupt (`R/result-table.R:16`, `R/walk-forward.R:196`). A pre-opened instance would only be joined through `ledgr_join_open_duckdb` (`R/public-api.R:64-83`), which changes the open path.
- This is where a thread-policy change could sneak in.
- Patch — replace that sentence with:
  > Measure both installed arms at one and four threads through one documented harness mechanism applied identically to both arms, never a ledgr argument, option, environment variable or code path. Every slot records the effective DuckDB threads value read from the instance it timed; default-thread arms record the observed value without setting it. Disclose any open-path difference the mechanism introduces. If no harness-only mechanism reaches the installed public open, report that to the maintainer instead of adding a product setting.

**F4 — The peak-RSS gate has no named sampler, and the manual contradicts it.** Location: acceptance 3, "the existing OS peak sampler"; manual :352-353.
- Reason: the manual says "The harness has no memory sampler. Peak-memory gates wait for the peer suite's sampler."
- The repo has several samplers that measure differently. For example, `dev/bench/peer_benchmark/run_record.ps1` polls the working set. The prototypes read the OS peak working set before disconnect, and their peak sampler lives outside the repo.
- Patch — replace "the existing OS peak sampler for paired memory" with:
  > for paired memory one named OS per-process peak (Windows peak working set read in the measured process before disconnect, as in the prototype records), applied identically to both arms and named in protocol.md
- Then extend the reconciliation clause: "…with current plain-suite authority, and its Memory rule so that the binding peak-RSS gate has a named sampler,".

**F5 — Nothing runs the DuckDB-floor byte pins.** Location: acceptance 1 (:12337-12346).
- Reason: CI's "floor" job is the R floor (R-CMD-check.yaml:89-99). The minimal job installs current versions (:250-286). No job installs `duckdb 2.0.0`.
- Patch — replace "on Windows and Ubuntu, with floor and current DuckDB," with:
  > on Windows and Ubuntu, with floor (2.0.0) and current DuckDB: CI's Windows and Ubuntu release jobs run the literal pins at current DuckDB through the ordinary suite; record the same pin tests run locally on Windows and Ubuntu against a library holding duckdb 2.0.0 (as in the M4 floor closeout), with versions; no CI or dependency change.

**F6 — The ticket misses one contract group and the route rows it lists elsewhere.** Location: acceptance 5, "update identity, persistence and snapshot validation wording".
- Reason: contracts.md:3652-3655 still binds rule-4 conformance roots. It also says "the registered one-thread local benchmark host owns the absolute cost and growth gates", which the amendment's map supersedes.
- The bridge (decisions.md:26) and the pipeline row (rfc/README.md:35-42) would stay "pending".
- Patch — replace that clause with:
  > update #contract-snapshot-identity-and-verification, #contract-snapshot-off-session-bars, #contract-snapshot-bar-validation, #contract-persistence-current-format and #contract-verification-terminal-and-snapshot-gates (rule-5 pins on both CI platforms; the one-thread absolute cost clause gives way to the Section 4.3-4.4 installed gates) without claiming economics changed; move the decisions-bridge and RFC-pipeline rows from pending to implemented at cut close.

**F7 — The ordering and thread witnesses aren't shown to fail when broken.** Location: acceptance 2 (:12347-12358).
- Reason: parent gate 2 is retained, and in rule 4 it included "disabling the order assertion is caught". The tests that check rule 5 produces canonical roots under hostile settings, and that settings stay unchanged, only test the passing case.
- Patch — append:
  > Each new witness is failure-sensitive: in a scratch copy, removing an explicit ASC, the bytewise BLOB key comparison or the encoder-boundary key check makes a pinned test fail, and a planted SET threads on the hash path trips the sibling/run-store settings witness.

**F8 — LDG-3329 reaches beyond feature preparation, and its checks and keep rule are underspecified.** Location: LDG-3329 (:12403-12437).
- `ledgr_precompute_snapshot_meta()` is shared by the committed run (`R/backtest.R:193`), sweep (`R/sweep.R:223`, `:1158`), history (`R/history-prepare.R:115`), walk-forward and walk-forward inspection. It is not only feature preparation.
- `ledgr_snapshot_info()` runs `ledgr_store_assert_current()` first (`R/snapshots-info.R:71`). It also tolerates a malformed `meta_json` (`:157-166`), which today ends in the `ledgr_invalid_snapshot` start/end refusal.
- "Material" has no preregistered bound. The reprofile is tied to whether the metadata change is kept.
- Patch — in the scope, after "used in the same operation." insert:
  > The helper is shared by run, sweep, walk-forward, walk-forward inspection, history and feature preparation; the change stays in the helper and its validator, and every caller inherits it.
- Acceptance 1, after "where the current path reaches them." insert:
  > The checked read keeps ledgr_store_assert_current() before any snapshot row read, the not-found refusal, status before hash and dates, and malformed or missing seal meta_json still ends in today's ledgr_invalid_snapshot start/end refusal, not a parse error.
- Acceptance 2, replace "Keep the change only for a reproducible material saving on the intended warm path without regression in the other family;" with:
  > Preregister in the Cut 33 protocol, before the first LDG-3329 slot, the warm cells (at least a warm Sharadar single run and sweep and their dense counterparts, proof already verified) and the materiality bound. Keep the change only for a paired saving at or beyond that bound without regression beyond A/A noise in the other family;
- Acceptance 3, replace "Run the final separate Sharadar and dense reprofile" with:
  > Whether or not the metadata change is kept, run the final separate Sharadar and dense reprofile on the build the maintainer admits after LDG-3329's disposition,

## Nonblocking notes

1. LDG-3329 is sized `S` but carries the whole two-family reprofile, the suite and the package check. Consider `M`. The amendment assigns the reprofile there, so I didn't propose moving it.
2. Acceptance 3 should say "endpoint growth exponent", as the parent gate does. A sort that grows as n·log n already has an endpoint exponent of about 1.07 over 0.5M–5M rows, so 1.10 has little headroom. A miss returns to the maintainer, as the ticket already says.
3. The confirmation's observation still applies. If a table keyed on more than one column (families, membership sets, sessions) can exceed 400k rows, include one in the test at the batch boundary.
4. The four-thread result is reported, not gated. That matches the amendment. It's worth saying so explicitly in protocol.md.
5. Rule-4 literal pins should be removed only as independently written rule-5 pins replace them (AGENTS.md test rule). The scope's "pins together" implies this but doesn't say it.
6. Committed timing records must hold no private paths or vendor rows in `args` or work strings, because Sharadar cells read private stores.
7. The packet README calls the second item "feature-preparation metadata". After F8 it is the shared snapshot-metadata helper. Cosmetic.
