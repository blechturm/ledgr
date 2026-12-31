# Verified-opening preparation 30 closing report
2026-12-30; preparation on a shared host, never measurement or registration.

1. Done: the pair checker now binds each session to its own directory ordinal; all other checks remain.
   Before fixing, real shared-checker-valid calibration 1/comparison 2 refused (exit 2); matching ordinals passed.
   `measure/verified-open-pairs-selftest.R` exercises the real shared checker, redirecting only the unregistered draft path.
   After fixing: matching/separate ordinals pass (0); wrong ordinal, other protocol, other build, other work, missing calibration and unapproved comparison refuse (2); tiny noise 5.1 ms misses (1).
   Local evidence: `E:/ledgr-tmp/night-prep/30/pairs-before-replay/` and `pairs-after/`; synthetic records confer no approval.
2. Done: `measure/verified-open-inputs.R` (87 lines) builds all three fixtures using exported ledgr APIs and DBI, copying the historical recipes without sourcing history.
   Final registry: `E:/ledgr-tmp/night-prep/30/inputs.csv`, ASCII without BOM; six rows, required seven workload columns plus writer build, live counts and build seconds.
   Stores: `base-final/` (be7c1d873846ff886f0a34719b5d038ce62e952c, schema 134), `candidate-qualified/` (5bec69a3e7e5846789bbb221d46d12dae865450d, schema 137), below that local root.
   Both arms: tiny_bars 128 bars/2 instruments; tiny_facts 128/2 plus 88 sessions/1 family; large_facts 2/1 plus 800000 lifetime rows/1 family. Every store was sealed and force-verified; registry carries each root.
   The local `README.md` describes roots, counts, recipes and excluded trials (re-keying constructor trial, active-file parse error, schema assertion, BOM import); no trial store enters the final registry.
3. Done for public inputs: six fresh `run_workloads.R --one` calls, one per cell/arm; `public/readiness.csv`, `public/labels.csv` and per-slot sidecars retain results.
   All three labels equal across arms: `tiny_bars:tiny_bars`, `tiny_facts:tiny_facts`, `large_facts:large_facts`. No private cell was run.
4. Sizing only, seconds below are cold open / whole workload call (call excludes package/process startup), single shared-host observations:

| Cell | Base | Candidate |
| --- | ---: | ---: |
| tiny_bars | 0.177 / 0.3 | 0.212 / 0.3 |
| tiny_facts | 0.214 / 0.4 | 0.161 / 0.3 |
| large_facts | 0.901 / 1.1 | 1.613 / 1.8 |
| sharadar_default, sharadar_one, sharadar_four (each) | unknown | unknown |

Six cells x 12 pairs x 2 arms = 144 launches/window, 288 for calibration plus comparison; 72 public/72 private per window.
Public cold sums: base 1.292, candidate 1.986. Let B/C be each arm's sum of the three UNKNOWN private cold costs.
Calibration: 24*(1.292+B) = 31.008+24B seconds; comparison: 12*(1.292+1.986+B+C) = 39.336+12B+12C.
Combined cold subtotal = 70.344+36B+12C seconds. Rounded whole-call public subtotals are about 43.2 / 50.4 / 93.6 seconds (calibration/comparison/both).
Add private call overhead and all process/library/host/sidecar/checker overhead, also unmeasured; these subtotals cannot confirm the booked 27+27 minutes or any performance gate.

