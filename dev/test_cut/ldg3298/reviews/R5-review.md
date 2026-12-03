# R5 review: LDG-3298 bundles F4 and N5 (Type 1)

Verdict: CHANGES_REQUIRED

Worktree `C:/Users/maxth/ledgr-wt/l98-rev` at `3f9082e1`, base `4024bbc0`. Sampled 40 F4 rows and
36 N5 rows: every deviation the reports name, every fast-to-review move, every row whose ledger
profile differs from its work profile, and a scripted old-vs-new comparison of the `expect_*`
calls for every converted, rewritten and merged row in both bundles. Each GONE hit was then read
by hand. All 12 sampled deletes are gone, and no owned old file survives. I timed one file:
`test-promotion-selection-status.R` and `test-promotion-candidate-evidence.R`, run as installed
with debug off.

## Findings

F4-1 (major) `dev/test_cut/ldg3298/ledger/F4.csv:7`; `tests/testthat/test-fold-availability.R:766-926`; `tests/claims.yml` (LCL-1218).
The disposition says to merge `test-availability-economics.R:584` ("valuation exhaustion commits an incomplete direct-run prefix") into LTB-0064. The ledger records it as `merged`. None of its distinguishing assertions is in LTB-0064: `affected_exposure == 200`, basis `last_accepted_close_gross`, 3 equity rows, the `last_fully_valued`/`last_executed` literals, and the stop row's qty 2 / price 100. `grep last_accepted_close_gross` finds nothing in F4's files. The ledger's `assertion` cell describes LTB-0064's own checks, and the row credits `affected_contribution_dropped` and `stop_affected_unspecified` to LTB-0064, which detects neither (the preview credits LTB-0756/LTB-1241). LCL-1218's scope still names the dropped case.
Consequence: this is a silent deviation, and a claim scope now promises a case that no assertion in it detects. The row's fold_retire fate allowed removal, so this may not lose coverage, but the record is false.
Fix: either add the 584 case to LTB-0064 as written, or record the row as `retired` (replaced_by LTB-0756) and remove the clause from LCL-1218's scope.

F4-2 (minor) `test-fold-availability.R:1494-1540` (LTB-1237), `test-fold-corporate-actions.R:964` (LTB-0217), `test-fold-availability.R:1915` (LTB-1246).
Three fast `keep` retains became review because a heavier merge source was folded into them: parity:435 (0.04 s), cash:170 (0.18 s) and provider-witnesses:1/117. The report covers this only with "eleven previously fast rows moved into review blocks with several durable runs". LTB-1237 runs a single durable run, so the stated reason does not hold for it. The pure validator and planner arms could stay fast.
Consequence: fast-promised claims lose their fast detector (see the table).
Fix: keep the pure arms fast, with the merged run arm as its own review block or claim, or name each move and its reason for the maintainer.

F4-3 (minor) `test-fold-corporate-actions.R:1654-1746` (LTB-0034).
Absorbing LCL-0491 dropped the MODELED headline in live and reopened `print()`/`summary()` output. All four headlines are now checked only through the internal `ledgr_corporate_action_headline()`. LCL-0491's oracle class named "MODELED live and reopened output". The report does not name this.
Consequence: a print path that stopped using the headline function for MODELED runs would pass.
Fix: keep one MODELED live+reopen print literal, or name the narrowing.

F4-4 (minor) `test-fold-availability.R:416`, `:477`.
`availability_v201_membership_fixture` and `pit_consistency_stored` are defined and never called in this file. They are dead helpers.
Fix: delete them.

F4-5 (minor) `test-fold-corporate-actions.R:418,633-681,2005-2042`; `test-fold-availability.R:360-435`.
New helper names and literal run IDs carry ticket, workstream and version words: `ldg3091_two_pending_fixture`, `ws45_*`, `ledgr_ws59_*`, the new `availability_v201_*` definitions, and run IDs `"ws59-default-calendar"` and `"ws59-default-sweep"`.
Fix: rename them after their input.

