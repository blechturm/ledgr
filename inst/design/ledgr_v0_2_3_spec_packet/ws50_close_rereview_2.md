Verdict: CHANGES_REQUIRED
Mode: Type 1 focused close re-review of workstream 50 (Cut 29), re-review 2.
Reviewed: 73be706d..67827bef; HEAD 67827befc383f44e36b3c1297369d14a27a473c6.

Two blockers remain: the supplemental driver handoff and condition identity in the record tools. The measured corrected totals are consistent. This is the last review round; further correction goes to the maintainer. No settled disposition or earlier design conclusion is reopened.

Paths below are relative to C:/Users/maxth/ledgr-wt/cut29-review. Script names mean dev/test_cut/; README.md and counts_corrected.csv mean dev/test_cut/evidence/ldg3294/. tickets.yml is in inst/design/ledgr_v0_2_3_spec_packet/.

R1: NOT RESOLVED in full. run1_driver.sh:2-3 and run1b_driver.sh:2-4 now say "HISTORICAL" and point to run_driver.sh. That distinction is clear. The new driver reads jobs_clean.txt, runs check_clean.R, then reads jobs_faults.txt, with set -e and explicit gate/summary refusal (run_driver.sh:11-21). This implements the ordinary clean-before-mutation ordering described at README.md:263-267 and tickets.yml:10629. But its supplemental procedure contradicts its header; see B1. The README provides no working replacement supplemental recipe.

R2: NOT RESOLVED in full. The two originally demonstrated omissions now refuse: combine.R:18-21 compares raw row counts with metadata; summary.R:48 checks the clean count, :53-56 checks selected-file coverage, and :72 includes the fault row count in harness classification. The supplied short-clean and missing-supplemental-raw cases both pass their refusal demonstrations. These support the narrower statements at README.md:272-277. However, re-review 1 explicitly required reconciliation of "condition identity before combining or attributing". Neither tool implements that part; B2 demonstrates false detector attribution. tickets.yml:10629's general fail-closed qualification remains incomplete.

R3: RESOLVED for the required claim-decision refusal. claims_disposition.R:8 rejects "duplicate block ids in the table"; :9 permits only "keep", "review", "merge", "delete"; :10 refuses "undecided or unknown decisions" before classification or output. The missing-detector and unresolved-merge refusals remain at :18-19. The supplied conflict and dangling-merge cases both refuse. README.md:278-280 now names "an undecided or unknown decision", and tickets.yml:10629 says "claims_disposition.R refuses undecided rows"; those statements match this correction.

R4: RESOLVED. clean_exclusions.csv:4-5 and :7-8 explicitly enumerate bounds 1 and 8 for LTB-0280 and D2; debug "*" retains both modes. check_clean.R:15 refuses an exclusion bound of "*" or "65536", and :17 matches "excl$bound == b". README.md:260-262 says "it never excuses a default-bound failure"; tickets.yml:10629 makes the same qualification. The gate accepts the three committed bounded references with 5/2/5 listed failures. Separate probes of each named block at b65536 refuse in both debug modes. The supplied bounded/default demonstration also passes.

R5: RESOLVED. counts_corrected.csv:16 records "dev/test_cut/ lines (one-off tooling, apart; at the re-review 1 correction commit)",1650. tickets.yml:10629 says "1,650 lines in 22 files". The inventory.R counting rule independently gives exactly 1,650 physical lines across 22 top-level files at 67827bef. The historical frozen baseline is unchanged.

B1. The new driver cannot complete the supplemental procedure its header describes (remaining R1; defect in the replacement driver).

Place: run_driver.sh:9-10,14,21; plan_runs.R:37-48,58-71; summary.R:53-56; run1b_driver.sh:3-4; README.md:263-267.

The header says: "A supplemental run (plan_runs.R --minus) is joined with combine.R --added=<runs>/selection_added.csv before summary.R". There is no combine call or earlier-run argument. Line 21 always summarizes the supplemental folder directly. plan_runs.R writes the full selection.csv before subtracting the earlier files; only selection_added.csv and the jobs use the added population.

Probe: the real planner produced full selection test-t.R;test-u.R and added selection test-u.R. Supplying complete two-block clean/fault records for test-u.R, without executing any test or mutation, makes the driver's summary invocation exit 1: "clean_d0_b65536 lacks files f selects: test-t.R". Combining those records with the earlier test-t.R records first succeeds, and summary then succeeds. This is a real producer/consumer mismatch, not a request to relax the new census check.

Line 14 also fixes here to C:/Users/maxth/ledgr-wt/cut29-tests/dev/test_cut, so the current driver selects another checkout's gate and summary rather than the scripts beside itself.

Exact correction: resolve here from the driver's own location. For supplemental plans, finish the gated jobs and join the earlier and added records with combine.R, passing --added=selection_added.csv, before summarizing the combined folder. Alternatively, stop successfully after the supplemental jobs and document the exact separate combine-then-summary invocation. Do not unconditionally summarize the supplemental folder against its full selection. Preserve nonzero job/gate/combine/summary failures and align the header, README and historical-driver pointer with the executable procedure.

B2. Records from a different execution condition still receive detector credit (remaining R2).

Place: combine.R:18-21,27-31; summary.R:44-56,69-72; tickets.yml:10629.

The checks compare counts and status, but never compare metadata fault/debug/bound with the required run identity. combine.R takes the first metadata row's identity when joining portions.

Probe: start with the supplied well-formed two-block synthetic run, selected as f/d0/b65536. Change only both metadata rows' debug and bound to d1/b8, retaining their d0/b65536 filenames and selection. summary.R exits zero and credits two detectors as d0/b65536. Join that portion with a valid added test-u.R portion: combine.R also exits zero. Its fault_f_d0_b65536_meta.csv explicitly records f,1,8,ok with four blocks; summary.R nevertheless publishes f,0,65536,detected with four detections. A later step can therefore rely on a condition claim contradicted by its own metadata. This does not allege that the committed measurements have this mismatch.

Exact correction: before combination or classification, validate each required metadata row's fault/debug/bound against its selection and clean condition, and require matching identities across combined portions. Refuse a mismatched clean reference; refuse a mismatched combination; give a mismatched fault run no detector credit. Add the demonstrated mismatch alongside a valid multi-portion acceptance case. Keep the existing count and file-coverage checks.

Verification and limits:

- negative_cases.R: 16/16 pass, using the requested installed library and repository, including the setup-reach case. The committed bounded clean references pass check_clean.R; both default-bound block controls refuse in both modes.
- Independent reclassification of all 4,847 committed combined failing rows against the bounded clean references changes exactly 27 classes. It reproduces all four run1_corrected summary CSVs byte for byte: failing_blocks.csv, fault_outcomes.csv, block_by_fault.csv and clean_runs.csv. Matching the original table ordering required English_United States.utf8 collation; the inherited C.UTF-8 locale is unavailable on this Windows R installation.
- This reclassification is not an execution of combine.R/summary.R on the original raw runs. Those tools require the original per-run raw CSVs and metadata, which are absent from the authorized checkout. I therefore cannot independently confirm README.md:284-286's stronger claim that the stricter tools reproduce those tables from the original raw inputs. The committed census/selection coverage checks show no missing selected file, and the positive synthetic combination and summary both succeed. No measured-result contradiction was found.
- No suite or measured fault run was rerun. No source tree was loaded as a package. All writes are under C:/Users/maxth/ledgr-wt/cut29-review-out/ws50_rereview2; no tracked file was edited and nothing was committed.