Operator commands, from this checkout, AFTER independently rebuilding/qualifying both private stores and merging their schema 134/137 sharadar rows into the named registry (one common source digest):
```powershell
$r = 'C:/Program Files/R/R-4.6.1/bin/x64/Rscript.exe'
$libs = [ordered]@{base='E:/ledgr-tmp/night-prep/libs/lib-be7c1d87'; candidate='../ws3-ws9-env/lib-5bec69a3'}
$env:CUT33_INPUTS = 'E:/ledgr-tmp/night-prep/30/inputs-private-qualified.csv'
foreach ($arm in $libs.Keys) {
  foreach ($cell in @('sharadar_default','sharadar_one','sharadar_four')) {
    $env:CUT33_OBSERVATIONS = "E:/ledgr-tmp/night-prep/30/private-$arm-$cell"
    New-Item -ItemType Directory -Path $env:CUT33_OBSERVATIONS -ErrorAction Stop | Out-Null
    & $r --vanilla dev/audit/ws3_ws9/tools/run_workloads.R --one $libs[$arm] . dev/audit/ws3_ws9/protocol_draft/ws9-verified-open-1 $cell "--slot=$arm-$cell" "--cell=$cell" "--arm=$arm"
  }
}
```
Each of these six calls must print `READINESS ok | <call seconds> | sharadar:<shared source> | cold | cold=<open seconds>`; sidecars must record effective default/1/4 threads respectively and positive peak bytes. Errors print `READINESS error` even with exit 0; compare all three private labels explicitly before proceeding.

Registration remains blocked: the folder is still a draft, its four files and corrected companion must be accepted/committed at the harness revision; retained-candidate and private-input qualification, fixed DuckDB 2.0.1/host qualification, actual per-label approved attempt paths and valid full calibration with both tiny noises <=5 ms remain owed. Growth's 1.10 gate remains separate.
Verification: nine planted post-fix cases; six public calls/labels; read-only cross-arm large-fact counts, 8-byte literal IDs, intervals and missing knowledge agree; DuckDB 2.0.1; source/format scope checks. No package suite/check (package sources unchanged); runner clocks use as.numeric as required.
One owned R process at a time, five-minute guard on every substantive invocation; no private data, installs, library patches, host mutations, night-sheet edits, commit, push or Git configuration change.

## After the first check
The first check's content-identity finding was reproduced before editing: knowledge time minus one second, one instrument removed, and window plus seven days all returned `tiny_facts:tiny_facts` with their own correct roots (`content-before3/results.csv` under the local preparation root).
The amended workload and preflight refuse all three rebuilt-store cases; retaining a stale digest is also refused by recomputation (`content-after-v1/results.csv`). No private inputs were used.
`measure/verified-open-content-rule.md` fixes the exact common-field projection, byte sorting, integer-microsecond timestamps, value framing, row/table hashes and versioned combined SHA-256 rule.
The content digest excludes format-specific provenance and family version fields; the rule also enumerates excluded headers, native-only tables and evidence representations. This is limited common-field parity, not provenance equivalence.
The reviewer's large digest `ca08eb45e168840aac70092d2c4a443747506b3cb42b9c67515b4f07040347d2` used a different serialization; our explicit v1 rule is not claimed to reproduce that hash.
The 90-line builder now computes `content_digest` for every store. Both complete arm builds passed; final registry `E:/ledgr-tmp/night-prep/30/inputs.csv` now points to `content-base-v1/` and `content-candidate-v1/` and records those digests.
Public v1 digests (equal across arms): tiny_bars `96cc61df4212da6d2a0d9eb9dc48f853919f07f62b13b356db442c7bda77b739`; tiny_facts `44ca43b608bab2b3b2ce5cd302e5c90554f435c5b4f6fc20e8a7a07296771b3e`; large_facts `d240fb12e6c10ae0ed9d869c5abc70a599c687a7511dd4beebb590b4b7bb100b`.
Six fresh public calls passed; all three new `fixture:source:content_digest` labels match (`public-content-v1/readiness.csv`, `public-content-v1/labels.csv`). These supersede the earlier name-only label qualification; old observations remain sizing only.
Before EVERY calibration and comparison window, run in a separate process: `Rscript --vanilla dev/audit/ws3_ws9/night/measure/verified-open-preflight.R <qualified registry.csv>`; failure blocks the window. Freeze the checked registry and stores through both windows.
For new registries, that script's optional second argument writes a new registry with computed digests only after cross-arm equality passes. Private preparation must add both formats and pass the same check; its readiness prints now include the digest suffix.
The clock is unchanged: the open, thread query and peak sample under two matched traced functions remain inside it on both arms. Protocol text now names the explicit instrumentation exception and like-for-like Cut 57 comparison with its 5 ms/10 ms limits. No alternative timing design was built.
The draft is consequently no longer byte-identical to Cut 57: only untimed identity checks/label construction were added; the orchestration self-test now compares the entire unchanged traced-open block instead of asserting obsolete whole-file identity.
The dry-run orchestration self-test passed all 15 cases; the final preflight recomputed all six digests successfully. Decimal row counts are pinned with sprintf rather than R's option-sensitive scientific formatting.
As the reviewer observed, the other-build calibration passes the shared checker and is refused only by the companion's baseline-build check. The shared checker alone does not impose that companion prerequisite.
Registration, retained/private qualification, actual thread/peak qualification and valid full calibration remain owed. Nothing here registers a window or accepts a gate; changes on top of 3a4b741d5 remain uncommitted.

