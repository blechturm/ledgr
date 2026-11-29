PASS
Mode: Type 2 focused re-review of Cut 29, re-review 2; independent fresh session, neither cut author nor author of either earlier review.

Reviewed detached HEAD 6e853d5a3236ba4a2fe0d55f60be23efb248895a against e94ae980af12a7bb4ff76a2dff690bfc1b03e393. N1-N4 are resolved in every named place. No new required or advisory finding. No replacement text is needed. The cut can proceed to maintainer acceptance without a third correction round.

T below means inst/design/ledgr_v0_2_3_spec_packet/tickets.yml. All line references are to 6e853d5a. Quotations are excerpts from passages read in full.

N1: resolved.

- Decision 10, T:5450-5454: "Blocks that need real data, parallel workers or long durable runs move to the review profile with a stated reason." The next sentence retains measurement of the current fast population separately from the full-suite ranking.
- LDG-3296, T:10654: "the first file's blocks are in the fast profile unless decision 10 moves them." That reference now has its routing criterion. The rest of decision 10's timing text is unchanged: three hosted records, comparison before reset, disposition of a miss, fixed headroom, the separate CRAN gate and reporting of relocated work remain required.

N2: resolved.

- LDG-3294, T:10618: "Run 1 runs from a neutral working directory against the installed release head, with one fresh R process per fault and registered execution condition, and is reproducible from its committed driver. Run 2 uses the same process isolation on the candidate build."
- Decision 8, T:5425-5426, and LDG-3298, T:10685, both retain execution "against each selected fault under run 1's execution conditions". The direct run-2 isolation sentence and these references agree. Registered debug, host, publication bound and detector conditions remain at T:5325-5330 and T:10617. There is no implied binding-reset framework or third fault pass.

N3: resolved in all four requested places.

- Decision 8, T:5422-5424: "Before run 2, the unmutated final proposed surviving selection passes, including its exact reference comparisons. Record that clean result with run 2. Run 2 then executes that selection".
- LDG-3298, T:10685: "Before applying faults, the final proposed surviving selection passes clean, including its exact reference comparisons. Run 2 then executes that selection, explicitly excluding every block scheduled for retirement, against each selected fault under run 1's execution conditions."
- Sequencing, T:5516-5518: "pruning the rest, then its clean reference check and run 2 on the final surviving selection, then the deletion of the retired fold-core blocks".
- Workstream 52 close, T:6013: "The final surviving selection passed clean, including its exact reference comparisons, before run 2 ran on it, and every old fold-core block was deleted only after it and the claim proof".

These passages give the same order. The clean requirement covers the proposed surviving selection, not only the first file or the old selection. The result is recorded before mutation. Decision 8 and LDG-3298 still invalidate affected proof when a credited detector or its selection changes (T:5431-5432, T:10686). LDG-3299's final-tree debug-off/debug-on suite, package check and CI acceptance remains at T:10700. The added pre-retirement check does not replace that final check.

N4: resolved.

- Workstream 51 close, T:6006: "the fixture helper applies decision 6 in full, including never-reused paths and cleanup on failure, and LDG-3296's named lifecycle demonstrations and isolated-CRAN run have the expected outcomes".
- LDG-3296, T:10649, still names "a fresh-path tamper, the used-path counterexample, failure cleanup and a tiny two-worker case on Windows", plus execution of the first converted file through the existing isolated CRAN mode. Decision 6's lifecycle rules remain unchanged at T:5382-5411.

The close gate now checks those named outcomes. It no longer demands that every demonstration fail, which would contradict the used-path counterexample in measured input (c), T:5285-5294. It still requires the helper to obey decision 6 in full; the clarification does not waive resource cleanup, path ownership or cache rules.

Whole-cut assessment: no blocking ambiguity or new contradiction found.

The changed clauses restore prerequisites without removing a refusal or making an acceptance item incapable of failing. In particular, a clean-reference mismatch blocks run 2; an unrelated error or unreached fault cannot supply detection credit (T:10618); a retiring block cannot supply run-2 credit (T:10685); and deletion still requires both fault and claim proof (T:10686). The sequencing shorthand is governed by the fuller decision and acceptance text. The restored decision-10 reference resolves, and N4's reference resolves to the concrete demonstrations in LDG-3296. I found no dangling reference introduced by the patch.

Reading the entry, six tickets and three close gates as one implementation brief, the cut still has enforceable checks against the stated suite problems:

- Bloat: decision 11 and LDG-3294 freeze the counting convention and scoped baseline before rewriting (T:5476-5494, T:10619). Maintained helpers, metadata and runner logic count wherever located; executable setup cannot be relabelled fixture data. LDG-3299 requires aggregate shrinkage, the R/ budget and scoped fold-layer shrinkage, or an explicit measured maintainer exception (T:10698).
- Speed: decision 10 and LDG-3299 require the three hosted measurements and comparison with 112 seconds before reset, plus comparable local fast/full clocks and review-profile work (T:5458-5475, T:10699). A green advisory hosted job or moving work to review cannot alone satisfy timing acceptance. An over-target result needs maintainer disposition; the cut does not promise that 112 seconds is achievable.
- Readability and redundant cases: LDG-3295 requires each keep/merge to identify its independent assertion and behavior no other survivor detects; separate registrations do not establish uniqueness (T:10635). Decision 7 and LDG-3296 require first-file acceptance before extension (T:5412-5418, T:10653). Workstream 52 then requires reading every converted topic file, explaining each case and its detector, and removing/merging unexplained cases unless explicitly excepted (T:6013). Copying a short template is insufficient.

The remaining choices, such as the first topic and particular keep/merge decisions, have named owners and acceptance points. They are not unresolved semantic choices handed silently to implementers. No new evidence warrants reopening R1-R8, re-review 1's accepted corrections, or the maintainer's recorded 2026-11-29 decisions.

What I checked: compared e94ae980..6e853d5a, including the tickets.yml changes and the added re-review-1 record; read both earlier reviews, the complete Cut 29 entry, LDG-3294 through LDG-3299, dependencies and workstream 50-52 gates. Traced every N replacement and its retained cross-references, preconditions and downstream acceptance. Checked WS14a's suite/rebuild/form/retirement/order provisions (macro_plan.md:1523-1596), the RFC review/record/escalation rules, tests/README.md and tests/test-gates.yml. Inspected existing profile selection and claims-execution checks in tests/test-control-plane.R, the O6 child-process invocation at o6_driver.R:70-77, and contracts.md's contract-snapshot-identity-and-verification rule group. These checks support the specified boundaries; they do not validate a future implementation.

HEAD is detached at the requested commit. The working tree was clean; git diff --check e94ae980 6e853d5a passed. Git initially refused ownership; subsequent calls set GIT_CONFIG_GLOBAL to the supplied output-side review_gitconfig path and used a command-local safe.directory exception. No Git configuration file was written. No R, suite, fault pass, timing run, package check, private-data run or CI job was executed. No tracked file was edited and no commit or push was made. This review file is the only file written.