F4-6 (minor) `test-fold-corporate-actions.R:1-31`, `test-fold-availability.R:1-30`.
F4 replaced the corporate-actions "Not tested here" list, which named real neighbours: fact sealing in the snapshot topics, and the walk-forward orchestration. The replacement is the same three-pointer sentence used in the availability file (entry, accounting, finalisation). The fact-sealing neighbour is gone, and "execution admission" is not a neighbour of this topic. F4 also deleted the input-shape comment for `ca_day` (the pin's calendar).
Fix: write a true per-file list, and restore the input-shape comment.

F4-7 (minor) `test-fold-availability.R:1288-1393` (LTB-1233).
The rewrite stripped every reason comment from the frozen-baseline normalisations: schema 118 vs 126, tier_1 vs tier_2, identity rule 6, the price-basis and engine-mode removals. A reader now sees unexplained literal drifts. The rule removes history words, not reasons. The merge of fold-witnesses:27 also dropped its comparator self-check (the perturbed summary must raise "frozen witness mismatch"), and the report does not name this.
Fix: restore one reason line per normalisation without ticket words, and keep the perturbed-summary check.

F4-8 (minor) `dev/test_cut/ldg3298/ledger/F4.csv:49,60,62`; `tests/claims.yml` (LCL-1245, LCL-1259, LCL-1258, LCL-1218).
The claim records have four defects:
- LCL-0064 is ended twice, as `absorbed>LCL-1218` and as `absorbed>LCL-0063`.
- LCL-0019 is still declared by LTB-0023 (`test-fold-accounting.R:346`, F2), so its end should be `kept`. LCL-1245 also copies LCL-0019's whole scope, including "Resume".
- New scopes concatenate titles and old scopes instead of one sentence. LCL-1259 repeats "a held refused dividend is counted and reads unsupported" twice and carries "(LFB-014)" and "(LDG-3091)".

Fix: correct the end states, and write each scope as one sentence without ticket words.

F4-9 (note) `test-corporate-action-composition.R:104` (LTB-0068).
The stopped row is named in the report. Its three empty-report cases now also live in LTB-0052, so they are duplicated until the maintainer rules. The file is unconverted, which is an option-A exception awaiting decision.

F4-10 (note) `test-availability-validators.R:244-262,264-316` (LTB-1202, LTB-1204).
These keeps changed their oracles: a regexp plus class assertion, and class-only assertions, became full recorded messages. The report names this. It strengthens the checks but falls outside the allowed list of conversion changes, so it is for the maintainer to accept.

N5-1 (minor) `test-promotion-selection-status.R:674-822` (LTB-0180); `dev/test_cut/ldg3298/ledger/N5.csv:21`.
The disposition says `keep` (fast, 0.41 s, sole witness). N5 moved the block to review after merging LTB-0406 into it, and it now takes 3.9 s. LCL-0180 (promised fast) is absorbed into the review claim LCL-1819. The report counts this among the "eight moves" without saying it was a keep. The ledger note copies "Fast, 0.38 s ... Sole witness", which contradicts the action.
Consequence: the fast lane loses its only witness of the plan's assumption defaults, and the narrowing is not named.
Fix: keep the plan-assumptions arm fast, or name the move and the narrowing for the maintainer.

N5-2 (minor) `test-promotion-selection-status.R:676-677`; `tests/claims.yml` LCL-1819.
LCL-1819 covers the plan, experiment, print and summary disclosure of the valuation horizon and history policy. That is `contracts.md#contract-availability-disclosure` (contracts.md:1292, rules at 1311-1340), not `contract-promotion-selection-status`, which covers selection counts and eligibility. The file header does not list the availability anchor. Separately, LTB-1852 (`ledgr_temp_store`) is anchored to selection status, but contracts.md never names `ledgr_temp_store`.
Fix: declare `contract-availability-disclosure`, add it to the header, and find a real anchor for LTB-1852 or report that none exists.

N5-3 (minor) `test-execution-walk-forward-folds.R:1003-1046` (LTB-1876).
For orchestrator:507, the disposition says to "add the raw-row checks there". N5 instead asserts PARTIAL, fold status and score windows through `ledgr_walk_forward_open()` readers. The raw `walk_forward_sessions.meta_json` and `walk_forward_folds`/`walk_forward_scores` row checks were not added. The report does not name this.
Consequence: a reader that derives PARTIAL or masks stored rows would pass.
Fix: add the raw-row queries, or name the deviation.

N5-4 (minor) `test-result-fills-and-sweep-restoration.R:1402-1432` (LTB-1849), `:520-526` (LTB-1833).
Merges changed inputs without a stated reason:
- The kept target LTB-1849 gained a `fail` branch in its strategy and a `failed` candidate in its grid to absorb parity:249.
- The roundtrip:214 case now sets `sweep_schema_version = 2` instead of 1 before dropping the risk columns.

Both still pass, but neither change is named.
Fix: state the reasons in the ledger, or keep the source cases in their own `local()` inputs.

N5-5 (minor) slop in N5's files:
- An orphaned, half-edited comment ("Direct-fold fixtures take their runtime projection from production on a sealed snapshot ...") is pasted into `test-execution-event-staging.R:74`, `test-promotion-candidate-evidence.R:187`, `test-promotion-commit.R:26` and `test-promotion-selection-status.R:183`. The helper it described is gone.
- A dangling `# vacuous for the compiled kernel (both runs use the R lot kernel).` sits at `test-result-fills-and-sweep-restoration.R:1105`, after the compiled arm was dropped.
- Misindented merge residue at `test-promotion-selection-status.R:1023-1028`.
- `ws42_*` helper names at `test-promotion-selection-status.R:718,813`.

Fix: delete or rewrite these.

N5-6 (minor; F4 also) generic profile comments.
Every review or heavy block carries one of three fixed lines, whatever it actually runs:
- "Several durable runs or worker dispatch require review." (N5, 28 times)
- "Durable execution matrix belongs to the heavy protocol." (N5, 23 times)
- "Several durable runs or a retained review witness." (F4, 40 times)

Many of these blocks run one durable run. The oracle-kind lines in all seven N5 headers are also one boilerplate text.
Fix: give each moved block its actual reason, and drop the comment on blocks that did not move.

N5-7 (note) fast lane.
N5's fast time rose from 2.7 s to 6.35/7.34 s against a 3 s budget, and the report names this. LTB-1861 alone takes 1.64 s locally because the heavy forbidden-calls case (`test-sweep.R:937`) was merged into this fast target. The maintainer decides.

N5-8 (note) LTB-0025 and LTB-0180 keep their IDs but declare new claims (LCL-1824, LCL-1819) and record their registered claims (LCL-0021, LCL-0180) as `absorbed`. The brief says a block with registered claims declares the claim it covers. Here the claim's profile could have been corrected instead.

Fault preview: the F4 and N5 detections fit the declared assertions in the blocks I sampled. N5 names `reused_lookup` as a local miss. I found no other fault that an old block detected and the bundle no longer detects.

## Narrowing table

| Claim | Clause lost | Block | Named in report |
| --- | --- | --- | --- |
| LCL-0217 | fast promise (planner + composition binding now review only) | LTB-0217 | partly (generic "eleven rows") |
| LCL-0225 | fast promise | LTB-0451 (from LTB-0227) | partly |
| LCL-0226 | fast promise | LTB-0451 / LTB-0452 (from LTB-0227/0228) | partly |
| LCL-0228 | fast promise | LTB-0552 (from LTB-0230) | partly |
| LCL-0444 | fast promise | LTB-0482 (from LTB-0454) | partly |
| LCL-0441, LCL-0442 | fast promise (disposition "review") | LTB-0451 / LTB-0452 | yes (disposition) |
| LCL-0491 | MODELED headline in live and reopened print/summary output | LTB-0034 (from LTB-0500) | no |
| LCL-0067 | query/decode-once (held, original block retained) | LTB-0068 | yes |
| LCL-0180 | fast promise (sole fast witness) | LTB-0180 | no |
| LCL-0485 | normalise-once counters (held, retained) | LTB-0494 | yes |
| (no claim) econ:584 case | affected exposure/basis/last-executed literals (fold_retire; recorded as merged) | LTB-0064 | no |
| (no claim) orchestrator:507 | raw stored-row PARTIAL/fold/score checks (reader checks instead) | LTB-1876 | no |