## Second correction round
Reproduced both failures before editing: a moved preflight exited before registry loading, and skipping preflight returned the prior label for the changed knowledge-time store with its new root and stale digest (`receipt-before/bypass.txt`, local preparation root).
Preflight now requires `--protocol=<runner directory>` and writes `<registry>.verified-open.rds` only after successful verification; it binds registry path/SHA-256, protocol directory/four file hashes and verified content digests. The workload enforces it before every clock with named `verified_open_preflight_*` refusals, including the shared runner's frozen-copy/source binding.
Moved four-file copy passes; wrong/missing protocol directories and changed frozen files refuse. Missing, borrowed and older-than-changed-registry receipts refuse, including the changed-fact bypass; preflight itself still refuses the stale digest (`receipt-tests-final/results.csv`). All six fresh public calls on both formats pass with equal digest labels (`public-receipt-final/labels.csv`); declared price basis remains excluded as documented.
Corrected PowerShell chains, from the checkout, with approved records and retained candidate supplied by the operator (not launch authorization):
`$r='C:/Program Files/R/R-4.6.1/bin/x64/Rscript.exe'; $p='dev/bench/timing/protocols/ws9-verified-open-1'; $registry='<qualified registry.csv>'; $base='be7c1d873846ff886f0a34719b5d038ce62e952c'; $candidate='<full retained commit>'; $cal='<calibration output>'; $cmp='<comparison output>'; $aaRecord='<approved calibration attempt directory>'; $compareRecord='<approved comparison attempt directory>'; $obsCal='<new calibration sidecars>'; $obsCmp='<new comparison sidecars>'; $env:CUT33_INPUTS=$registry`
`$env:CUT33_OBSERVATIONS=$obsCal; & $r --vanilla dev/audit/ws3_ws9/night/measure/verified-open-preflight.R "--protocol=$p" $registry; if($LASTEXITCODE){throw 'preflight'}; & $r dev/bench/timing/runner.R "--protocol=$p" "--base=$base" "--candidate=$base" --label=calibration "--out=$cal"; if($LASTEXITCODE){throw 'runner'}; & $r dev/bench/timing/check.R "--protocol=$p" "--record=$aaRecord" --aa; if($LASTEXITCODE){throw 'shared check'}; & $r dev/audit/ws3_ws9/protocol_draft/ws9-verified-open-1-check-pairs.R $aaRecord $obsCal $candidate; if($LASTEXITCODE){throw 'calibration prerequisite'}`
`$env:CUT33_OBSERVATIONS=$obsCmp; & $r --vanilla dev/audit/ws3_ws9/night/measure/verified-open-preflight.R "--protocol=$p" $registry; if($LASTEXITCODE){throw 'preflight'}; & $r dev/bench/timing/runner.R "--protocol=$p" "--base=$base" "--candidate=$candidate" --label=comparison "--out=$cmp"; if($LASTEXITCODE){throw 'runner'}; & $r dev/bench/timing/check.R "--protocol=$p" "--record=$compareRecord"; if($LASTEXITCODE){throw 'shared check'}; & $r dev/audit/ws3_ws9/protocol_draft/ws9-verified-open-1-check-pairs.R $compareRecord $obsCmp $candidate $aaRecord; if($LASTEXITCODE){throw 'pair check'}`
Night sheets, the traced clock and digest projection are unchanged; no window or private-input run occurred, and no commit was made on top of 55d0c3c90.

## Third correction round
Reproduced unchanged receipt reuse in comparison attempt 2 and a peak miss turning into a pass with calibration sidecars (`third-before.log` under the local preparation root).
The harness is unchanged. Operator preflight takes the runner's --protocol/--label/--out, predicts max(existing attempt suffixes)+1 (or 1), and writes version-3 `<out>/preflight-attempt-N.rds` without reserving that folder. Each slot obtains its actual folder from measure.R's --protocol=<attempt>/protocol and label/ordinal from adjacent session.csv, and refuses a mismatch; sidecars remain attempt-local with checked identity and no free directory argument.
Receipt reuse across comparison 2/calibration 2/comparison 1 and reissue for the same pending attempt refuse; ordinal gaps predict max+1 without reserving a folder. Borrowed calibration, previous-comparison and missing-identity sidecars refuse (`third-no-harness-tests.log`). The nine pair cases hold using committed synthetic input copies (`third-no-harness-pairs.log`); all six public calls pass with equal labels (`third-no-harness-public/labels.csv`). Deliberately hand-edited records are not authenticated by this mechanism.
The maintainer's 2026-12-30 decision is recorded in protocol.md; no clock, limit or verdict was reinterpreted. The attribution note and night sheets are untouched. These chains supersede earlier free-sidecar/preflight commands; supply approved attempt records and any required later-attempt disposition flags, not inferred retry authority.
`$r='C:/Program Files/R/R-4.6.1/bin/x64/Rscript.exe'; $p='dev/bench/timing/protocols/ws9-verified-open-1'; $registry='<qualified registry.csv>'; $env:CUT33_INPUTS=$registry; $base='be7c1d873846ff886f0a34719b5d038ce62e952c'; $candidate='<full retained commit>'; $root='<window root>'; $cal="$root/calibration"; $cmp="$root/comparison"; $aaRecord='<approved predicted calibration attempt>'; $compareRecord='<approved predicted comparison attempt>'; & $r --vanilla dev/audit/ws3_ws9/night/measure/verified-open-preflight.R "--protocol=$p" --label=calibration "--out=$cal" $registry; if($LASTEXITCODE){throw 'preflight'}; & $r dev/bench/timing/runner.R "--protocol=$p" "--base=$base" "--candidate=$base" --label=calibration "--out=$cal"; if($LASTEXITCODE){throw 'runner'}; & $r dev/bench/timing/check.R "--protocol=$p" "--record=$aaRecord" --aa; if($LASTEXITCODE){throw 'shared check'}; & $r dev/audit/ws3_ws9/protocol_draft/ws9-verified-open-1-check-pairs.R $aaRecord $candidate; if($LASTEXITCODE){throw 'calibration prerequisite'}`
`& $r --vanilla dev/audit/ws3_ws9/night/measure/verified-open-preflight.R "--protocol=$p" --label=comparison "--out=$cmp" $registry; if($LASTEXITCODE){throw 'preflight'}; & $r dev/bench/timing/runner.R "--protocol=$p" "--base=$base" "--candidate=$candidate" --label=comparison "--out=$cmp"; if($LASTEXITCODE){throw 'runner'}; & $r dev/bench/timing/check.R "--protocol=$p" "--record=$compareRecord"; if($LASTEXITCODE){throw 'shared check'}; & $r dev/audit/ws3_ws9/protocol_draft/ws9-verified-open-1-check-pairs.R $compareRecord $candidate $aaRecord; if($LASTEXITCODE){throw 'pair check'}`

## Fourth correction round
Reproduced both failures in fourth-before-replay.R: an interrupted launch left a receipt that output A accepted after preflight in B, and an absolute slot launch outside the checkout refused the recorded protocol source.
Preflight returns an absolute receipt filename. The launcher passes it through CUT33_RECEIPT. The slot checks its output and session label, resolves the protocol source against the recorded checkout, and compares registry SHA-256 and every store's absolute path, byte size and modification time. There is no predicted ordinal or pending state.
The tool would accept an existing valid receipt in the same output folder with unchanged files. The operating procedure requires fresh preflight before every authorized calibration or comparison attempt, including an authorized repeat. Record the receipt by copying it from the output folder into the reserved attempt after the window. Keep the attempt-specific sidecar checks. A store altered while preserving size and modification time is invisible to the slot check. Preflight verifies content digests independently of file metadata.
Both corrected cases and the receipt, file and sidecar witnesses passed in fourth-final.log. The nine pair cases, all four stale and recomputed digest refusals, and all six public calls passed in fourth-pairs.log, fourth-content/results.csv and fourth-public/labels.csv. Independent confirmation remains required.
Use absolute paths and approved attempt records below. Include any required disposition flags for later attempts. The calibration chain must succeed before comparison. These commands supersede the earlier chains.
`$r='C:/Program Files/R/R-4.6.1/bin/x64/Rscript.exe'; $repo='<absolute checkout>'; $pre="$repo/dev/audit/ws3_ws9/night/measure/verified-open-preflight.R"; $runner="$repo/dev/bench/timing/runner.R"; $check="$repo/dev/bench/timing/check.R"; $pair="$repo/dev/audit/ws3_ws9/protocol_draft/ws9-verified-open-1-check-pairs.R"; $p="$repo/dev/bench/timing/protocols/ws9-verified-open-1"; $env:CUT33_INPUTS='<absolute qualified registry>'; $base='be7c1d873846ff886f0a34719b5d038ce62e952c'; $candidate='<full retained commit>'; $cal='<absolute output ending in calibration>'; $cmp='<absolute output ending in comparison>'; $aaRecord='<absolute approved calibration attempt>'; $compareRecord='<absolute approved comparison attempt>'`
```powershell
$receipt = & $r --vanilla $pre "--protocol=$p" --label=calibration "--out=$cal" $env:CUT33_INPUTS; if($LASTEXITCODE){throw 'preflight'}; $env:CUT33_RECEIPT=$receipt
if(Test-Path -LiteralPath $aaRecord){throw 'Expected a fresh attempt folder'}; & $r $runner "--protocol=$p" "--base=$base" "--candidate=$base" --label=calibration "--out=$cal"; $runExit=$LASTEXITCODE; if(Test-Path -LiteralPath (Join-Path $aaRecord 'session.csv')){Copy-Item -LiteralPath $receipt -Destination (Join-Path $aaRecord 'preflight-receipt.rds') -ErrorAction Stop}; if($runExit){throw 'runner'}; & $r $check "--protocol=$p" "--record=$aaRecord" --aa; if($LASTEXITCODE){throw 'shared check'}; & $r $pair $aaRecord $candidate; if($LASTEXITCODE){throw 'calibration prerequisite'}
```
```powershell
$receipt = & $r --vanilla $pre "--protocol=$p" --label=comparison "--out=$cmp" $env:CUT33_INPUTS; if($LASTEXITCODE){throw 'preflight'}; $env:CUT33_RECEIPT=$receipt
if(Test-Path -LiteralPath $compareRecord){throw 'Expected a fresh attempt folder'}; & $r $runner "--protocol=$p" "--base=$base" "--candidate=$candidate" --label=comparison "--out=$cmp"; $runExit=$LASTEXITCODE; if(Test-Path -LiteralPath (Join-Path $compareRecord 'session.csv')){Copy-Item -LiteralPath $receipt -Destination (Join-Path $compareRecord 'preflight-receipt.rds') -ErrorAction Stop}; if($runExit){throw 'runner'}; & $r $check "--protocol=$p" "--record=$compareRecord"; if($LASTEXITCODE){throw 'shared check'}; & $r $pair $compareRecord $candidate $aaRecord; if($LASTEXITCODE){throw 'pair check'}
```

Note after the text confirmation (WS3/WS9, 2026-12-30): both command chains above copy the receipt into the attempt folder only if the attempt has a session.csv. An attempt interrupted after its reservation is known but before session.csv exists needs the manual copy that protocol.md specifies (the receipt is copied into the reserved attempt folder as preflight-receipt.rds). "No automatic retry is authorized." (maintainer, twentieth message).
