# Cut 52 executable checks

The reference is 19c05266c99693b8524e58fd34af0d61e86d17bb. Install from
that archive into a separate library, set R_LIBS to the library before
launch (also used by descendants), set LEDGR_INTERNAL_DEBUG=1 except for
measurement, and run from the project root on Windows R 4.6.1, DuckDB
2.0.1, LC_ALL=English_United States.utf8. Use fresh Rscript --vanilla
processes. Paths below are relative to dev/bench/v0_2_3_cut52_helpers.
Never use a user store. The historical probes must run against the
unchanged package, including the matching examples and tests.

## Independent expectations

- `economics.R base` creates economics.txt only when absent. Reruns and
  `economics.R candidate` compare it. Buy at the second open (11), keep
  the holding through 18 with no costs. Cash is 1,000 minus 11 per share,
  gain is 7 per share. All nine decisions are due. Compare fills, events,
  holdings, full equity path, returns, trades, diagnostics, availability
  and completion, removing only the run ID and its checked event prefix.
  Sweep goals 1 and 2 have actual seeds 418239842 and 268182537 and end
  at 1,007 and 1,014 for one and two workers. Check the promoted second
  row against direct execution. Alter a trade, format marker, decision
  count and selection and fire a sentinel. Each check must detect its fault.
  The independent wrong-shape sentinel in risks.R tests actual evaluation.
  The ordinary base run on the nine bars had store 130, snapshot
  2faf2c81f88e4518b4f92327b914e902b2b64bc0634d4db406e83036e3c81e27,
  config 61b88e5daddf446f7aecca7e4728fe8abd7a0261a4ac1ee32c298dde0b07b4aa
  and text 8e0e190bb38acca132d6b77b44aa782f41655a3007ba8d48646613308a566ca0.
  Its observed telemetry elapsed_sec was 0.88, outside the speed gate.
- `boundaries.R base` reuses all 16 original author definitions by name.
  Match the archived tiers and require the Stage 8 private fallback to
  trade two vs one after isolation. Two binding reads on base.
  `risks.R` reproduces the wrapper marker, source, key, trusted-call,
  promotion and repeated audit defects. In a disposable store the base
  inspector leaves a marker absent. The trusted route writes it before
  reporting wrong shape. Neither failure is a candidate expectation.
- Under dev/spikes/strategy_helpers, `check.R` reproduced the package
  cases including changed, absent and restored versions.
  `response_review_probe.R --check` matched the archive.
  `response_review_probe.R --check --gut` diverged as intended on
  author.csv, recovery.csv and workers.csv. Qualifying lag changed
  recovery from two shares to one and two-worker equity from 1,014 to
  1,007. See the cut's baseline fields for topics and Cut 51 commands.
- `corpus.R <archive> <report.csv> base` over tests/testthat, vignettes
  and dev/spikes/research_ux at the reference pin found 588 literal
  definitions. Tier 1/2/3 counts were 441/19/59 for tests, 51/6/5
  for vignettes and 7/0/0 for research. This static cross-section cannot
  reconstruct each original enclosure. Compare the same sources under
  `internal` and `public` and use live controls for actual captures.
- `counts.R <csv>` with debug off counts parent calls outside measured
  records. It uses the 252-session timing book, one and eight candidates,
  and the first walk window. Worker bodies require separate evidence.
  See counts-base.csv for the reference. Zero counts include absent work
  only for traced names. The preflight, fold and store checks are positive
  controls for the tracing mechanism.

## Consumer inventory at the reference

- R/experiment.R:260,333 validates signature. R/backtest-config.R:34-49,
  R/strategy-provenance.R:59-80 and R/strategy-fn.R:4-15 capture,
  preflight, fingerprint and register. R/backtest-runner.R:653,1039-1044
  rechecks and retrieves. R/determinism.R:48-61,137-171 also feeds
  feature and indicator identities. Keep those consumers separate.
- R/sweep.R:193,323,513-558,602-625,813-830,1732,2128,
  R/parallel-workers.R:108-115 and R/promotion-context.R:7-48,81-104
  cover worker dependencies, selection, reproduction and promotion.
  R/sweep-persistence-schema.R:25,92,313 and
  R/sweep-persistence.R:376,497-531,574-598 own saved parents and rows.
  R/strategy-extract.R:13,157,238-281 covers inspection and trust.
- R/walk-forward.R:492-529,1101, R/walk-forward-identity.R:1,35-54,
  R/walk-forward-inspection.R:223-240,304,385-423,460-469,838 and
  R/rng.R:128-135 cover candidate seeds, sessions and extraction.
  R/experiment-store-schema.R:1-4, R/store-gate.R:151-185,
  R/promotion-context.R:1 and R/walk-forward-folds.R:1 pin formats.
  Follow tests/testthat/fixtures/persistence-current-format/PROVENANCE.md
  and the literal marker checks in test-verification-store-and-codebase-gates.R.
  Refusal fixtures also live in strategy-surface and fold-pulse-seeds.
- Live captures and string function arguments in strategy-reproducibility,
  strategy-preflight and parallel sweeps, the provenance corruption
  fixtures, candidate, promotion, walk-forward and persistence topics
  need paired refusal and valid controls. Check the masked setdiff in
  strategy-authoring-tools.qmd and captured_threshold in reproducibility.qmd.
  The private H1 consumer uses a qualified monthly strategy. Rebuild scratch
  inputs per arm. Keep vendor data and local paths out of public evidence.
  Never change the archived strategy-helper studies or historical gates.

## WS85 pre-activation verification at 8677f34a

Installed the product files from git archive with R CMD INSTALL
--no-multiarch --no-html --no-docs -l <arm-lib> <archive-root>.
The five installed topics in tickets.yml cover original public behaviour
and the added internal tests. Rscript --vanilla, fresh processes as above.

- Run `providers.R nnet` and `providers.R mgcv`. Both orders passed.
  The two recorded multinom exports survived reconstruction and
  re-admission. Missing, changed, omitted and wrong exports refused.
- Run `boundaries.R internal`. All 37 cases passed. In particular
  dplyr's lag and setdiff refused while the qualified functions ran through
  analysis. Preflight read neither user binding. No fingerprint or registry
  invocation is reachable from this internal check.
- Run `locale.R write <dir> utf8`, then write ascii, read utf8 and
  read ascii using the same directory per OS, LC_ALL set before launch.
  All eight passed on Windows R 4.6.1 (English_United States.utf8, C)
  and Ubuntu-24.04 WSL R 4.6.0 (C.UTF-8, C), DuckDB 2.0.1.
  In the first Windows probe readRDS itself converted symbol names to
  ASCII lookalikes under C. The corrected probe keeps text as raw bytes
  and constructs the original symbols before switching the probe back to C.
  The package changes no locale. RDS is only test transport.
- Run `corpus.R <same-archive> <after.csv> internal` then
  `classify.R <before.csv> <after.csv> corpus-85.csv`. No historical
  refusal became admissible. Tests 406/15/98, vignettes 51/4/7, research
  7/0/0. Of 41 new refusals, 38 test closures write to outside observers,
  one uses a string callback and two examples rely on captured_threshold
  or a masked setdiff. Keep the fixtures and expected observations intact
  at activation. Replace external observers with explicit local checks,
  outcomes or ordinary R conditions caught by the test. Use a function
  value in sapply, params for the threshold, and base::setdiff. Retain
  separate negative controls. Conditional locals used later on the same
  branch and values defined in both arms now pass. The plain numeric
  fallback forwarded through a second function was caught in author review
  and now refuses even if the first callable formal is declared earlier.

### Cost offsets to verify on activation

Run `components.R components-85.csv` with debug off. Three wall batches
per case, medians per call, separate from the timing windows. The old
public preflight and new internal preparation were both present on the
same installed build. Inclusive times overlap. No speed claim follows.

- Ordinary preflight 2,575 microseconds, internal preparation 1,117.
  Replace separate tree scans and repeated symbol searches. Signal
  inner preparation 1,082. For construction, reuse snapshot admission
  proof within the held operation and eliminate redundant connection
  and store checks (six marker reads and four connection lookups).
  Never reuse a previous operation's admission.
- For run, repeat, signal execution and promotion, carry prepared code
  and identity in place of re-analysis, fingerprint and capture. The
  baseline counts for ordinary runs are 2/1/3 preflights for fresh,
  repeat and promotion and one registration apiece. For signals also
  eliminate the fingerprint of the outer wrapper and repeated settings
  discovery. Recheck providers and versions on entry. Plain binding check
  13 microseconds, one median binding 67, one yyjsonr requirement 42.
- Worker setup and sweep share one admitted definition and verified
  requirement set instead of discovering and attaching dependencies and
  running two parent preflights. Keep fresh verification on each worker.
  Replace per-candidate signature and schedule extraction (10 and 11
  calls at eight rows) with prepared values and compact comparisons.
  For walk-forward remove five preflights and repeated invariant
  construction across training and test. Preserve seed and row checks.
- For save, group identical provenance and risk evidence (63 storage
  JSON calls, 18 risk validations on eight rows). Reopen by decoding
  identical bytes once (45 nested JSON reads). For selection reuse
  validated parent evidence within extraction and avoid repeated row
  slicing and scalar conversions. Detached rows need independent checks.
- For inspection remove duplicate current-store reads within one open
  and decode only required fields once. Trusted recovery also replaces
  global search and rebuild (1,125 microseconds) with recorded providers,
  one parse (14) and one build (4). Re-admitting the resulting function
  separately cost 1,296. For repair reuse the same fresh proof within
  one transaction and avoid nested opens. No cache across operations.
- These are candidate offsets. Each activation must still measure calls
  and costs on both arms and pass every applicable M1 gate. The profile
  and new-operation obligations remain with the corresponding close.

### Seven shapes and macro rule 17, amended

1. **One-row frame per element, bound at the end.** No row construction.
2. **Full-table subset inside a loop over ids.** No table or ID scans.
3. **Per-element parsing or formatting where a vectorised call exists.**
   One parse per admitted definition. The source walk includes defaults.
4. **Per-row JSON on repetitive strings.** No JSON added here.
5. **Work computed and discarded, or recomputed on every call.** One
   static analysis and one isolated closure per prepared definition.
   Recheck the live lexical chain on admission, never cache user bindings.
6. **Quadratic validators.** One queue entry per callable formal. Scope
   walk and provider checks depend on code, independent of market size.
7. **Scalar writes into an environment-held vector.** No pulse buffers.
   The short-lived scope frames record local names and calls only.

No changes on the fold, per-pulse, per-fill or result-reader paths.
The existing public checker accepts either qualified-call representation
through a length check. Activation is deliberately deferred to WS86.

## WS85 revision 4, internal only, 2026-12-22

Product 5a8ebeb7, tests 8f0bb18e. Use the installed setup above. Candidate
from the 016f03b9 archive plus the three strategy R files at this pin.
No public caller, format, identity, schema, dependency or clock changed.
Against 67d3422e, git diff is empty for dev/bench/timing, exchange.R,
faults.R, limits.csv, work.txt, economics.R, economics.txt and the provenance
topic. Retain the freeze and calibration. Reran source and locale checks.

### Independent controls (LDG-3373)

- Run `boundaries.R base` and `risks.R` on 19c05266. Both reproduced the
  historical failures above. In particular a malformed payload still runs
  on trust. WS87 owns that repair. Run `inert.R` and `economics.R base`
  on **both** installs (both still store 130). All frozen hashes matched.
  All five adverse checks fired. A marker inside the actual stored function
  fired on the run, stayed absent after reset through verified inspection
  and trusted reconstruction, then fired on calling the recovered function.
  This covers invocation, not the wrong-shape defence.
- From the root run dev/bench/v0_2_3_cut51_portability/recovery.R and
  handoff.R <new-dir> on the installed candidate. Four hashes, zero equal
  writes, one repair, equity 1001. Eight cells, zero old-path hits.
- Source the unchanged protocol workloads.R and pass cut52_plain,
  cut52_signal (inner), cut52_reference("transition"), cut52_reference("schur")
  and r_floor_transition to ledgr:::ledgr_strategy_prepare_definition.
  Repeat with the returned fn and recorded providers. All Tier 1, provider
  counts 0, 0, 0, 4 and 1. The private H1 strategy literal isolated by parsing
  the worker script also passed both checks (Tier 1, 0). No private data
  loaded. No worker transport, integrated timing or helper claim.
- `plant.R`, reference install, debug off, outside the gate. Four fresh
  alternating processes. The same 11,400 preflights, 10 ms Rprof. A
  separate trace counted entries on 100 calls per process and was removed
  before sampling. The planted arm adds 4,000 square roots every fifth
  call. No compensating removal. Independent reviewer to adjudicate both.

| Arm | Wall s | Added s | Entries per 100 | Extra samples | Preflight samples |
| --- | ---: | ---: | ---: | ---: | ---: |
| Clean | 28.48524 | 0 | 0 | 0 | 1832 |
| Plant | 27.07903 | 0.08575249 | 20 | 1 | 1735 |
| Clean | 26.68593 | 0 | 0 | 0 | 1717 |
| Plant | 28.30525 | 0.09059644 | 20 | 4 | 1808 |

Raw ratio 1.003863, isolated 1.003196, bound 1.007007. The checker
requests investigation. Neither the samples nor the ratios alone prove
no added work. The original self-count and simulated verdict are retired.

### Changed expectations and sources (LDG-3374, LDG-3375)

- Run the five installed topics above (load_package="installed", summary
  reporter, debug on). 956 expectations, no failures, warnings or skips.
  In test-strategy-reproducibility.R SR4 reclassifies the nine unchanged
  calls at old lines 672–680. Three return the same values directly and
  built, six the same error class and message. The private trap, Recall
  and local dispatch still have conflicting landings and must refuse,
  including when all named callers pass functions. Both dispatch witnesses
  return 99 directly. User promises and active bindings read zero times.
  The new generated default control first tested a placeholder because
  substitute skipped a formal pairlist. bquote now inserts the actual call.
- `boundaries.R internal` passed 37 cases including all 16 recovery rows.
  SR4 now admits base, nested, conditional, rebound, lapse, other_call,
  alias and formal. The last is the documented runtime string limit.
  The visible string, attached mask, private fallback and conflicting
  weights remain refused. Two binding reads on base, none internally.
- `expressions.R` checked four pairs of independently named runs, original
  and internally prepared, using the existing public engine. Ordinary
  and explicit-contrast lm, quote and bquote each bought one at 11 and
  ended at 1007 with matching paths. Topic tests separately check model
  names, missing data, masks, provider recovery, defaults, interpolation,
  shadowing, direct access and its params remedy. A missing column can
  still bind base pi. No workspace column lookup during admission.
- `providers.R nnet` and `providers.R mgcv` passed. SR3 withdraws both
  unqualified multinom providers. Both attachment orders refuse, and both
  qualified fits run. A detached ordinary median is supplied, a one-sided
  fallback refuses. A verified stats binding survives a visible mask.
  Changed, missing and omitted records or bindings refuse. Direct research
  versions use loaded namespaces. Loading them can run package hooks.
- Repeat the eight locale.R invocations above. All passed, including
  non-ASCII attribute keys and values. The first Windows C read exposed
  that call and formal tags still need separate inspection. Restored that
  check before rerunning both platforms. UTF-8 and ASCII attribute-loss
  cases refuse for failed round trips. C refuses non-ASCII before deparse.

### Corpus reconciliation

Run corpus.R twice per source tree with the reference install in base
mode and the revised install in internal mode. Match file, line, column
and arity. Run classify.R before.csv after.csv corpus-85-r4.csv
corpus-85.csv on the 588. These inventories overlap. Do not sum them.

- 19c05266 (588). Tests 402/12/105, vignettes 51/4/7, research 7/0/0.
  All 41 historical refusals retained, plus seven SR6 hazards. Of the
  48 total, 47 hazards and one documented string limit. Eight getOption
  reads include an existing observer at test-persistence-fold-evidence.R:145.
  Preserve the 38 observer controls and all same-ID restart assertions.
- 28d8053d (639). Also reran the old internal analyser on this tree.
  Tests 430/17/122 to 436/14/119 plus the unchanged deliberate missing
  package. Other groups unchanged. Exactly seven new SR6 refusals (rows
  in the 588 comparison) and ten SR4 admissions in the reproducibility
  topic at 665 and 672–680. The scanner lacks the trap's enclosing
  pick_qty at 665. Its live test still refuses. No formulas here.
  Against public preflight, the 48 plus eight further refusals and one
  missing package are deliberate test inputs. See provenance:213,252
  (lossy literal and missing package hazards), reproducibility:687–692
  (dynamic lookup limits) and :741 (unresolved capture hazard).
- 8f0bb18e (703). Tests 463/14/156 plus one missing package, other groups
  as above. Against public preflight, 79 new Tier 3 and the missing package.
  Beyond the 48, provenance:213,252 remain. In reproducibility, :707–714
  and :847–848 are dynamic or unsupported evaluation limits, :819–821,
  :850, :876–886, :888–890, :892 and :922 are hazards (unknown or
  forbidden formula code, private carrier, direct ambient reads, capture).
  The two public refusals now allowed at :834–835 are valid base quotation.
  Data masks with unknown weights or subset columns still refuse at
  :823–824. No new refusal in non-test sources beyond the two known
  examples. No defect identified. Maintainer disposition before activation.

### Preparation cost and review

Run components.R components-85-r4.csv and admission.R <arm> <mode> <csv>
with debug off. Use fresh processes in base/internal order three times for
cold, three for warm and twice for profile. Combine all batches with pair
number in admission-85-r4.csv. A blank namespace list reads as NA.
Inputs and tiers matched. Medians in microseconds per call follow.

| Input | Public preflight, base | Internal preparation, revised |
| --- | ---: | ---: |
| Plain | 1939 | 1187 |
| Transition | 4728 | 2110 |
| Schur | 8863 | 3751 |
| R floor | 5678 | 2588 |
| Formula | 2005 | 1132 |
| Quotation | 1423 | 687 |
| Agreeing fallback | 2306 | 1216 |
| Cold unknown | 620682 | 14755 |

The cold miss loaded 19 namespaces on base and none internally. No slower
pair (maximum warm ratio 0.751 rounded up). The separate profiles counted
ten entries on ten untimed calls per input and process. At 10 ms, 976
base entry samples included 61 tier1 package searches. 436 internal entry
samples included 93 scope and 51 resolution samples. Before the final
binding edit a harness smoke pair also had no slower observation.
These are different operations. No public speed or recovery claim.

Retain the path-specific offset plan above. components-85-r4.csv measures
signal inner 1101, recorded re-admission 1269 and original rebuild 1096
microseconds. The latter two have different duties. Charge text and digest
reproduction, exact checking, provider verification and building **on**
trusted recovery at 87. Offset with removed search and redundant reads.
Show matched work, calls and costs on every affected path at activation,
including setup outside the gate clocks. Never count re-admission as free.

The seven shapes above apply with these changes. **Quadratic validators**
has no argument queue. Scope propagates names through lexical frames.
The current shadowing checks are detailed under correction 2. Parsing
and formatting are per definition, with no row frames, ID scans, JSON,
market-sized validators or writes to pulse buffers. No user binding is
cached. Under amended rule 17, no per-pulse or per-fill code changes.
All new checks end at the internal preparation boundary.

### Correction 1 after the independent review, 2e8e2df5

The [round 2 record](../../../inst/design/ledgr_v0_2_3_spec_packet/ws85_close_review_2.md)
gives each witness, observed result and disposition. The reviewer cleared
the clean control without a speed claim and blocked the plant on the
independent entry counts with no offset. The nominal 10 ms setting gave
about 64 preflight samples/s on Windows. The plant's input and clean
reference are unchanged. Keep both original runs and their limitations.

Repeat the five topics and the affected commands above. On the first
review pin, the other 13 baseline_topics and revision_2_checks topics
together passed 1787 expectations (same debug install, no warnings,
failures or skips). On the correction the five strategy topics passed
975, again clean. Both provider orders, eight locale cases, expression
economics, 37 boundaries and all six frozen definitions passed again.
No execution path changed. The seven-shape walk and amended rule 17
still apply. Growing name vectors in frames depend on source size only.

inventory-85-r4.csv keeps pairs of before and after tiers per source,
in scanner order, one character per line:column (V is version mismatch).
Before is public 19c05266 except for the 639 inputs where it is the old
internal analysis at 28d8053d. After is the reviewed analysis for the
703 and the corrected analysis for the other rows. Static classification
is a lower bound. Original 588 and 639 results unchanged. At correction1
(2e8e2df5), 715 literals include 12 more test cases. Of 83 newly
refused against public preflight plus the same missing package, all
previous classifications stand. One new numeric slot limit at :718 and
three unsafe uncertain bindings at :775–777 in the reproducibility topic.
The original public scanner warns about local assignment to syntactic
function ~. The synthetic scope lacks the author's pi binding. The live
test at :854 is decisive. Classify any unknown delta manually before
updating the checker. A defect blocks activation.

Repeat components.R and admission.R as above, outputs suffixed -c1.
profiles-85-r4-c1.csv joins the .samples and .calls tables by function
for each arm, pair and input. A blank sample entry means unseen, a blank
call count means untraced. Samples count stacks containing the function.
The requested 10 ms gave 61.6–66.8 samples/s, averaging 64.5 on each
arm. Counted 140/140 entry calls, 140 old analyses and 320 package
searches versus 140 each of scope, resolution, policy and build. No
hook on a timed pass. Maximum warm ratio 0.639 rounded up. Medians in
microseconds in the table's order, public/internal, were 2489/1153,
4485/1856, 9555/3856, 5587/2268, 1772/944, 1476/782, 2064/1036 and
627642/17924. The pre-activation and integrated cost obligations stand.

### Correction 2 after focused review, 717ddeed

See [round 3](../../../inst/design/ledgr_v0_2_3_spec_packet/ws85_close_review_3.md).
The same five installed strategy topics passed 1019 expectations with
no failures, warnings or skips. Repeated both provider orders, eight
locale cases, four economic pairs, 37 boundaries and six frozen definitions.
All passed. Scoped preparation still has no caller on a public path.

The 588 sources retain the same 48 classifications. The 639 sources
retain the same tiers. In inventory-85-r4.csv the correction2 rows add
18 inputs to the prior 715 without changing the prior tiers. Eight
admissions and ten hazard refusals in test-strategy-reproducibility.R
at :978–985, :994–1001 and :1013–1014. The historical public scanner
warns for local ~, <- and = redefinitions. Unknown promises cannot
establish a definite write. Move the assignment before the call. See
WS85 before_activation for maintainer dispositions.

1. **One-row frame per element, bound at the end.** No rows in admission.
2. **Full-table subset inside a loop over ids.** No tables or ID loops.
3. **Per-element parsing or formatting where a vectorised call exists.**
   One source round trip per definition.
4. **Per-row JSON on repetitive strings.** No JSON.
5. **Work computed and discarded, or recomputed on every call.** The
   check for shadowed quotation, formulas, control operators and eager
   primitives now collects potential bindings once per inspected frame.
   The set lives only for that admission. No cached workspace values.
6. **Quadratic validators.** No cross-product or call-site proof queue.
   Each potential-binding scan stops at nested functions. The analysis
   cost depends on source size and lexical depth.
7. **Scalar writes into an environment-held vector.** Short name lists
   grow within lexical frames. No market data or pulse-buffer writes.

Amended rule 17 holds. No fold, per-pulse or per-fill code changed.

Same component and profile commands, -c2 records. In the table's order,
median public/internal microseconds were 2315/1176, 4362/2111, 9665/4092,
5113/2971, 1943/830, 1651/629, 2163/938 and 612776/14796. No slower
pair. Maximum warm ratio 0.626 rounded up. Achieved 62.2–68.0 samples/s
and the same product call counts as correction 1. Complete re-admission
1410 versus old rebuild 1038 microseconds remains a comparison of
different operations. WS87 must demonstrate the actual trusted path
offset with all checks in place. No activation or public speed claim.

### Correction 3 after maintainer disposition, 745cc1d6

Repeated [round 4](../../../inst/design/ledgr_v0_2_3_spec_packet/ws85_close_review_4.md)
A–E on installed Windows R 4.6.1. All five formerly admitted definitions
now refuse. A and C name getOption, B and E name x, D names pi. The
five installed strategy topics passed 1068 expectations without failures,
warnings or skips. Repeated the 37 boundaries, four economic pairs, six
frozen definitions, both provider orders and eight Windows/Linux locale
cases using the revision 4 commands above. All passed.

The 588 comparison retains all 48 classifications. The 639 inventory
and all prior 733 tiers are unchanged after accounting for the two
test comment lines. In inventory-85-r4.csv, correction3 adds 15 inputs
from test-strategy-reproducibility.R. Eight hazards at 1028–1060 refuse,
four genuine literals at 1073–1076 pass. At 1089–1100 the isolated scan
refuses two and misses the enclosing pi binding at 1095. The live test
refuses all three. No change to the activation dispositions.

The seven-shape assessment for correction 2 still applies. For shapes
5–7 the frame scan now follows replacement roots. It defers quotation
operands by head (quote, bquote or the namespace operator). It inspects
interpolations immediately and reopens a batch only if the head can be
shadowed. Each head can open once per frame. An interpolation may be
visited again as ordinary code. Pending lists grow with the definition,
never with pulses or market data. Rule 17 is unchanged.

Repeated components.R and admission.R with suffix -c3. In table order,
median public/internal microseconds were 1946/1460, 5093/2056, 8675/4364,
4954/2845, 2075/918, 1759/875, 2046/1244 and 609047/14310. Profiles
achieved 61.2–67.6 samples/s with the same traced counts as correction 1.
Scope measured 231 microseconds. Full re-admission took 1310 versus
1043 for the old rebuild. Keep the integrated WS86 and WS87 checks.

**Slower observation retained for independent review.** Formula warm
pair 1 took 143.223/144.370 ms for 80 Tier 1 admissions per arm, ratio
1.008007. Pairs 2 and 3 gave 0.387177 and 0.421467. No other slower pair.
On the identical formula, the two 250-call profiles saw 32/17 and 35/20
entry samples. Old analysis accounted for 31 and 34. Internal scope took
6 and 3, resolution 2 and 1, policy 7 and 12. Counts confirm one of
each plus build per preparation. Zero build samples do not imply free work.
For a separate untimed check repeat the admission.R ten-call trace on
formula alone in each installed arm with parts set to ledgr_strategy_
plus qualified_calls, forbidden_do_call_targets, has_global_assignment
and private_context_access. Counts were 10/10/10/10 against 0/0/0/10.
The integrated scan removes three separate walks on this path and retains
the private check. The profiles support an offset but cannot identify
the cause of a single 1.15 ms difference. This compares different
internal duties before activation. No retry, frozen-clock result or
public speed claim.

## WS86 activation, 2026-12-22

Reference `19c05266`, signal preparation `fe4716be`, tests alone
`ec9d5919`, public switch `36d210b8`. Windows R 4.6.1, installed arms.
From the root set `R_LIBS` to the arm library and `LEDGR_INTERNAL_DEBUG=1`
before launching R. Run the scripts here with `Rscript --vanilla`.
Use the frozen timing runner separately with debug off.
Run testthat::test_dir("tests/testthat", package = "ledgr",
load_package = "installed", reporter = "summary") with the topic filters
below or the whole suite. At ec9d5919 use the 24 changed topic files.
At activation the 33-topic check passed 5,106 expectations and the
final focused check passed 2,054 across ten topics. These runs overlap.
The latter covered candidate-evidence, promotion-commit-and-audit,
strategy-provenance, strategy-reproducibility, fills-and-sweep-restoration,
walk-forward-fold-lifecycle, execution-entry-points, verification-store-and-codebase-gates,
event-staging-and-parallel-sweeps and persistence-run-discovery.

### Controls and changed expectations

- LDG-3377, SR6 and the test conversion ruling. The corrected inventory
  in `corpus-85-r4.csv` includes the 38 external observers and eight
  direct option controls, one shared case. See the test-only diff at
  `ec9d5919` for the individual replacements. An ordinary condition
  now carries the same fields to a calling handler in the test. Named
  restart markers select the same failed attempt, interrupt or reasons.
  These test signals are outside the reproducibility promise. The ticket's
  eight locations retain the same decisions, retry and comparison checks.
  The original forbidden forms remain negative examples in the strategy
  topics. The 24 affected topics passed 3,980 expectations on the old
  public path. `tools/debug-comparison.R --lib=<library>` matched all
  57 outputs of 12 workloads there and after activation.
- SR1–SR6 and S9. A captured plan, date, threshold or target formerly
  read through an enclosing frame now fails admission. See the activation
  diff for helper-workloads, fold-core, compiled-accounting, provider
  timing, valuation and walk-forward lifecycle. The same values now
  travel via params or literal local assignments. Context inspection
  checks private access refusal at construction and separately exercises
  the original function at the fold boundary. The two worker fixtures
  carry admission and the strategy digest. The string callback now uses
  a function value. Preflight and reproducibility assert the new tier,
  provider, refusal class and remedy at the earlier boundary. Keep
  workspace, shadowing, active and lazy bindings as adverse controls.
- S3, S6, S11 and S16. In strategy-provenance the deliberately wrong
  source hash still fails. Parser controls now update the other identity
  copies together to reach the parser. Non-function text never executes.
  In candidate-evidence a damaged session now refuses at extraction.
  Independently damage an extracted row for the original promotion
  refusal, with no new run. Promotion and discovery tests distinguish
  text hash from effective identity. Store fixtures exercise current and
  stale markers without translating old records.
- Run `tools/render-vignettes-gfm.R` on the indicators, leakage,
  reproducibility and strategy-authoring-tools QMDs. The examples keep
  the captured threshold refusal and pass it explicitly, qualify the
  masked operation and describe preflight as advice and enforced checks
  for trusted research code. Inspect before trusting. No sandbox,
  transitive environment lock or automatic replay guarantee.

### Public checks

- `economics.R candidate` matches the pre-switch normalized record in
  `economics.txt`, including diagnostics, cash, positions, ledger,
  fills, trades, returns, availability and completion. Deliberate
  changes to the economics fail. On 10 through 18, LONG one, LONG two
  and FLAT end at 1,007, 1,014 and 1,000. See strategy-provenance for
  alternating live wrappers, the trading default, no-op repeat, conflict,
  mapping tamper, three directions, exact quantities and eligibility.
- `activation.R` removes the author script and starts a clean recipient.
  Unqualified stats lag buys two, qualified dplyr lag buys one. Reject
  the masked and lossy forms. Keep the earlier binding after redefinition,
  trade the exact expression and the signal, check serial and worker
  economics and re-admit the recovered functions with the same digest.
  Run `providers.R nnet` and `providers.R mgcv` in separate processes.
  `models.R` contrasts implicit and explicit model settings, missing
  data, digits, radix order, literal quotation and interpolation.
- `entries.R` counts one prepare, parse and identity at construction.
  One parent check and requirement check per entry for one and eight
  rows and for both calls to the same ID. Each worker checks once at
  two and eight rows. With one recorded dplyr version changed to 0.0.0
  both workers enter verification and neither executes a candidate.
  `versions.R` independently forces eight serial and recovery refusals
  and compares seven tables before and after.
- LDG-3378. The candidate-evidence topic derives the draw independently
  from canonical bytes. Vary master seed, fold, window and the strategy
  and feature parameter hashes separately. Vary execution assumptions
  at fixed coordinates. Check seeded and unseeded markers on extraction
  and promotion. Run `draws.R`. Eight different
  sessions and strategy hashes produced the same first test seed
  600280818 for fixed coordinates, including a simulated direct version
  change and separate LONG, FLAT and SHORT quantity changes. Substituting
  another strategy's linked run failed on reopen and extraction. A valid
  repeat reached fold evaluation. Missing and stale candidate seed
  markers refused before the first fold.

### Seven shapes and macro rule 17, amended

1. **One-row frame per element, bound at the end.** Admission carries
   one sealed object. No new market or candidate row assembly.
2. **Full-table subset inside a loop over ids.** Look up the run,
   session or promotion by key. No new scan per instrument or pulse.
3. **Per-element parsing or formatting where a vectorised call exists.**
   Parse the definition at admission and at explicit recovery. Validate
   providers and versions at entry, outside the fold.
4. **Per-row JSON on repetitive strings.** Store readable evidence on
   the parent. Keep compact candidate evidence and decode distinct
   plans together. No new per-pulse JSON.
5. **Work computed and discarded, or recomputed on every call.** Reuse
   prepared code across the grid. Check the executing process anew.
   Verify stored evidence before reuse. No source work inside a pulse.
6. **Quadratic validators.** Nine fixed components, direct provider and
   package sets, keyed checks and grouped plan validation. No new
   pairwise comparison of rows.
7. **Scalar writes into an environment-held vector.** The sealed
   environment holds immutable admission data. No new pulse state.

The shared fold, instruments, event buffers and accounting are unchanged.
No extra execution mode or compiled stage. Rule 5 is unchanged. The
experiment store advances from 130 to 131 with no old-format reader.

### Timing attempt 1

Use the unchanged `dev/bench/timing` scripts, protocol
`protocols/cut52-helpers-1` and record
`records/cut52-helpers-1/ws86-activation/attempt-1`. Run
`runner.R --protocol=<protocol> --base=19c05266c99693b8524e58fd34af0d61e86d17bb --candidate=36d210b8788d0bac894b7df150a9f7342d174f5b --label=ws86-activation --cells=<WS86 list in protocol.md>`.
Then `check.R --protocol=<protocol> --record=<record>` and
`exchange.R --window=86 --record=<record> --aa-record=<calibration/attempt-1> --candidate=<full candidate SHA>`.
Windows i9-12900K, High performance, 0xFFFF. All 408 slots completed,
12 alternating pairs per operation. The shared checker failed on the
500 by 1,260 fold. The exchange script correctly refused to write
verdicts. No retry and no substitution for a passing gate. The following
ratios above one are diagnostic medians from raw.csv compared with
limits.csv, not exchange verdicts.

| Operation | Candidate / base | Frozen ceiling |
| --- | ---: | ---: |
| fold_10x7200 | 1.00605749 | 1.00646578 |
| fold_500x1260 | 1.02341084 | 1.00493846 |
| sweep1_plain | 1.00195143 | 1.00794818 |
| sweep2_plain | 1.00674781 | 1.01311066 |
| save_plain | 1.00076474 | 1.02000000 |

The wide fold median was 2.867399 s versus 2.801806 s per two
executions. The corresponding whole run ratio of 0.97954145 cannot
offset it. The outer bound is 1.02. No speed claim. In 9 of 12 pairs the wide fold was slower.
Host samples before slots show median CPU utilisation 7% and maximum
68% here versus 4% and 26% at calibration. These samples do not locate
contention within a fold. The cause remains open.

The maintainer amended Cut 52 on 2026-12-22. Retain the failed attempt,
with no retry. LDG-3385 must revisit these five paths on the full WS90
window in quiet conditions, including any persisting wide-fold slowdown.
Full performance and H1 memory checks are due at cut close. Scratch
preparation supplies no resource verdict. The 19c05266 build verified
cold with the same family and corporate action censuses as the Cut 51
reference, but a different rule-5 root. The historical pin check stopped
preparation before a candidate build or H1 trial. Reconcile the rule-5
inputs and require matching roots between the actual arms at LDG-3385.
Intermediate review retains the correctness, call count and architecture
checks above.

### Matched operations and storage after review

Run `counts.R <output.csv>` in two fresh sessions with debug off, first
with the installed 19c05266 library, then 36d210b8. The baseline matched
every operation, name and count in `counts-base.csv`. See `counts-86.csv`
for the candidate. A removed function has no row. These are parent
counts. See `entries.R` for the worker checks and the rejection control.
The times are descriptive milliseconds per operation from the preserved
attempt, median seconds times 1,000 divided by the matrix batch size.
The counters ran separately. No new timing attempt.

| Path | Base ms | WS86 ms | Observed calls for one operation |
| --- | ---: | ---: | --- |
| Preflight | 1.8151 | 1.0170 | One public preflight each. One prepare and parse on the candidate. |
| Construction | 57.4229 | 50.6241 | One admission. Snapshot connections 4 to 2, marker reads 6 to 4. |
| Fresh run | 431.7457 | 409.1280 | Two preflights and one fingerprint replaced by one entry check. |
| Same ID | 26.2862 | 25.8580 | One preflight and one fingerprint replaced by one entry check. |
| Eight serial rows | 384.6312 | 385.3818 | Two preflights to one entry check, signature calls 10 to 0. |
| Eight rows, two workers | 1121.0410 | 1128.6056 | Two parent preflights to one check, signature calls 2 to 0. |
| Save | 92.3246 | 92.3952 | Risk validations 18 to 2. One parent identity and eight row checks. |
| Reopen and select | 90.9962 | 64.3500 | Marker reads 4 to 1. Open checks eight rows, selection checks one candidate. |
| Promotion | 455.1588 | 431.2292 | Three preflights and one fingerprint to one entry and one candidate check. |
| Walk-forward | 806.1344 | 794.5750 | Five preflights and two fingerprints to three checks, session, train sweep and test run. |
| Inspection | 27.5182 | 26.5208 | Two marker reads to one, one identity verification, zero definition parses. |
| Trusted recovery | 29.6114 | 27.8422 | Two marker reads to one. One parse and build, two requirement and provider checks including reanalysis. |

Same-ID reuse adds one stored strategy fetch. Save, open, selection,
inspection and trusted recovery each add one config JSON read. Construction
and trusted recovery each add one signature check. These additions count
even on paths whose observed median fell.

The combined selection clock includes reopening. The counters separate
them. A selected row has to stand alone. It repeats nine component
hashes and the aggregate, while only the parent stores readable code.
For eight rows, UTF-8 bytes in `sweep_candidates.provenance_json`
rose from 6,440 to 13,144, up 838 per row. The two new `sweeps` fields
add 1,186 bytes once. These are logical field sizes before compression,
excluding database allocation. Rerunning the base projection with no
such fields gave zero. Counts document the tradeoffs. They do not prove
a timing offset. Investigate the slower cells under LDG-3385.

### Full suite and fixture changes

The first debug suite used the 36d210b8 R sources but omitted `data/`
from the scratch install. It reported eleven failures and errors in four
topics. One was a missing shipped dataset. Reinstalling with `data/`
restored it. The other ten exposed stale format references. The accepted
LDG-3377 switch requires store 131 and saved sweep 8. Retain the old,
future, malformed and bad-fingerprint checks on external attachment,
the invalid risk row, promotion economics and the old sweep refusal.
The two constructors now match all 3,026 catalogue properties from
the independently amended schema-130 reference. See the fixture's
`PROVENANCE.md` at 4d26fe83. The corrected format and demo topics passed
313 expectations, external attachment and risk transformation 125.

A fresh full run of all 77 topics passed 10,513 expectations with zero
failures, errors, warnings or skips. Windows R 4.6.1, installed product
36d210b8. The rerun began at 4d26fe83. During the run the two stale
version controls in snapshot-open-and-trust and target-risk-transformation
were corrected before testthat reached those topics. Both also passed
separately. Commit 014c67b0 contains those edits. Its R source changes
are roxygen comments only.
Use `git archive` at the product pin with DESCRIPTION, NAMESPACE, R,
src, man, inst/testdata and data, then `R CMD INSTALL --no-docs --no-html
--no-multiarch -l <library> <unpacked>`. Set R_LIBS to that library and
LEDGR_INTERNAL_DEBUG=1 before Rscript --vanilla from the project root.
Run the test_dir command above without a filter. Aggregate the passed,
failed, skipped, warning and error columns of as.data.frame(result).

Roxygen2 8.1.1 regenerated the three affected help files in scratch.
They match after normalizing line endings and trailing blank lines.
`Rscript --vanilla tools/render-vignettes-gfm.R --check vignettes/leakage.qmd vignettes/research-to-production.qmd vignettes/reproducibility.qmd`
verified all three articles. The report-only governance scan processed
the amended packet. It reports repository-wide structural drift against
its historical baseline. The WS86 result makes no release check claim.

## WS87 inspection and promotion, 2026-12-22

Product and tests at `c1054692`, base `83e3c20e`. Windows R 4.6.1.
Use the WS86 installed-arm commands from the package root with the
candidate first in R_LIBS. Set LEDGR_INTERNAL_DEBUG=1 before loading.
The eight topics candidate-evidence, execution-and-feature-identity,
fills-and-sweep-restoration, persistence-run-discovery,
promotion-commit-and-audit, strategy-provenance, strategy-reproducibility
and verification-store-and-codebase-gates passed 1,829 expectations.
Both that run and the subsequent 310-expectation promotion and
provenance run used the same installed executable code as c1054692.
The latter added the real interrupt and scheduled retry test. The final
condition reference was a help-only edit. These counts overlap.

- In four fresh installed processes run `Rscript --vanilla handoff.R <dir> write`,
  then `read`, `repeat` and `ascii` with the same initially empty absolute scratch
  directory. Use LC_ALL=English_United States.utf8 for the first three
  and LC_ALL=C for the fourth. The script creates disposable 1.0 and 2.0
  research packages in that directory. Only the closed DuckDB file is
  moved. A separate local RDS supplies an already constructed experiment
  for the missing-B check. No installed research package is needed.
- The recipient opened eleven saved sweeps before any committed run.
  Inspection, printing, ordering and selection made zero calls to all six
  traced boundaries (parse, build, requirements, providers, strategy call,
  fold). Markers for script evaluation, function execution and package load
  stayed absent. Missing package and invalid provider refused before parse.
  Three hash-valid bad definitions reached parse and none reached build.
  The source call was rejected and its script ran only as a positive control.
  Both readers recovered the stored marker function without firing it.
  The ordinary, signal and non-ASCII cases reproduced text, records and
  digest. In C both readers inspected UTF-8 data and recovered ASCII,
  refusing trusted non-ASCII with the encoding condition.
- Before the UTF-8 correction, the author's unmarked native text and
  DuckDB's marked text had identical bytes but different serialized hashes.
  Marking before admission fixes both stores. This changes the source hash,
  effective digest and derived keys for affected definitions. ASCII identity,
  schema 131, sweep 8, promotion v4 and the seed rule stand. No old reader.
- Promotion checked equality, both directions across an empty package set,
  provider-only and version-only changes, missing A and missing B.
  Each fresh success called the fold once, parsed and built no strategy,
  retained the selected seed and recorded both identities. Version 2.0
  filled four units where 1.0 had selected two. Only the supplied package
  ran. The topic checks also isolate wrapper quantities with no parent,
  a changed schedule, different selection views and notes, unaudited
  terminal evidence and a failed audit write. A damaged DONE completion
  with an equal audit returned successfully before LDG-3380. It now refuses.
- Run `inert.R`, `versions.R` and `economics.R candidate`. The stored-path
  control, eight version refusals, five negative controls and frozen economic
  records passed. Before review, with debug off, `counts.R <scratch.csv>` reproduced
  `counts-86.csv` byte for byte. `tools/debug-comparison.R --lib=<lib>`
  matched 57 outputs across 12 workloads. No formal timing or H1 attempt.
  The existing failed timing record stays open under LDG-3385.

### Seven shapes and amended rule 17

1. No frame per element. One parent record supplies source and schedule.
2. No subset inside an ID loop. A repeated DONE promotion verifies its
   completion against declared sessions or one distinct bar axis query.
3. No new per-element parsing. Only explicit trust parses one definition.
   Printing escapes controls in the source as a vector.
4. No new row JSON. The new reader does not open candidate, return or
   trade tables. Sweep reopen shares the same parent checks.
5. The DONE check adds calendar work on audited repeats because the runner
   returns early there. It reads no price planes. Fresh promotion and
   ordinary run repeats do not enter this check. Account for repeat
   promotion separately at cut close if measuring this added work.
6. No new pairwise validator. Schedule, parameters and selection checks
   compare stored records directly.
7. No writes into environment-held vectors. No pulse or fill change,
   new mode, worker change, compiled path or new runtime dependency.

### WS87 correction 1

Against c1054692 the only executable changes add two lines to signal
printing and align the labels. Both topic files passed with 312 expectations on the corrected
install. The normal package build including vignettes and R CMD check
--no-tests --no-manual --no-build-vignettes passed on the pre-review
product. The earlier build omitting vignettes produced two missing-doc
warnings. Tests ran separately. The initial full suite on an intermediate
install saw the two new failures for UTF-8 and changed parameters. The
topic runs on c1054692 and this correction include both fixes.

Use the four handoff commands above. On the moved store the read process
repeated inspection, ordering, selection and promotion with the research
package installed but unloaded. No hook or namespace appeared until
constructing the experiment with that package. Each promotion checked
requirements once. The repeat process recreated both selections (one
originally in memory, one from disk) using the saved ID and the same
sort. Both preserved the entire audit including timestamp and rechecked
admission with no fold. The escaped source control includes C1.

Run the extended `counts.R <scratch.csv>` with debug off. Compare with
[counts-87.csv](counts-87.csv). All shared cells agree with counts-86.
The two sweep reads parsed zero and one definitions respectively.
Audited repeat checked one execution admission, one bar axis and one
completion, with zero folds. It serialized nine summary records (one
selection plus eight rows). This inherited per-row work scales with the
selection view. Include it and the new clock check in LDG-3385 attribution
for repeated promotion, outside the frozen cells.

For the identity control, on the installed WS86 arm run an ordinary
strategy containing the literal `"caf\u00e9"` in a native UTF-8 session
and close the file. Both that arm and WS87 reject inspection of the
WS86 record with ledgr_strategy_hash_mismatch. On WS87 the same ID
and function refuse with ledgr_run_hash_mismatch. The handoff proves
the repaired writer's round trip. No old-format fallback.

### WS87 closing checks

The second all-topic attempt used the c1054692 install and picked up
two new signal display expectations during the run. Only those two
failed. The clean run kept the 121c1123 product and tests together.
Windows R 4.6.1, debug on, installed package, 77 topics, 10597
expectations passed with no failures, errors, warnings or skips.
Run from the package root with the installed arm first in R_LIBS.

```r
library(ledgr)
x <- testthat::test_dir("tests/testthat", package = "ledgr",
                        load_package = "installed", reporter = "summary",
                        stop_on_failure = TRUE)
colSums(as.data.frame(x)[c("passed", "failed", "skipped", "warning", "error")])
```

On the corrected install the four handoff processes passed. Run the
repeat again with `Rscript --vanilla -e "options(warn=2); source('handoff.R')" <dir> repeat`.
Both equal selections passed with warnings as errors. Regenerated
`vignettes/reproducibility.md` and passed
`Rscript --vanilla tools/render-vignettes-gfm.R --check vignettes/reproducibility.qmd`.
On the corrected product, `R CMD build --no-build-vignettes` followed by
`R CMD check --no-tests --no-manual --no-build-vignettes --ignore-vignettes`
returned Status OK, including examples. The earlier normal build
covered packaged vignettes. No timing or memory verdict at WS87.

## WS88 publication and repair (LDG-3381)

Windows, R 4.6.1, installed candidate against fc18de5c. Run from the
checkout with the installed library first in R_LIBS. Set
LEDGR_INTERNAL_DEBUG=1 before loading ledgr except for counts.R (0).
The old install refused the new first-stop case and left an interrupted
run unpublished. The installed candidate passed the three topics below
with 541 expectations and zero failures, warnings, errors or skips.

```r
x <- testthat::test_dir("tests/testthat", package = "ledgr",
  filter = "state-reconstruction|persistence-completion-evidence|persistence-telemetry-and-recovery",
  load_package = "installed", reporter = "summary", stop_on_failure = TRUE)
colSums(as.data.frame(x)[c("passed", "failed", "skipped", "warning", "error")])
```

The tests cover FAILED and RUNNING, first and later valuation stops,
a later fill, a scheduled crash through the writer, terminal repair,
reconnect, missing and contradictory proof, caller transactions and
failure at commit after observing all three writes. The two entry points
reject a stop at the wrong pulse without changing the prior error.
A singleton list and mixed integer/double list exercise exact identity.
At fe318121 the reader used the stored canonical parameter blocks.
Correction 1 below supersedes that approach. A separate two-feature run
(SMA and returns, mixed integer/string list) recovered identical equity.
No identity, format, dependency or execution change.

Run these in separate installed processes. Use a new empty directory
for the two publication commands and a scratch CSV for counts.

```text
Rscript --vanilla dev/bench/v0_2_3_cut52_helpers/handoff.R <dir> publish-write
Rscript --vanilla dev/bench/v0_2_3_cut52_helpers/handoff.R <dir> publish-read
Rscript --vanilla dev/bench/v0_2_3_cut51_portability/recovery.R
Rscript --vanilla dev/bench/v0_2_3_cut52_helpers/economics.R candidate
Rscript --vanilla dev/bench/v0_2_3_cut52_helpers/versions.R
Rscript --vanilla tools/debug-comparison.R --lib=<library>
Rscript --vanilla dev/bench/v0_2_3_cut52_helpers/counts.R <output.csv>
```

Both handoff processes passed. Only the closed DuckDB moved. The reader
had no author package and its load hook never fired. Eight calls covered
three publications, three equal repairs and two deleted nonempty curves.
Each took one transaction, one root computation and one completion check.
Only publication committed a prefix and wrote status. The three
publications and the empty repair verified config identity. Six populated
calls replayed accounting once each. Zero strategy parses, builds,
requirement checks, provider checks, calls, folds or ledgr clocks.
The Cut 51 probe observed four hashes, zero equal writes, one repair and
equity 1001 despite a concurrent close change to 42. Economics matched
economics.txt, all eight version refusals held, and debug off/on matched
57 outputs across 12 workloads. All 816 count rows match counts-87.csv
after normalizing line endings.

### Seven shapes and amended rule 17

1. **One-row frame per element, bound at the end.** Removed the separate
   pulse replay. Assemble a single curve from indexed accounting vectors.
2. **Full-table subset inside a loop over ids.** Read ordered events once
   and align marks on the run axis. Scope evidence queries by run ID.
3. **Per-element parsing or formatting where a vectorised call exists.**
   Match timestamp vectors and format only the public result.
4. **Per-row JSON on repetitive strings.** One registered config per
   proof. The preliminary read selects the attachment outside the transaction.
5. **Work computed and discarded, or recomputed on every call.** The
   fresh root and binding recheck are required even on a warm handle.
   Publication skips feature preparation. Empty prefixes skip mark planes
   and accounting. Schedule counts allow reopening after lost telemetry.
6. **Quadratic validators.** One stopped slice and direct bounds checks.
   No pairwise comparisons or repeated history searches.
7. **Scalar writes into an environment-held vector.** No new such writes.
   No new work per pulse or fill, compiled path, worker change or second
   engine. Existing execution admission still precedes a live retry.

Regenerated the two help topics and the experiment-store article.
`Rscript --vanilla tools/render-vignettes-gfm.R --check vignettes/experiment-store.qmd`
passed. The 2026-12-22 amendment reserves timing and H1 for LDG-3385.
The earlier wide-fold and H1 questions remain open.

### WS88 correction 1

The initial implementation was fe318121. Its full installed debug suite
passed 10,693 expectations across 77 topics. The package check with the
WS87 flags passed, including examples. The independent review and an
additional split-store probe then found two gaps.

- The custom indicator in test-state-reconstruction.R admitted a mixed
  list. On fe318121 both entries raised ledgr_run_hash_mismatch. Preserve
  singleton and mixed arrays across the whole config when decoding would
  change bytes. Verify the exact bytes and use config_hash() as written.
  The witness also checks quoted brackets, nested lists and a numeric
  type-only change to the stored array. No change to writers or identity.
  The test indicator receives the full params list as its second argument.
- With a committed RUNNING row, moving the external source away before a
  live retry changed the row to FAILED in registration on fe318121.
  At 8f0055a0 the routing read preceded attachment and prevented this write. A
  fresh connection saw the unchanged store. Correction 2 below restores
  the Cut 51 live admission rule after the full suite caught this change.

Run `Rscript --vanilla dev/bench/v0_2_3_cut52_helpers/retry-counts.R`
from the root on each installed arm, debug off. Use the same plain
10 by 252 book, seed 42, goal 1, warm handle, FAILED status, committed
DONE proof and deleted equity. Count only the live retry. All three
matched their original equity exactly. A dash means no such function.

| Calls | 19c05266 | WS87 (121c1123) | WS88 corrected |
| --- | ---: | ---: | ---: |
| prove_source / snapshot_hash | 1 / 0 | 1 / 0 | 2 / 1 |
| store_assert_current | 18 | 18 | 19 |
| store_transaction | 0 | 0 | 1 |
| run_completion_read / run_completion_validate | 1 / 1 | 1 / 1 | 2 / 1 |
| strategy_preflight / strategy_check | 1 / – | 0 / 1 | 0 / 1 |
| strategy_extract_fetch / feature_defs_from_config | 0 / 1 | 1 / 1 | 2 / 0 |
| run_terminal_recovery_equity / check_publication_config | 1 / – | 1 / – | – / 1 |
| replay_accounting_events / run_equity_prefix_commit | 1 / 1 | 1 / 1 | 1 / 1 |
| publish_status / time_now | – / 6 | – / 6 | 1 / 1 |
| fold_envelope / call_strategy_fn | 0 / 0 | 0 / 0 | 0 / 0 |

Counts of named helpers describe the call path. The earlier implementation
owned its transaction inside prefix commit. The live retry still starts
the runner clock. The store-only path starts none. Attribute the extra
proof, marker, completion and strategy evidence reads separately at
LDG-3385. Registration can hit the warm cache. Publication always proves
the root again inside its transaction. The new list walk is limited to
lossy config reads and has no per-pulse or per-event work. The seven
shapes and rule 17 assessment above otherwise stands.

Repeating the topic command with
`|persistence-fold-evidence|persistence-run-discovery` appended to its
filter passed 1,026 expectations on the corrected install. The first
draft of the new test incorrectly indexed the whole params argument as
the levels vector. Corrected the callback to use params$levels and kept
the mixed values, both entry points and the negative control. Reran the
WS88 installed handoff, counts, economics, version refusals, Cut 51
recovery and debug comparison above with the same results. Both installs
passed `R CMD build --no-build-vignettes` followed by
`R CMD check --no-tests --no-manual --no-build-vignettes --ignore-vignettes`
including examples. Tests and the changed article ran separately.

### WS88 correction 2

The focused review passed 8f0055a0, but its registration guard change
broke three existing expectations in test-persistence-run-lifecycle.R.
The unchanged Cut 51 cases at lines 86 and 171 deliberately retain
completion under RUNNING. A failed or interrupted source proof in live
admission must record FAILED. The WS88 no-write rule covers the shared
publication transaction and the entire store-only call. It does not
replace the earlier live admission rule (contracts.md, contract-persistence-run-lifecycle,
LDG-3368 and S15). Restored the registration and runner files from
fe318121. The live retry still checks completion after admission and
before the attempt guard. Kept the F1 and F2 corrections.

The new split test at 8f0055a0 had expected the store-only refusal rule
during live registration too. Kept the missing file, RUNNING status,
old error and whole-store comparison. Check the store-only refusal first
and compare every row unchanged. Then verify that live admission records
FAILED and the missing-source error, compare every other field and row
unchanged and restore the file. The same retry then publishes DONE.
Neither existing Cut 51 test changed. The in-flight suite on 8f0055a0
also picked up the new split assertions against the superseded binary.
Its result is diagnostic only.

On a separate corrected install, append `|persistence-run-lifecycle`
to the correction 1 topic filter. All 1,148 expectations passed. The
live retry counts above matched again, as did economics, both handoff
processes, version refusals, shared counts and Cut 51 recovery. No new
work on the pulse path. The final clean suite is recorded in tickets.yml.

## WS89 declared helpers (LDG-3382 and LDG-3383)

Run from the root with R 4.6.1 and the installed library first in R_LIBS.
Use debug on for correctness unless specified. Each command is a separate
`Rscript --vanilla` process. Here B denotes this folder.

- `B/composition.R write <empty-dir>`, then `B/composition.R read <same-dir>`.
  The writer sources a disposable copy of the research exercise with source
  retention and removes it. Two strategies each reuse the transition and
  Schur pairs. The frozen ordinary functions and the first compositions
  have identical source. The second callers have independent inlined
  controls. Both trade in both directions. Multiplying one instrument's
  OHLC after pulse 35 by 1.5 preserves all 140 earlier decision rows per
  caller and changes later Schur targets. History comes through the public
  pulse API. No extra fold, script lookup or method discovery.
- For both first callers, compare equity, fills, ledger, diagnostics, trades,
  returns, availability and completion exactly after verifying and removing
  run/event IDs. Compare fresh IDs, DONE repeats, FAILED publication repair,
  one and two workers, both candidate promotions, saved selection and
  promotion, and each walk-forward test run. The sweep itself retains
  summary metrics. Compare those directly and obtain full records through
  promotion. From the moved database the reader recovers each run and saved
  sweep without author code, re-admits with the same digest and reproduces
  the full records. Scratch RDS files are independent comparison results.
- `B/expressions.R` repeats four pairs with helpers, including explicit
  contrasts and base quotation. Both interpolations, splice, supplied
  where, explicit global and masked formula calls, rebound and listed
  quotation heads refuse unsafe arguments. A formula provider survives
  recovery. A missing column fails the run with zero active binding reads.
  `B/economics.R candidate`, `B/versions.R` and Cut 51 `recovery.R` pass.
  Debug off `B/counts.R <output.csv>` matches all 816 records in counts-87
  after line ending normalization. Debug comparison matches 57 outputs
  across 12 workloads.
- `B/corpus.R <source> <csv> base|public`, using installed 19c05266 for base,
  then `B/classify.R <old> <new> <delta> B/corpus-85.csv` on the 588 pin.
  Tests 402/12/105, vignettes 51/4/7, research 7/0/0 (tiers 1/2/3).
  Same 47 hazards including eight getOption and one documented sapply limit.
  On the correction 1 inventory of 788 inputs, installed WS88 and WS89 public reports agree
  byte for byte. Tests 558/22/138 plus one intentional missing-package
  refusal, vignettes 54/4/4, research 7/0/0. No new refusal relative to
  WS88. Against 19c05266 on this same tree, 58 additional Tier 3 cases
  comprise the vignette capture, three wrapper controls, one lossy source
  and 53 reproducibility controls (21 ambient, 13 uncertain locals, 11
  dynamic lookups and eight other capture, forbidden or private probes).
  All 24 direct ambient reasons remain in strategy tests, including 19
  getOption and one options. The inventory isolates literals without
  lists. The live tests above cover the actual masks, models and bundles.
- `B/helper-locale.R` in English_United States.utf8 and C accepts ASCII
  twice and refuses the non-ASCII helper in C. Separate finding for the
  maintainer, outside strategy scope. The same escaped literal in an
  ordinary function body yields UTF-8 bytes 195/169 versus ASCII
  `<U+00E9>` and fingerprints e156a40e versus 2bffa41b. This can change
  feature and indicator identity across locales. The shared deparse feeds
  R/determinism.R:52-61,78,153-168 through function-valued parameters,
  captures and direct function bodies. See R/features-engine.R:132-148,
  R/feature-alias-map.R:46-73, R/indicator.R:290-308 and
  R/indicator-adapters.R:43-60. No changes to those identities here.

### Targeted costs and amended rule 17

`B/helper-cost.R base|candidate` and `B/helper-profile.R base|candidate`
with debug off, 19c05266 versus the first installed WS89 build. Same
ordinary references on both arms. Candidate pair and eight hold code,
identity, requirements and serialized size fixed. Six unused entries
mention digest. Seven alternating warm batches, median process CPU
microseconds per operation. Delta is the median paired eight less pair.
The host also ran tests. These are exploratory costs, with no speed verdict.

| Shape and operation | Pin ordinary | WS89 ordinary | Pair | Eight | Delta |
| --- | ---: | ---: | ---: | ---: | ---: |
| Transition preflight | 4250 | 1750 | 5750 | 6000 | 750 |
| Construction | 77083 | 67500 | 72083 | 72083 | 0 |
| Strategy call | 5.5 | 7 | 8 | 7 | -1 |
| Serialize experiment payload | 25 | 16.67 | 25 | 16.67 | -8.33 |
| Schur preflight | 7750 | 3750 | 10250 | 10500 | 250 |
| Construction | 78333 | 70833 | 79167 | 75833 | -2917 |
| Strategy call | 750 | 700 | 675 | 675 | 25 |
| Serialize experiment payload | 58.33 | 241.67 | 241.67 | 233.33 | -8.33 |

Transition function / worker experiment bytes are 5229/8118 on the pin,
1024/8247 ordinary and 1248/8474 composed. Schur is 14469/17358,
31249/40580 and 31462/40809. Candidate source plus identity JSON bytes
are 1384 to 1392 and 2046 to 2054. Measure the actual
`ledgr_sweep_exp_payload` before dispatch, excluding the other task fields,
socket costs and worker work. The separate profile found 5.38 versus
6.68 us per transition call, concentrated in move_book, limit_step and
context access. Schur serialization took 58.13 versus 149.38 us.
The ordinary candidate carries four verified ledgr exports and admission
evidence. The pair adds just 229 bytes. No new lookups in the fold.
Isolated SR7 declaration checks cost 180 versus 340 us for two and
eight entries, largely source normalization. The final implementation
checks for shared scopes against distinct environments only. Its repeat
measured 180 and 305 us, an incremental 125 us. Retain the
slower observations for LDG-3385 along with the WS86 wide-fold failure and
H1 question. The measurement amendment leaves the formal gates open.

### Seven shapes and amended rule 17

1. **One-row frame per element, bound at the end.** No new data frames.
   Construct language objects once at admission.
2. **Full-table subset inside a loop over ids.** No table scans. Index the
   short author list by name.
3. **Per-element parsing or formatting where a vectorised call exists.**
   Parse each reachable definition once and check the whole block once.
   Only trusted recovery parses stored text.
4. **Per-row JSON on repetitive strings.** Keep one parent record and
   compact candidate components. No new per-row JSON.
5. **Work computed and discarded, or recomputed on every call.** Cache
   each lexical analysis and completed subtree. Revisit failed paths for
   diagnostics. Recheck at construction. The ordinary R block creates
   local functions at invocation as in the pinned reference.
6. **Quadratic validators.** No growing-data pair comparisons. SR7 requires
   each distinct author scope against all listed names, even unused. Batch
   the name lookup per scope. The cost scales with code, never market rows.
7. **Scalar writes into an environment-held vector.** No new such writes on
   execution paths. Mutable graph bookkeeping is confined to admission.

**Macro rule 17 as amended.** Reviewed the diff from 46a3c374. No banned
calls added per pulse or fill. No new analysis, package resolution,
fingerprinting, parsing or wrapping on those paths. No change to the fold
call graph, engine count, worker branches, compiled code or dependencies.

### WS89 correction 1

The installed product is e2ef7c3b. No product file changed in this round.
Windows R 4.6.1, LEDGR_INTERNAL_DEBUG=1 before loading ledgr, candidate
library first. Run from the repository root in an installed session.

```r
library(ledgr)
testthat::test_dir("tests/testthat", package = "ledgr",
  load_package = "installed", reporter = "summary", stop_on_failure = TRUE)
```

All 78 topics at e2ef7c3b passed, 10,770 expectations with no warnings,
errors, skips or failures. This includes the 62-check composition topic.
The only subsequent suite change strengthens that topic. The same command
with `filter = "strategy-composition"` passes all 81 expectations. The
shifted script changes both raw source references. The stored positive,
shape and method negatives and non-discovery by dispatch pass. See
`ws89_close_review_1.md` in the packet for each test change and its authority.
`R CMD build --no-build-vignettes` then `R CMD check --no-tests --no-manual
--no-build-vignettes --ignore-vignettes` on e2ef7c3b finished OK including
examples. Repeated the expression and corpus commands after the correction.
The 788 comparison above uses these final sources. WS88 is 46a3c374.
The two-process composition check ran on the installed e2ef7c3b code.
The unchanged counts, debug, version, economics, locale and Cut 51 checks
above used the preliminary build from the same 46a3c374 base as the first
cost table, before scope deduplication and the root-default error diagnostic.

Repeated the complete targeted cost command with installed 19c05266 and
e2ef7c3b using the same settings. Byte counts were unchanged.

| Shape and operation (CPU us) | Pin ordinary | WS89 ordinary | Pair | Eight | Delta |
| --- | ---: | ---: | ---: | ---: | ---: |
| Transition preflight | 3500 | 2000 | 5500 | 6000 | 250 |
| Construction | 71667 | 65833 | 68333 | 69167 | 1667 |
| Strategy call | 5.5 | 7 | 7 | 7 | -0.5 |
| Serialize experiment payload | 25 | 16.67 | 16.67 | 16.67 | -8.33 |
| Schur preflight | 7250 | 3500 | 9750 | 10500 | 0 |
| Construction | 75417 | 67917 | 78750 | 77083 | -2500 |
| Strategy call | 675 | 700 | 700 | 700 | 0 |
| Serialize experiment payload | 58.33 | 233.33 | 233.33 | 233.33 | 8.33 |

The e2ef7c3b profile measured 7.07 us for the transition call and 155 us
for Schur serialization. Retain the Schur call reversal between batches
as well. The slower component observations remain inputs to LDG-3385.

### WS89 close after focused PASS

Using the same installed e2ef7c3b product and commands above, all six
preliminary controls were repeated. Economics matched economics.txt,
eight version refusals passed, Cut 51 recovery passed with zero equal
writes and one repair, 816 counts agreed after line ending normalization,
debug comparison matched 57 outputs across 12 workloads and the two
locale sessions produced the same guards and fingerprint difference.

The final topic run passed 83 checks. Using the ordinary admission's
canonical text made the malformed shape control independent of the text
round trip. See ws89_close_review_2.md for the discriminating fault.
Both capture pairings now have separate negatives. No product file
changed. The added ordinary positive makes 789 current inputs on the
final corpus rerun. Tests 559/22/138 plus the same intentional missing
package. Other groups, the 58 differences from the historical base,
the 24 ambient reasons and the pinned classification are unchanged.
The current WS88 and WS89 reports still agree byte for byte.

## WS90 handoff and certification, 2026-12-23

See the [final candidate evidence](#ws90-final-candidate-evidence) for
the current review. The attempts below retain their original builds,
verdicts and outstanding decisions at the time of each observation.

LDG-3384 and LDG-3385. Product pin `226135504704105d11bc15ce0f10b995aad04ef9`
against `19c05266c99693b8524e58fd34af0d61e86d17bb`. The diff from WS89
(`21121cef`) in R is roxygen only. The subsequent correction to the QMD
executes the displayed definition and writes that object into the example
script. Correction 1 below subsequently re-rendered the strategy and
reproducibility articles with changes. Installed package code, benchmark
inputs and timing protocol are unchanged. No migration, additional runtime path or dependency.

### Installed handoff

Windows R 4.6.1 and DuckDB 2.0.1. From the package root set `R_LIBS` to
the isolated installed candidate, `LEDGR_INTERNAL_DEBUG=1` before launch
and LC_ALL to English_United States.utf8 unless noted. Below B denotes
`dev/bench/v0_2_3_cut52_helpers`, P denotes its sibling
`v0_2_3_cut51_portability`. Launch each command with `Rscript --vanilla`
and a fresh scratch directory per group.

- `P/handoff.R <scratch>` with LEDGR_HANDOFF_HELPERS=0 then 1. Both
  HANDOFF_PASS. For each, bare and populated stores times original intact,
  absent, replaced by another store or invalid text. All sixteen had zero
  hits on the old path. The four bare scenarios are repeated controls.
  Only populated sender stores exercise helper composition before copying.
  Retain the path and SQL positive controls.
  The composed author removes the script before execution. Fresh recipients
  inspect, recover, compare original evidence and execute on writable copies.
- `B/handoff.R <box> write`, then read, repeat and ascii in separate sessions
  (LC_ALL=C for ascii). Thirteen saved sweeps and no run at first read.
  Verify the copy before removing the sender file. The removed helper
  script is distinct from the planted source trap. All six parse, build,
  provider, version, call and fold counters stayed zero on passive reads.
  Missing, wrong-version and unavailable dependencies, untrusted text,
  recovery, re-admission, promotion with B and repeat controls passed.
- In another box run `B/handoff.R <box> publish-write` then publish-read.
  PASS without the writer package. Composed, signal and ordinary cases
  published exactly 0, 2 and 4 equity rows respectively. No strategy work.
  Equal and damaged prefixes used the separate repair path.
- `B/second-host.R` executed both published chunks in fresh local processes.
  The sender's temporary directory disappeared before the recipient opened
  the file. The first fill at 11 and insufficient-cash reason passed on the
  copied file, and the recipient verified the strategy without trusting it.
  WS13 retains independent second-host verification using the rendered
  [instructions](../../../vignettes/experiment-store.md#check-the-copy-on-another-computer).

### Contract and architecture review

The rule groups in helper synthesis Section 11 and reproducibility Section
12 now describe the implemented behavior. Keep the decision bridge until
release closeout. WS9 owns integrated measurements, WS12 wider teaching,
WS13 independent handoff and terminal certification. Store 131 and saved
sweep 8, provenance and reproduction v3, promotion v4, walk-forward session
v2, candidate v3 and candidate seed v2 remain the sole current contracts.
Strategy identity, binding and signal mapping are v1. No further pin
changes here. Snapshot rule 5, config identity 7, pulse rule 2 and
diagnostic codec 2 are unchanged.

1. **One-row frame per element, bound at the end.** No new execution frames.
2. **Full-table subset inside a loop over ids.** No production scans added.
3. **Per-element parsing or formatting where a vectorised call exists.**
   The new parsing is confined to development probes and article chunks.
4. **Per-row JSON on repetitive strings.** No production change. Measure
   the existing selection-view serialization separately below.
5. **Work computed and discarded, or recomputed on every call.** The
   admission checks stay at entry. Repeated publication proof and stored
   evidence checks are intentional.
6. **Quadratic validators.** No additional production validator.
7. **Scalar writes into an environment-held vector.** No production writes.

**Macro rule 17 as amended.** No change to execution, hydration, fold,
worker or reader code in WS90. No analysis, wrapper construction, package
loading, digest work or JSON added per pulse. Trace hooks and profile
classification reside under dev only. No test fixture or expectation changed.

### Paired H1 resource check — FAIL

**Original protocol, retained as measured.** The commands below reproduce
the historical method only. Both failures stand. See the
[revision 2 decision](#h1-memory-protocol-decision) before any new work.

The private registration pins the same two product commits as the public
comparison, with separate adapter libraries from d51ebe63. Build W1 per
arm with `run_build.R <lib> <research-root> <input> <census> build,witness,census`.
Only aggregate results belong here. The historical mismatch is confined to
the recorded provider version (0.1.3 to 0.1.4) in family metadata. The
other nine root sections agreed. No input was edited to obtain equality.
Both current builds matched the cold-verified 19c05266 rule-5 reference.
Source fingerprints, 5,481,906 bars, 1,166 instruments, 7,213 sessions,
family, corporate action, per-instrument, construction and two witness
comparisons agree. Identity rows differ only in commit and schema (130/131).
Preparatory builds and the preliminary WS89 census are outside the trials.

From a neutral directory, set R_LIBS and LEDGR_EXT_LIB to the registered
arm libraries, debug off, High performance, inherited mask 0xFFFF. Each
Windows R 4.6.1 process used `--vanilla`. Run the corrected private
`h1/h1_launcher.R <lib> <build-state.json> <run|sweep> <new-record>`
in base/candidate, candidate/base, base/candidate order per stage.
Use `h1/h1_check.R collect <records> <aggregates>`, then
`h1/h1_check.R check <aggregates> cut28` with the current pins. All 12
processes exited successfully with matching origins, sealed input and
economics. No other R process observed. Sample target 0.2 s, effective
0.301–0.345 s, within the checker's 0.5 s ceiling. Preserve the checker
failure. The raw-byte assertion stopped at the first miss. A descriptive
pass over the same samples reported both stages and all failures below.
No further trial or change to the threshold.

| Median peak, bytes | Base | Candidate | Ratio | Result |
| --- | ---: | ---: | ---: | --- |
| Run parent working set | 1321332736 | 1394671616 | 1.0555037183306415 | pass |
| Run parent private | 1339596800 | 1516539904 | 1.1320868368750956 | FAIL |
| Sweep parent working set | 2352939008 | 2549567488 | 1.0835671810155141 | pass |
| Sweep parent private | 2584190976 | 2577563648 | 0.99743543412172331 | pass |
| Sweep tree private | 3910926336 | 4455419904 | 1.139223682887593 | FAIL |
| Sweep summed working set | 3590311936 | 3967213568 | 1.1049774055064168 | lower bound only |

Sampled run private peaks in MiB were 1484.71/1277.54/1261.39 and
1304.42/1524.63/1446.29. The separate OS lifetime private high-water
medians went the other way (1736.39 to 1694.81 MiB). Base trial 1 and
candidate trials 2 and 3 caught a late crest at samples 51, 48 and 49.
Other sampled maxima occurred at 6–15. Sampling phase matters. The
OS observation cannot replace the registered statistic.

Sweep tree peaks were 3347.16/3729.75/3747.59 and 4249.02/3740.93/4249.34
MiB. Only candidate trials 1 and 3 exceeded 4 GiB, for one sample each.
The parent held about 2458 MiB while workers simultaneously held about
1127 and 662 MiB. In candidate trial 2 the parent was essentially identical
and the workers held 662 and 619 MiB at peak. This locates the difference
in overlap with worker allocation. The samples cannot distinguish an
increased duration from a change in sampling phase or attribute an
allocation to one function. Neither observation dismisses the failure.

The invariant grew from 494,773,720 to 494,773,872 bytes. With two workers
the extra-copy fraction is 12.6511% on base and 11.1050% on candidate.
Both exceed 10%. Route the shared-memory decision to the maintainer under
[release gates](../../../inst/design/contracts.md#contract-verification-release-gates).
A 152-byte payload increase alone cannot explain the peak change. Keep WS9
transport and reader work. No shared-memory implementation in this cut.

Unrounded operation seconds in trial order (17 significant digits) from
the worker, separate from launcher elapsed time and the speed gate.

| Work | Base | Candidate | Median ratio |
| --- | --- | --- | ---: |
| Run | 12.75, 12.510000000000002, 12.470000000000001 | 12.139999999999999, 12, 12.190000000000001 | 0.97042366107114286 |
| Sweep | 15.77, 15.990000000000002, 16.059999999999999 | 15.84, 16.030000000000001, 15.91 | 0.99499687304565343 |

Run status, row counts, final equity, fill and equity hashes, both
candidate statuses, final equities and trade counts agreed. For each
arm run `reads.R <lib> <state> <out>` on a copy of run 1 and
`supplement/h1/h1_worker.R <lib> <state> sweep <out>`, then `parity.R`.
Sequential, staged and current dispatch matched within each arm including
execution seeds and reproduction keys. Across arms only strategy and
reproduction-key hashes changed as required. Supplementary elapsed seconds
were 17.56/15.06/14.87 and 17.62/15.06/15.17. These single observations
include dispatch and fresh worker setup. They cannot establish a speed
difference. The comparable two-worker cells include worker startup and
transport. Three H1 observations do not certify speed.

Read peaks in MiB (working set / private commit) sampled in the reader
process, including resident inputs. The point and history use the same
instrument after diagnostics. No inference of incremental allocation.

| Read | Rows | Base | Candidate |
| --- | ---: | ---: | ---: |
| Diagnostics | 204405 | 481.89 / 603.07 | 471.84 / 596.74 |
| One decision | 1 | 489.18 / 517.44 | 498.65 / 529.01 |
| Instrument history | 228 | 615.74 / 647.32 | 612.30 / 635.73 |

### Frozen timing and attribution

One complete attempt. Use the root, Windows 11, i9-12900K, R 4.6.1,
LEDGR_INTERNAL_DEBUG=0, High performance, inherited mask 0xFFFF and
isolated installed commits. Restore the previous power plan at exit.
Let H be `dev/bench/timing`, Q be H/protocols/cut52-helpers-1, D be
H/records/cut52-helpers-1, W be D/ws90-final/attempt-1, and BASE
and PIN the full hashes above. Run in order with `Rscript --vanilla`.

1. `H/runner.R --protocol=Q --base=BASE --candidate=PIN --label=ws90-final --cells=<third field of WS90 in Q/protocol.md>`
2. `H/check.R --protocol=Q --record=W`
3. `B/exchange.R --window=90 --record=W --aa-record=D/calibration/attempt-1 --candidate=PIN`

Shared checker PASS. The [unrounded results](../timing/records/cut52-helpers-1/ws90-final/attempt-1/verdicts.csv)
bind the calibration, attempt, protocol and bounds. All 624 slots agree
with work.txt, 12 alternating pairs per cell. The same directory retains
host and process checks, plan, exact seconds and frozen inputs. Recorded
CPU percentage median 4, max 42. No filtering, retries or changed limits.
24 TARGET, two INVESTIGATE, zero over the calibrated ceiling. No speedup
or equal-speed claim. Retain the failed WS86 record and the separate
resource failure above.

For each row below, run `B/attribution.R <cell> counts <new.csv>` on both
arms and `B/attribution.R <cell> profile <new.csv>` twice per arm in
base/candidate/base/candidate order, fresh installed sessions, same host,
power plan and mask. Use an arm library with timing_arm.txt, the same
source commitment as the gate. The development wrapper checks work.txt,
tags the measured expression and samples at 10 ms. For two-worker sweeps
it verifies daemon paths and profiles submission through collection.
Raw timing already includes startup, transfer and non-R costs. Parent and
worker stacks may overlap. [Stage and function totals](profiles-90.csv)
sum the two profiles per arm by innermost stage and inclusive function.
Counts are separate invocations. Zeros in a profile can reflect sampling.

| Cell | Ratio | Slower pairs | Profile samples base/candidate | Assessment |
| --- | ---: | ---: | ---: | --- |
| fold_10x7200 | 1.000610 | 6 | 564/554 | Within 1.006467, no confirmed regression |
| fold_500x1260 | 0.998319 | 4 | 371/371 | Earlier miss did not persist |
| sweep1_plain | 0.986361 | 2 | 440/436 | Target met |
| sweep2_plain | 0.985354 | 2 | 581/590 parent, 204/200 workers | Target met |
| save_plain | 0.985648 | 0 | 445/438 | Target met |
| fold_schur | 1.001755 | 6 | 409/413 | Within 1.004787, no confirmed regression |

- The long fold's median gap was 2.62 ms per two executions against
  across-slot population standard deviations of 54/68 ms. Both arms
  made 14,400 calls. Decision samples rose 196 to 217, including GC 1 to
  12 and pulse context 51 to 71. Strategy-call samples fell 102 to 94.
  The wide fold made 2,520 calls per arm. Publication samples stayed at
  95 and decisions moved 56 to 65, with strategy-call samples up 26 to 38
  and decision GC up 1 to 9. Fold and pulse sources did not change.
  Neither current result explains the historical 1.023411 failure.
- Schur's 5.59 ms gap per seven folds compares with 19/41 ms standard
  deviations. Both arms made 1,764 strategy calls. Decisions moved
  205 to 207 samples, including 174 to 185 on the strategy-call stack.
  The workload checks identical nested definitions and economics. No
  additional analysis or digest invocation in the isolated folds. Both
  small positive ratios split the pairs evenly and remain consistent
  with measured variation. The profiles establish no causal slowdown.
- For the ordinary sweeps, parent preflight changed from 18/8 to zero
  and entry checks to 9/4. The serial case preserved 72 candidate
  executions and 18,144 calls. Both retained one worker setup per sweep.
  For 40 saves, both verified 320 candidate identities. Forty new parent
  evidence checks accompany 2,200 versus 2,520 storage JSON calls.
  These are same-path observations, never offsets between cells.

### Separate costs and verification

Run from the root with the same installed arms, mask and power plan,
debug off, fresh processes, two alternating passes. Use `B/counts.R <csv>`
and `B/retry-counts.R` once per arm. All counts matched counts-base.csv
and counts-87.csv respectively. The eight saved provenance records used
6,440 versus 13,144 UTF-8 bytes plus 0 versus 1,186 parent bytes.

`B/audit-profile.R` profiles 8 fresh promotions, 60 same-ID promotions
and 36 warm FAILED retries per process, excluding fault injection and
result reading. All four processes returned the same work digest for
every case. Inclusive 10 ms samples summed over both processes per arm.

| Operation | Total base/candidate | Selection JSON | Bar axis | Completion read / validate | Root hash | Strategy fetch |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| Fresh | 402/385 | 5/2 | 13/5 | 0/0 and 0/0 | 0/0 | 0/0 |
| Audited repeat | 508/542 | 7/8 | 0/107 | 0/5 and 0/5 | 0/0 | 0/7 |
| Warm retry | 685/673 | 0/0 | 13/16 | 4/8 and 0/1 | 0/110 | 0/31 |

Fresh and repeated promotion serialize one selected record plus the
eight-row selection. The complete view grew from 12,984 to 20,056 bytes.
The new repeat proves the DONE clock and completion before returning
the first audit unchanged. The baseline replaced that row. The additional
axis read is material in these profiles. The maintainer
[retained these checks](repeat-diagnosis.md#maintainer-decision) and
assigned the repeated connection work to WS9a.
The warm retry now proves the source twice, hashes once, fetches strategy
evidence twice and skips feature reconstruction. Both arms publish the
same prefix once without a strategy call or fold. Counts explain the
mandatory new work. These are profiles of changed semantics, without
a calibrated repeat-promotion or FAILED-retry clock. They cannot certify
speed on those paths.

Run `B/inline.R transition` and `B/inline.R schur` for the two fixed,
scope-equivalent flat and nested examples. Check identical nonempty trade
and equity projections over 70 sessions and the selected pulse before
timing calls. Both shapes matched across arms. Each entry below gives
the two fresh processes. First construction is elapsed ms including cold
initialization. Warm values are process CPU microseconds per direct call,
medians of five alternating batches.

| Shape and arm | First nested construction | Flat | Nested |
| --- | ---: | ---: | ---: |
| Transition base | 60, 80 | 3.875, 3.625 | 4.5, 4.625 |
| Transition candidate | 80, 80 | 4.875, 4.875 | 6, 6.125 |
| Schur base | 80, 60 | 608.33, 616.67 | 616.67, 616.67 |
| Schur candidate | 110, 110 | 625, 616.67 | 625, 625 |

`B/helper-cost.R base|candidate` and `B/helper-profile.R base|candidate`
repeat WS89's warm component probes. Transition construction ms for
base ordinary, candidate ordinary and composed pair were 62.08/58.33,
54.58/51.67 and 57.50/60.00. Schur gave 66.25/63.75, 54.58/55.00 and
64.17/62.08. The separate ordinary transition call still costs more
(5.02/4.95 to 6.30/6.22 us, concentrated in move_book, limit_step and
context access). Schur serialization rose from 58.12/55.62 to
141.88/140.62 us. The payload includes the admission and four verified
ledgr exports. Transition payload bytes were 8,118/8,247/8,474, Schur
17,358/40,580/40,809 in that same three-way order. The pair added eight
stored definition and identity bytes per example. Six additional unused
helpers added no stored or payload bytes but raised isolated declaration
checks from 155/170 to 280/285 us. These costs remain real even where
the complete operations passed. The inline harness uses a different
enclosure and reports its own payload sizes. Do not mix the two.

For each of two new folders run `B/new-actions.R <mode> <folder>` with
write, inspect, trust and publish in separate processes. First post-open
elapsed ms were 150/140 for passive sweep-only inspection, 190/180 for
trusted recovery and 130/120 for empty-prefix publication. No comparable
old reader or publisher. All first-use observations are descriptive only.

### Package checks

- `roxygen2::roxygenise(<scratch-source>, roclets=c("rd","namespace"), load_code=roxygen2::load_pkgload)`.
  Only three Rd changes. No export change. The existing hand-maintained
  quarantine page was skipped. Run `tools/render-vignettes-gfm.R` on
  vignettes/strategy-authoring-tools.qmd, reproducibility.qmd and
  experiment-store.qmd. All rendered. The first debug suites caught the
  disabled script definition at test-documentation-strategy-context.R:73.
  Execute that definition, generate the script from it, remove the
  binding and source the file. The same Markdown rendered. All 50
  expectations in that topic passed after correction.
- With LEDGR_INTERNAL_DEBUG=1 before loading, `library(ledgr)` then
  `testthat::test_dir("tests/testthat", package="ledgr", load_package="installed", reporter="summary", stop_on_failure=TRUE)`.
  Fresh full reruns passed 10,791 expectations on Windows R 4.6.1 and
  10,790 on Ubuntu 24.04 WSL R 4.6.0 with zero warnings, failures,
  skips or errors. Installed Windows filter
  `fact-inspection-and-calendar-adapters|persistence-current-format`
  passed 313. `tools/debug-comparison.R --lib=<candidate-library>`
  matched 57 outputs across 12 workloads.
- `R CMD build --no-build-vignettes` on Windows. Both hosts checked
  the resulting tarball with `R CMD check --no-tests --no-manual --no-build-vignettes --ignore-vignettes`.
  Both Status OK including examples. Separate full debug suites above.
  The default and older WSL gate libraries had DuckDB 1.5.2 and 1.5.6,
  respectively. Use the existing Cut 47 library with DuckDB 2.0.1 after
  the isolated package library and a private en_US.UTF-8 LOCPATH. No
  dependency downgrade. The terminal certification check stays at WS13.
- `tools/governance-report.R` compared with the pre-WS90 tracked
  manifest and archived design files. Report-only, 1,607 existing
  findings. Only the line number of a portability reference moved.

### H1 attribution and outstanding decisions

Run the private `h1/attribute.R <lib> <state> <stage> <new-directory>`
with WS86_MODE=counts, then profile twice, alternating installed arms
in new sessions under the same plan and mask. These are unscored profiles,
without the gate sampler. All 12 outputs match the corresponding trial 1
on every summary field except time. Both single runs make 344 strategy
calls and one fold per process. Two preflights become one entry check.
The sweep parent performs one setup and one stage transfer per operation,
with no strategy calls. Across the two 10 ms profiles per arm, parent
samples were 1,611/1,542 for run (903/851 outside fold, 98/77 in P2)
and 2,031/2,043 for sweep (all outside fold). These profiles cannot
resolve short-lived worker peak overlap. The original memory verdict
and the 10% decision remain open. No new gate attempt authorized.

At this point WS90 also required the maintainer's cold read of the three
rendered examples. The later Cut 52 `teaching_review` amendment moves the
personal read to WS12. Technical verification stays in WS90.

### H1 memory protocol decision

**Current rule.** Use [native H1 memory counters](#native-h1-memory-counters)
for any newly authorized comparison. The following revision 2 evidence
records the earlier decision, its invalid attempt and the investigation.

The maintainer accepted [H1 memory revision 2](../../../inst/design/manual/benchmark_methodology.qmd#h1-memory-revision-2)
for new comparisons under the [release contract](../../../inst/design/contracts.md#contract-verification-release-gates).
The [allocation profiles](memory-diagnosis.md) and [phase measurements](memory-phases.md)
explain why the sampling method matters. On a single unchanged baseline
sweep trace, shifting a 320 ms clock gave peaks from 3,269 to 4,218 MiB.
The late run footprint still warrants attention. All diagnostics are unscored.

The original run parent private ratio of 1.132087 and sweep tree private
ratio of 1.139224 remain **FAIL** against 1.10. Preserve the three passes,
original records and separate 11.105% transport referral. No waiver or
new attempt. The original launcher uses the last poll for OS counters and
the checker accepts average intervals up to 0.5 s. The diagnostic monitor
tracks selected R processes only. Neither meets revision 2.

### H1 revision 2 fixture qualification

LDG-3385, Windows R 4.6.1, mirai 2.7.4 and Python 3.13.2. In the private
research repository use `experiments/v0_2_2-reference/h1/rev2` as V.
Three consecutive `python -B V/qualify.py Rscript.exe` invocations passed
with absolute paths. Replaying all six raw records from disk reproduced
the results. The shared worker parsed the H1 workload and executed only
the controlled fixtures. No W1 inputs, gate attempt or rescore.

| Three fresh processes per stage | Run | Two-worker sweep | Limit |
|---|---:|---:|---:|
| Largest median spacing, ms | 5.123 | 5.020 | 10 |
| Maximum gap including edges, ms | 6.336 | 9.414 | 20 |
| Longest read span, ms | 0.099 | 0.929 | 5 |
| Descendants observed per process | 2 | 4 | All |

Both parent counters retained the late allocation after release. Each sweep
captured 10–11 complete ticks in a 52.5–57.5 ms overlap and tracked a
non-R helper launched by a daemon. The staggered replay stayed 46.85 MiB
below the sum of separate highs. Each exercise rejected 31 adverse controls
covering stale or missing counters, membership, cadence, exit, identity,
trial order, host, economics and revision. A synthetic twelve-trial check
accepted exactly 1.10 and rejected one byte over using integer medians.

Qualification covers the private monitor and checker. The unprofiled H1
path relies on both daemons loading before staging and returning results
before teardown (R/sweep.R:198–205,352–366 and R/parallel-workers.R:197–212).
See the [first W1 attempt](#h1-revision-2-attempt-1) for the limit of
this qualification.

### H1 revision 2 attempt 1

**INVALID, no score.** The maintainer authorized one fresh comparison
after fixture qualification and the pull through `c6b0c8f3`. The first
baseline run completed, but the frozen checker refused its trace. No
candidate trial, sweep, dispatch or reader supplement ran. Preserve both
original failures and the 11.105% transport referral. No waiver or retry.

Fresh Windows R 4.6.1 installs from `19c05266` and `e4c46f11` with
separate adapter libraries from `d51ebe63`. The release amendments since
the candidate did not change package code. Before registration the lake
path guard refused preparation from scratch. Launching the same read-only
build from the research worktree into new private folders passed. Both
arms completed `run_build.R` with `build,witness,census`. Both sealed W1
stores matched the cold-verified rule-5 reference, source fingerprint,
5,481,906 bars, 1,166 instruments, 7,213 sessions and all witness and
census tables. Only the expected product commits and schemas 130/131
differed in identity. Preparation ran in parallel outside measurement.

Private registration SHA-256
`93672086aac9e23131313bfb789067d1e21e737b677bba4fa34f0b3d8a579bb1`
pins the qualified tools, driver, runtime, libraries, stores, checks,
boundaries and alternating order. From the new private record, use
`python -B driver.py register <reference> <Rscript>` then
`python -B driver.py measure` once. The latter stopped in
`check.inspect` at the gap check. Replaying that check from disk
reproduced the refusal. Raw evidence and `invalid.json` remain private.

High performance, inherited 0xFFFF, no other R process observed in
22 host scans. The parent exited 0 after the completion handshake.
Installed origins, reference economics, 8,798 fill rows and 7,213 equity
rows matched, including both file digests. Four descendants were recorded.

Of 3,358 ticks, median spacing was 5.0982 ms and the longest counter
read span was 0.6310 ms. One interval starting 16.534 s after launch
lasted **20.9998 ms** against the 20 ms maximum. The wall clock agreed
at 21.0048 ms. The two adjacent reads took 0.0664 and 0.0384 ms, with
the same two live processes. The delay fell between reads. The record
cannot distinguish scheduling, waits or observer overhead.

See the [sustained observer investigation](#sustained-observer-investigation).
A new comparison requires a separate maintainer decision and registration.

### Sustained observer investigation

The original observer reproduced a gap of **21.2138 ms** while the R
parent was sleeping. Both busy controls passed. Two further idle cases
with call timing exceeded 20 ms. In one, a requested 1 ms wait on the
Windows job completion port took 17.2312 ms within a 21.2595 ms interval.
Neither traced violation overlapped a host scan. Time inside a wait also
includes any delay before the observer resumes. The W1 trace lacks those
timestamps, so its specific cause remains unknown.

Private `experiments/v0_2_2-reference/h1/observer_probe`, Windows R 4.6.1
and Python 3.13.2, High performance, R affinity 0xFFFF. Run `probe.py`
in the recorded order, then `replay.py` on all 26 traces. The cases
lasted 32–75 seconds with an idle parent, one allocating parent, or a
parent and two mirai workers allocating concurrently. A separate 2-second
control localized an injected 25 ms pause and failed as intended.
189,673 ticks including that control. No competing R process observed.

| Synthetic observer configuration | Valid traces | Worst gap (ms) | Worst span (ms) | Median observer CPU (% of one core) |
|---|---:|---:|---:|---:|
| Original | 2/3 | 21.2138 | 0.2764 | — |
| Original with call timing | 7/9 | 21.2595 | 0.6345 | 8.82 |
| 1 ms sleep and poll | 5/5 | 19.2583 | 1.3350 | 16.83 |
| Sampling thread on one logical processor | 2/4 | 34.0540 | 5.1701 | 8.05 |
| Sampling thread one priority step above normal | 4/4 | 17.6404 | 1.2228 | 9.28 |

CPU recording began with the paired variations and covers six of the
nine traced defaults. The three variations include the same call timing.
Pinning breached both limits in the sweep. Short polling cost more CPU
and came within 0.75 ms of the gap limit. Above-normal priority kept
the original waits and passed all four cases, but its worst paired sweep
gap grew from 12.27 to 16.19 ms. These small, unequal samples cannot
establish a reliable pass rate.

The investigation initially favored testing sampling-thread priority.
Revision 3 retires that proposal. No priority change, W1 retry, memory
verdict or speed claim.

### Native H1 memory counters

The maintainer chose [revision 3](../../../inst/design/manual/benchmark_methodology.qmd#h1-memory-revision-3)
for future comparisons. Keep the four synchronized parent lifetime peaks.
Use Windows `PeakJobMemoryUsed` for the sweep and its arm median for the
extra-copy referral. The native job peak survives worker exit. It measures
commit charged to the job and carries no timestamp or breakdown by process.
Keep working-set samples for context only. Shared pages can be counted
twice there and can be absent from the job commit charge.

Private `experiments/v0_2_2-reference/h1/rev3`, Windows x64 Python 3.13.2,
R 4.6.1, mirai 2.7.4 and DuckDB 2.0.1. Three consecutive
`python -B V/qualify.py Rscript.exe` runs with absolute paths passed.
With no memory polls, two children exited before their parent. After job
teardown the peak increase over an empty control was as follows.

| Allocation in two children | Increase across three runs (MiB) |
|---|---:|
| Staggered private buffers, 96 MiB each | 95.78–96.19 |
| Same buffers overlapping for at least 35 ms | 192.23–192.52 |
| Two views of one 96 MiB pagefile-backed mapping | 0.24–0.37 |
| Two views of one 96 MiB file-backed mapping | 0.38–1.11 |

The late R allocation, two mirai workers and a non-R grandchild passed
coverage checks. DuckDB's parent private peak rose from about 120 to
419 MiB for a 1,000 versus 16 million row table, read after disconnect.
Each exercise rejected 24 adverse records. The synthetic 12-slot check
accepted exactly 1.10 and rejected one byte over on the job median.

The sustained 35-second idle, allocating parent and two-worker cases
also passed with High performance and 0xFFFF. Replaying all 15 R records
from disk reproduced the checks. Removing the sweep disclosures in memory
left every job peak unchanged. Neither the old metric nor total physical
RAM is assumed identical to job commit. Reassess coverage if transport
starts using shared mappings. No release workload ran. Both historical
misses, the invalid attempt and the 11.105% referral remain on record.

### H1 revision 3 attempt 1

**PASS on all five memory limits for `e4c46f11`. Retain staged copies.**
The maintainer authorized one fresh comparison after qualification. The
[original FAIL](#paired-h1-resource-check--fail) on `22613550` and the
[invalid revision 2 attempt](#h1-revision-2-attempt-1) stand. This result
does not identify the cause of the earlier misses. Both the candidate
and peak definitions changed since the original measurement.

Fresh Windows R 4.6.1 installs from `19c05266` and `e4c46f11`, separate
adapter libraries from `d51ebe63`, mirai 2.7.4 and DuckDB 2.0.1. No
package change through `c6b0c8f3`. Both arms ran the private
`run_build.R <lib> <research-root> <w1> <verified> build,witness,census`
in parallel before measurement. Both matched the cold-verified rule-5
reference, source fingerprint, witness and census tables (5,481,906 bars,
1,166 instruments, 7,213 sessions). Only commit and schema 130/131
differed in identity.

Private registration SHA-256
`c10e72156bc204f953b4a918ba3e4bb654e9ea231b5893d656d46c733fd2c0e2`.
The frozen driver used `python -B driver.py register <reference> <Rscript>`,
then `measure` and `replay`. See [revision 3](../../../inst/design/manual/benchmark_methodology.qmd#h1-memory-revision-3).
Debug off, High performance, mask 0xFFFF. Run then sweep, each in
base/candidate, candidate/base, base/candidate order. All 12 fresh jobs
reconciled at exit. Four descendants per run, six per sweep including
both successful R workers. No other R process observed. All live parent
reads, completion handshakes and worker coverage checks passed.

| Median peak in bytes | Base | Candidate | Ratio | Result |
| --- | ---: | ---: | ---: | --- |
| Run parent working set | 1459224576 | 1427402752 | 0.9781926479834726 | pass |
| Run parent private commit | 1759989760 | 1788350464 | 1.0161141301185752 | pass |
| Sweep parent working set | 2591547392 | 2559438848 | 0.9876102809853612 | pass |
| Sweep parent private commit | 2686668800 | 2748825600 | 1.023135266989366 | pass |
| Sweep job commit | 4453806080 | 4456812544 | 1.0006750325330733 | pass |

Independent extraction of the five peaks from the raw records reproduced
the medians and integer comparisons. Each passed `10 * candidate <= 11 * base`.
The largest sampled sums of working sets per sweep in bytes were
4,311,867,392 / 4,127,678,464 / 4,150,759,424 on base and
3,991,388,160 / 3,769,139,200 / 3,793,887,232 on candidate. These
observations can miss peaks and count shared pages more than once.

With two workers the extra copy was 494,773,720 / 494,800,432 bytes,
11.1090% / 11.1021% of the respective median sweep job commits.
Both cross the separate 10% referral threshold. The maintainer retained
staged copies in Cut 52 and assigned the shared-memory assessment to
[WS9b](../../../inst/design/ledgr_v0_2_3_spec_packet/macro_plan.md#ws9-memory-and-worker-budgets-c5-h9-h11-c3-rfc).
The increase in staged bytes was 26,712. This workload measures the final transport
with the registered H1 strategy. It does not isolate a helper's cost.

| Operation seconds in trial order | Base | Candidate | Median ratio |
| --- | --- | --- | ---: |
| Run | 12.140000000000001, 12.08, 12.039999999999999 | 12.09, 12.18, 12.020000000000001 | 1.0008278145695364 |
| Sweep | 15.610000000000001, 15.75, 15.890000000000001 | 15.470000000000001, 15.720000000000001, 15.94 | 0.9980952380952381 |

The run median rose 0.01 s. The candidate was slower only in pair 2.
The sweep median fell 0.03 s with a slower third pair. Keep these
observations for M1. Three trials cannot certify speed or settle a
regression. No timing gate ran.

All runs matched reference status, final equity and canonical hashes
for 8,798 fills and 7,213 equity rows. Both sweep candidates completed
with matching final equities and trade counts in all six trials.
The separate `supplement/h1/h1_worker.R` sweeps agreed within each arm
on economics, execution seeds and hashes after removing the per-sweep
ID. Across arms only strategy and reproduction-key hashes changed.
Sequential / staged / current dispatch took 17.08 / 15.02 / 14.85 s
on base and 17.01 / 14.85 / 14.91 s on candidate. Keep the slower
current-dispatch observation with M1. These single calls include setup.

`reads.R` used copies of run 1. Sampled reader peaks in MiB include
resident inputs. They measure working set / private commit during each
call. Keep individual explanation costs with WS9.

| Read | Rows | Base | Candidate |
| --- | ---: | ---: | ---: |
| Diagnostics | 204405 | 443.08 / 618.43 | 450.41 / 620.70 |
| One decision | 1 | 500.41 / 535.48 | 500.67 / 520.38 |
| Instrument history | 228 | 603.68 / 631.11 | 625.64 / 649.67 |

`parity.R` passed. Disk replay reproduced comparison SHA-256
`d935448cf54e959124e13b120e8a0dc3c254d5ae764766d1db1258c88cc74db3`.
No retry, exception or speed certification. WS90 remains open.

### WS90 independent review, correction 1

**F1, confirmed direct-call regression.** Under M1 this blocks acceptance
even with all registered cells below their ceilings. No change to a timing
input, rerun, inferred end-to-end slowdown or waiver. The two isolated
fold dispositions concern those complete cells only.

Run `B/call-probe.R script|factory|nested` separately with debug off and
the installed arms in base/candidate/base/candidate order per input. The
script defines an ordinary flat transition. Factory returns the same
flat rule from a compiled R function. Nested is the ordinary transition
control on both arms. Trace the existing strategy call boundary once per
pulse to observe the callable and the February 4 context in a real
70-session run. Remove tracing before measuring. All twelve runs have
the same economic digest. Isolate direct calls on the pulse snapshot
and retained fold context separately. Each uses its own book. Compare
like contexts across arms. The rows below give CPU us per call, medians
of three 60,000-call batches per fresh process. The package build was
also active. Absolute times are descriptive.

| Input | Snapshot base | Snapshot candidate | Fold input base | Fold input candidate |
| --- | ---: | ---: | ---: | ---: |
| Script | 4.00, 4.00 | 5.00, 5.00 | 3.67, 3.83 | 4.67, 4.83 |
| Factory | 4.00, 4.00 | 5.00, 5.50 | 3.83, 3.67 | 4.83, 5.00 |
| Nested | 4.50, 4.67 | 6.00, 6.00 | 4.83, 4.83 | 6.33, 6.00 |

At the live boundary, `compiler::disassemble()` identified R bytecode
for all base strategies. The script starts interpreted on both arms.
The candidate rebuilds the expression in R/strategy-definition.R:59–65
and the locked private function remained interpreted even after warmup.
Recreating the same body in a locked base-parent environment and applying
`compiler::cmpfun()` there brought candidate script calls on the fold
input to 3.67 us in both processes. The uncompiled isolated controls
took 4.83 and 5.00 us. The same direction holds for factory and nested
controls. R bytecode state accounts for the observed gap in these cases.
No claim that all strategies have this cost. The compiler intervention
is a probe only. Admitting compiled code would require checking effects
on admission, execution, identity, transport and recovery, including
the cost of compilation. Preserve this blocker for maintainer disposition.

**F2–F5.** The Tier 3 example now declares the same helper list at
preflight and construction, links the script article and includes an
explicit weights column in the modeling example. Rendered with Quarto.
The recipient probe checks that the sender directory vanished and
independently asserts the fill at 11 and cash refusal in the second
process. PASS. Corrected the repeated bare controls and wide-fold
sample breakdown above. The installed Windows filter
`snapshot-identity-and-verification|documentation-strategy-context`
passed 302 expectations, including the rule-5 delimiter, signed-zero,
extreme timestamp and double byte pin at
tests/testthat/test-snapshot-identity-and-verification.R:725.

**Full package check after F3.** A normal Windows `R CMD build .` built
all 26 vignettes. Both hosts then caught a missing rules.R in the
extracted strategy-authoring script. Knitr's root.dir did not apply
when R sourced the extracted code. Pass the file path explicitly.
Re-rendered, rebuilt normally, verified the extracted path and ran
`R CMD check --no-manual --no-build-vignettes ledgr_0.3.0.tar.gz` on
the same corrected archive with tests, examples and vignette execution
enabled. Windows and Ubuntu WSL both finished Status OK. The separate
`Rscript --vanilla dev/build-site.R` check in a scratch copy stopped at
the previously retired LEDGR_LAST_BAR_NO_FILL entry in _pkgdown.yml.
WS12 already owns the index repair and site rerun. No site publication.

### WS90 independent review, correction 2

**The registered operations miss a common compilation difference.**
Windows R 4.6.1, debug off, same installed arms, at the repository root.
Use `Rscript --vanilla` with each of the arguments below. See
[call-observations.txt](call-observations.txt) for the original twelve
process outputs and these additional controls (stdout, trailing space
removed). These are attribution observations only. No timing gate retry.

- `B/call-probe.R nested private` loads the strategy factory with
  `sys.source` into a fresh environment as in timing/measure.R:54–55.
  Same nested rule and digest, one process per arm. Neither callable
  had bytecode at the live boundary or after warmup. Top-level sourcing
  in correction 1 had produced an already compiled baseline closure.
- `B/call-boundary.R <shape>` invokes the pinned workload itself in
  that scope with op=run and n=1 per arm. Trace just the callable
  received at selected pulse numbers. Ignore elapsed time. The composed
  cases also run the protocol's kind check. Both arms started without
  bytecode and produced identical pairwise work strings. By pulse 25
  and at the last pulse, plain and transition stayed interpreted, while
  schur, 10x7200 and 500x1260 were compiled on both arms. The two
  composed checks and their subsequent runs agreed. No extrapolation
  to every cell, worker, R version or strategy. The long fold uses
  a different body. Multiplying the small script's cost by that fold's
  pulse count would be misleading.
- `B/call-probe.R script scope` reparses the same flat script body
  separately in each environment per arm. Only the global environment
  itself gave a compiled closure after 100 calls. Children of global
  and base stayed interpreted with either lock setting. Locking alone
  does not explain the gap. This isolates an observed dependence on
  enclosure for this script, without assuming a general JIT rule.
- The original controls named global and global_bc both use a **child**
  of global. After warmup, the two unforced children stayed interpreted
  and the two forced controls stayed compiled in every process. On
  candidate fold input the script's global child took 4.67/4.67 us,
  its compiled counterpart 4.00/3.83 us. The build overlapped those
  measurements. Use the observed direction and compilation states,
  not exact magnitudes or any implied whole-run percentage.

M1 remains open. Any fix needs an independently checked top-level
script witness alongside the unchanged registered window. Check
construction costs too. No relaxation of the private environment or
permission to load code from stored data follows from this evidence.
A new candidate and gate attempts require maintainer disposition.

**Record corrections.** The full debug suite totals above precede
correction 1. Its corrected package checks ran testthat and all 26
vignette scripts on both hosts. Windows reported 10,791 passes. WSL
reported tests OK. Both checked the corrected Windows build of
ledgr_0.3.0.tar.gz, SHA-256
`ea0a02b1e5ad6ae87686e6311893bfe1e0961c78b076008a2f3acad3b900b8af`.
The two rendered article changes are in 2f731471. No change under R,
src, DESCRIPTION or NAMESPACE since 22613550. Reran `B/second-host.R`
with a sender-side existence assertion before emitting the path. Both
fresh local processes passed.

### WS90 admission correction

Maintainer M1 decision in `tickets.yml`, Cut 52 `timing_admission`. Windows x64,
R 4.6.1, installed `e4c46f11`, same dependencies as WS90. No change to public
API, identity, durable bytes, reader or seed rules. The only product diff
from `22613550` is R/strategy-identity.R:88–96. Strategies keep their locked
providers. The complete composed rule or checked inner signal compiles after
evidence creation. Trusted recovery does not pay for a discarded compile.

**M1 scope.** The [spike](../../spikes/strategy_bytecode/README.md) measured
transition construction at 53 → 56.67 ms against WS90 and 54.67 → 55.33 ms
against the separate base inline reference. The latter difference was one
batch tick. Helper preflight was 5.25/5.75 ms versus inline 3.63/3.63.
These are small-fixture observations on the fork. Report the new work
separately on the final candidate. All comparable operations retain M1,
including shared setup, first signal construction and composed execution.
No timing or memory retry. No inference of equal speed.

**Reproduction.** Use fresh processes from the repository root with R_LIBS
pointing at the named installed tree and LEDGR_INTERNAL_DEBUG=0, unless
specified. B below is `dev/bench/v0_2_3_cut52_helpers`.

- `Rscript --vanilla B/call-probe.R script verify` failed at live call one
  on `22613550` (interpreted). With the fix, the function was compiled at
  entry and identical including bytecode at calls 1/25/70. The 70-pulse
  fills and equity digest matched [the frozen script](../../spikes/strategy_bytecode/evidence/work.csv).
- Replayed [cases.R](../../spikes/strategy_bytecode/cases.R) write then read,
  then [workers.R](../../spikes/strategy_bytecode/workers.R), in fresh sessions
  per script on installed `22613550` and `e4c46f11`. In scratch only, use copies
  of common.R, cases.R and workers.R. Set root to the repository path,
  lib to argv[3] in common.R and pins in build.R to the two full commit
  stamps, named ws90 and candidate. Invoke each script with arguments
  `<arm> <new-arm-directory> <library>` followed for cases.R by write or
  read, reusing that directory for all three commands per arm. Compared every
  RDS against its original sender with `identical()` and each CSV against
  the frozen WS90 or fork row excluding the arm label. All five shapes matched
  across both builds and sessions, including exact public evidence after invocation ID
  normalization. One explicit compile per admission, zero during preflight,
  recovery and execution. Both daemons saw bytecode at first use, 12/12
  observations versus 0/12. Serialized closure 2,147 versus 637 bytes.
  In-memory invariant 124,408 versus 105,888 bytes. No wire-size claim.
- `Rscript --vanilla B/second-host.R` passed locally. The independent physical
  host remains with WS13. `tools/debug-comparison.R --lib=<library>`
  matched all 57 outputs across 12 workloads with debug off and on.
- Review follow-up on R/pulse-snapshot.R:236–263. Using the script probe
  book at 2020-02-04T16:00:00Z, trace explicit compiler calls as in cases.R.
  Preflight 0, admission 1, inspection of an experiment 0, snapshot form 1
  for the internal placeholder. Separately, with tracing off, in fresh
  base/candidate/base/candidate processes, warm one view then time 20
  `ledgr_pulse_snapshot(s, universe = sprintf("I%03d", 1:4), ts_utc = ts)`
  calls including reading universe, time, position, cash, flat targets
  and closing each view. Same work digest. Elapsed ms/view from proc.time
  148.5/143/149/143. Concurrent debug suite, no gate or speed claim.
- Seven shapes and rule 17. No frames, table subsets, element formatting,
  per-row JSON, pairwise checks or environment buffer writes added. The
  checked signal wrapper is rebuilt once to retain its validated settings.
  No repeated compile per pulse or candidate. No fold, preparation of bars,
  hydration, finalisation or result-reader change.
- Windows installed debug suite, LEDGR_INTERNAL_DEBUG=1 before loading
  ledgr, same test_dir command as [Package checks](#package-checks).
  10,793 passed, zero warnings, failures, errors or skips. Initial scratch
  install omitted data/ and failed the demo lookup at
  test-fact-inspection-and-calendar-adapters.R:142. Reinstalled from the
  commit including both datasets and ran the entire suite unchanged.
  The targeted run had flagged two ignored testthat arguments. The new
  assertions now pass num.eq directly to base identical. All pre-existing
  expectations retained.
- Windows `R CMD build --no-build-vignettes` and
  `R CMD check --no-tests --no-manual --no-build-vignettes --ignore-vignettes`
  returned Status OK with examples. Ticket YAML parsed. Report-only
  `Rscript --vanilla tools/governance-report.R --root=.` retained 1,607
  findings. Linux, vignettes and final gate evidence remain due before
  push or release as required by LDG-3385. [Independent review](../../../inst/design/ledgr_v0_2_3_spec_packet/ws90_admission_review.md)
  passed for the correction. WS90 remains open.

### WS90 admission timing attempt 2

**Speed certification failed.** The maintainer authorized a full window
after the admission correction. Preserve the [first attempt](#frozen-timing-and-attribution)
and the direct-call finding. The [second attempt](../timing/records/cut52-helpers-1/ws90-final/attempt-2/session.csv)
used the same commands with PIN `e4c46f115142052c7a0075b218213e6c25598474`,
W set to `D/ws90-final/attempt-2` and the recorded maintainer disposition
under Cut 52 `timing_certification`. Baseline `19c05266`, harness `c6b0c8f3`,
same calibration, host settings, workload and bounds. Inputs verified
before and after. All 624 slots completed and matched the frozen work.
The [host record](../timing/records/cut52-helpers-1/ws90-final/attempt-2/host.csv)
shows no foreign R session. Maximum recorded slot CPU load was 45% at
slot 449. All observations remain in the comparison.

The shared 1.02 check passed. The [calibrated verdicts](../timing/records/cut52-helpers-1/ws90-final/attempt-2/verdicts.csv)
give 24 TARGET, one INVESTIGATE and one FAIL. Median seconds cover the
entire timed batch in each fresh process.

| Cell | Calls | Base s | Candidate s | Ratio | Bound | Result |
| --- | ---: | ---: | ---: | ---: | ---: | --- |
| fold_schur | 7 | 3.065004 | 3.085633 | 1.0067305121959103 | 1.0047866777682184 | FAIL |
| repair_plain | 50 | 3.041167 | 3.049654 | 1.0027907789521266 | 1.0082411753409277 | INVESTIGATE |

The full Schur run met target (0.956471). Its result cannot offset
the isolated fold failure. See the [subsequent attribution](#ws90-admission-attribution).

### WS90 admission attribution

**Schur remains a failed gate.** No confirmed regression in completed-run
repair or the H1 observations. These are findings for independent review.
No new timing window, memory comparison, calibration or product change.

Use the [attempt 2](#ws90-admission-timing-attempt-2) commits and settings.
The runner's temporary installs had expired. For the public probes install
fresh Git archives with the runner's flags and `timing_arm.txt` stamp.
For H1 verify and reuse the revision 3 installs and W1 inputs. Use separate
stores. Run from the repository root with Windows R 4.6.1, debug off,
High performance, 0xFFFF and the appropriate installed library. Restore
the prior plan afterwards. Every reported profile and count matched its
reference work. No outside R session was recorded in either public cell
in the original timing window.

For each public cell run `Rscript --vanilla B/attribution.R <cell> counts <new.csv>`
on each arm, then `profile` in base/candidate/base/candidate order, fresh
processes. B is this directory. The [aggregate file](profiles-90-admission.csv)
gives calls per batch or parent operation and the sum of two 10 ms
profiles per arm by innermost stage. Function rows are inclusive.
Absent functions contribute zero. A missing sample does not prove a
function never ran. For the separate allocation pass use a disposable
copy with `Rprofmem(raw, threshold = 0)` and `Rprofmem(NULL)` in place
of Rprof. Keep numeric byte lines containing the quoted `ws90_measured`
frame and sum the leading counts by exact frame name. These are R
allocation records, excluding new-page markers and native allocations.
They do not measure peak memory.

#### Schur decision path

- The candidate was slower in 9/12 pairs. The median paired differences
  were +20.45 ms with base first and +30.17 ms with candidate first.
  The gate compares medians by ratio. Their difference was +20.63 ms
  per seven folds, about 2.95 ms per fold. Across-slot population
  standard deviations were 17.12/27.31 ms. The previous candidate split
  pairs 6/6. The current result warrants investigation in both orders.
- `workloads.R:175-185,196-212` runs the kind witness before the fold
  clock. Both arms made 1,764 strategy calls, seven config reads and
  49 appends, with zero admission, preflight or provider checks inside.
  The shared call site and loop are unchanged (`R/fold-loop.R:444,778-788`).
  Samples were 409/401 overall, 208/195 in decisions, 188/172 under
  the strategy, 110/97 in history matrix access and 20/16 in fit_blocks.
  Application rose 43/52 including lot_fill 32/40. Publication rose
  71/73 including append 58/64. Validation stayed 50/50. Application
  increased in both pairs (27 to 29 and 16 to 23). Its source was
  unchanged and it recorded 2,836,624 allocation bytes on each arm.
  R allocation bytes were 112,110,800/112,109,784 overall and
  exactly 52,114,024 in the strategy on each arm.
  The sampling resolution cannot locate a 20.63 ms gap across seven
  folds. The change in application samples does not establish a cause.
- Run `B/admission-components.R <arm>` and `B/schur-live.R` twice per
  arm in alternating fresh processes. Baseline compiled by call 25,
  candidate by call one. Both were compiled throughout the observed
  second-run checkpoints. The 32 recursively inspected instruction
  sequences matched the nested reference, including local closures.
  This compares instructions, not constant pools or environments.
  The candidate locks the resolved bindings (`R/strategy-definition.R:59-65`)
  and compiles after identity (`R/strategy-identity.R:88-99`).
- The live probe preserves the first result and alternates the actual
  and handwritten functions on the same warmed context in four batches
  of 12 calls, reversing order on adjacent pulses. All 252 first targets
  agreed in each process and the economics matched the untouched run.
  Across pulses 13–252, median paired actual minus reference costs were
  −0.04/−1.63 microseconds on base and −2.73/−2.10 on candidate.
  [Process observations](admission-observations.txt) include the
  compilation checkpoints, allocation summaries and warm medians.
  Actual versus reference in microseconds per call was 589.77 versus
  592.81 and 599.61 versus 599.38 on base, 594.27 versus 596.54 and
  589.80 versus 592.21 on candidate. The two base functions have the
  same definition. Their differences illustrate within-process variation.
  Repeated calls cannot measure first access or whole-fold wall time.
  The probe found no repeatable helper penalty. The gate miss is
  unexplained. Do not waive it or change the execution path on this evidence.

#### Completed curve repair

The candidate was slower in 8/12 pairs. The +8.49 ms gap per 50 repairs
is inside the frozen bound, against 42.60/49.79 ms population standard
deviations. The original base/base ratio was 1.003591, the prior candidate
0.987570. Neither is used to change the limit.

Both arms made 100 input reads, 150 marker reads and 50 each of source
proof, completion validation, curve read and append. No strategy call,
strategy fetch, publication config check or status publication ran.
The new recovery, replay and repair frames split existing work on this
nonempty DONE case (`R/derived-state.R:24-38,99-132,285-298`). The
separate FAILED publication path is outside this conclusion.

Profiles gave 393/394 samples, source proof 134/134, recovery input
20/18, marker reads 27/38, curve read 10/15 and append 38/44. The
transaction accounted for 352/346. R allocation records totaled
62,285,168/62,355,536 bytes. The two JSON readers each accounted for
49,600 bytes per batch. The candidate preserves singleton arrays
(`R/config-canonical-json.R:11-24`). In the component probe both readers
agreed on each arm's own config. Six alternating 10,000-decode batches
gave process medians of 8–9 microseconds per decode across readers
and arms. No evidence that this difference explains the observed gap.
Keep the checks and reader semantics. No confirmed repair regression.

#### H1 run and two-worker sweeps

Use private `h1/attribute.R`, hooks and copies of the revision 3 supplement
in separate scratch. Count once per arm, then profile twice per arm in
alternating fresh processes. For the dispatch control preserve the
sequential and staged predecessors and instrument only the third call.
For production staging use a fresh sweep and start both daemon profilers
before transfer. Stop them after collection. Check the installed daemon
paths and both profile files. All accepted runs matched the original
summaries except timing, including fill and equity hashes. Sweep
projections matched each arm's saved references exactly, including keys
after removing the invocation ID. Parent and daemon samples overlap.

| Work | Parent samples, base/candidate | Worker samples, base/candidate |
| --- | ---: | ---: |
| Monthly run | 1594 / 1515 | — |
| Unstaged dispatch control | 1926 / 1903 | 2116 / 2112 |
| Staged sweep | 2004 / 2033 | 2132 / 2142 |

- Run median +0.01 s. Paired differences were −0.05, +0.10 and −0.02 s.
  Both executed one fold and 344 strategy calls. Two parent preflights
  became one entry check with provider verification. Strategy samples
  were 37/37, outside-fold samples 890/835 and feature computation
  412/373. No repeated admission or confirmed slowdown.
- The single +0.06 s “current” observation is the supplement's unstaged
  control. It replaces both staging functions in that process. Its
  worker setup took 59/59 samples and parallel evaluation 1060/1058,
  including 141/141 request samples. No evidence of extra submissions.
  One observation cannot establish a dispatch regression.
- Production staged sweep median −0.03 s, third pair +0.05 s. Internal
  engine medians went from 5.20/6.35 to 5.23/6.41 s. These overlapping
  intervals cover the fold only (`R/sweep.R:1891-1893`). Worker fold
  samples excluding outside-fold work totaled 1469/1467. Worker decisions
  rose 181/189, application fell 115/86. These small shifts do not
  establish a worker regression.
- The parent now waits for worker preparation and checks replies before
  dispatch (`R/parallel-workers.R:406-427`, `R/history-substrate.R:180-181`).
  Staging rose 147/249 samples, including request 144/146 and collection
  3/103. Parallel submission through collection fell 920/824
  (`R/sweep.R:352-366,1645-1652`). The split is consistent with waiting
  earlier. The extra check must stay. Neither native transfer time nor
  scheduler delay can be isolated from these stacks. Keep WS9b follow-up.

**Excluded diagnostics.** Tracing three exported Schur helpers altered
their binding identities and preflight refused. Use internal counters
only. An initial broad trace of the unstaged baseline failed exact
reference equality. Exclude it and use the narrower sweep hooks on both
arms. All original equality checks still bind. No gates were run here.

### Schur fold exception

The maintainer accepts the residual risk of the isolated `fold_schur`
miss in [WS90 attempt 2](#ws90-admission-timing-attempt-2) for Cut 52
on `e4c46f11` against `19c05266`. The [calibrated verdict](../timing/records/cut52-helpers-1/ws90-final/attempt-2/verdicts.csv)
remains **FAIL**. The median rose 0.673% against a 0.479% allowance,
about 2.95 ms per fold on this fixture. Nine of twelve pairs were slower.
The [investigation](#schur-decision-path) found no repeatable penalty in
the helper calls and did not establish the cause. The maintainer accepts
that uncertainty at this magnitude. No equal-speed claim follows.

See `schur_fold_exception` in [Cut 52](../../../inst/design/ledgr_v0_2_3_spec_packet/tickets.yml).
This disposition concerns one cell in one record. All thresholds stand.
[WS9b](../../../inst/design/ledgr_v0_2_3_spec_packet/macro_plan.md#ws9-memory-and-worker-budgets-c5-h9-h11-c3-rfc)
will measure the handwritten rule on `19c05266` and the retained build,
and the composed rule on the retained build. The [accepted review finding](../../../inst/design/ledgr_v0_2_3_spec_packet/ws90_timing_attribution_review.md#maintainer-disposition)
separates build and helper costs while preserving the original comparison.
Use identical inputs and economics. Report isolated fold and full run
separately. No new gate attempt or cut closure follows from this exception.

### WS90 final candidate evidence

LDG-3384 and LDG-3385. Source `c6b0c8f3becbc6358a1e6d08c1eb0cc193c7fafd`.
The diff from the measured `e4c46f11` is confined to development and
design records. The build excludes both directories. No new product,
test, data, example, dependency, identity or format change. The
[contract and architecture review](#contract-and-architecture-review)
applies with the [admission correction](#ws90-admission-correction).
The one extra compiler call occurs at admission. The eight public
handoff cases per setting below exercise the installed package.

**What carries forward.** The [decision bridge](../../../inst/design/decisions.md#strategy-helper-bundles)
stays through release closeout. The checks cover the following claims.

| Claim | Contract and evidence |
| --- | --- |
| Checks precede execution, admitted code runs under the recorded identity and inspection stays inert | [Preflight](../../../inst/design/contracts.md#contract-execution-preflight), [RNG and reproducibility](../../../inst/design/contracts.md#contract-strategy-reproducibility), [recovery](../../../inst/design/contracts.md#contract-strategy-provenance), [WS86](#ws86-activation-2026-12-22) and [WS89](#ws89-declared-helpers-ldg-3382-and-ldg-3383) |
| Strategies retain the supported decision interface and equal-seed economics | [Surface](../../../inst/design/contracts.md#contract-strategy-supported-surface), [decision axis](../../../inst/design/contracts.md#contract-strategy-decision-axis), [identity](../../../inst/design/contracts.md#contract-execution-identity), [public checks](#public-checks) and [admission controls](#ws90-admission-correction) |
| Promoting under a different experiment preserves the selection and runs the supplied strategy | [Candidate evidence](../../../inst/design/contracts.md#contract-promotion-candidate-evidence), [promotion](../../../inst/design/contracts.md#contract-promotion-commit), [WS87](#ws87-inspection-and-promotion-2026-12-22) and [repeat diagnosis](repeat-diagnosis.md#maintainer-decision) |
| Committed results can be published and reconstructed without research code | [Lifecycle](../../../inst/design/contracts.md#contract-persistence-run-lifecycle), [completion](../../../inst/design/contracts.md#contract-persistence-completion-evidence), [reconstruction](../../../inst/design/contracts.md#contract-result-reconstruction) and [WS88](#ws88-publication-and-repair-ldg-3381) |
| New format pins and refusal conditions apply to moved stores | [Current format](../../../inst/design/contracts.md#contract-persistence-current-format), [store checks](../../../inst/design/contracts.md#contract-verification-store-and-codebase-gates) and [installed handoff](#installed-handoff) |

**Performance dispositions.** No new speed or resource trial. The
[attempt 2 record](../timing/records/cut52-helpers-1/ws90-final/attempt-2/verdicts.csv)
has all 312 pairs with matching work and successful outcomes. All ten
archived harness and protocol files matched their sources byte for byte.
The [WS86 failure](#ws86-activation-2026-12-22) remains. Its five
above-target operations are reconciled below against the same base.
Ratios here are rounded for display.

| Operation | WS86 | WS90 attempt 1 | WS90 attempt 2 |
| --- | ---: | ---: | ---: |
| Long fold | 1.006057 | 1.000610 | 0.994266 |
| Wide fold | 1.023411 | 0.998319 | 0.997546 |
| Serial plain sweep | 1.001951 | 0.986361 | 0.972851 |
| Two-worker plain sweep | 1.006748 | 0.985354 | 0.999445 |
| Save plain sweep | 1.000765 | 0.985648 | 0.996947 |

The [first comparison](#frozen-timing-and-attribution) missed a real
direct-call problem. The [live script check](#ws90-admission-correction)
now verifies compiled execution from the first call. In attempt 2,
24 operations met target. [Curve repair](#completed-curve-repair)
remained within its calibrated bound. The [Schur fold](#schur-fold-exception)
remains FAIL with one explicit maintainer exception. No claim of equal
speed. The [five revision 3 memory limits](#h1-revision-3-attempt-1)
passed. The original failures and invalid revision 2 attempt stand.
Only private aggregates are published. See [H1 timing attribution](#h1-run-and-two-worker-sweeps)
for the run, dispatch control and staged sweep. [WS9a and WS9b](../../../inst/design/ledgr_v0_2_3_spec_packet/macro_plan.md#ws9-memory-and-worker-budgets-c5-h9-h11-c3-rfc)
retain repeated connection costs, reader costs, staged copies and the
three-way Schur comparison. No benefit from another cell offsets a miss.

**Installed verification.** Use a clean `git archive` of the source above.
Set `LEDGR_INTERNAL_DEBUG=1` before loading ledgr. Windows R 4.6.1 and
Ubuntu 24.04 WSL R 4.6.0 used DuckDB 2.0.1. On Windows run
`R CMD INSTALL --no-docs --no-html -l <empty-library> <source>` and
put that library first on `R_LIBS`. From the repository root run
`Rscript --vanilla tools/debug-comparison.R --lib=<library>`.
All 57 outputs across 12 workloads matched. With the installed
`test_dir` command under [package checks](#package-checks) and filter
`snapshot-identity-and-verification|documentation-strategy-context`,
302 expectations passed without warnings, failures, errors or skips.

On both platforms repeat the [installed handoff commands](#installed-handoff)
above. On WSL put the check installation first on `R_LIBS`, use
`LC_ALL=C.UTF-8` except for the ASCII process and use Linux-local
temporary directories. Both matrices passed on each platform. Sixteen
cases per OS recorded zero old-path hits, including the repeated bare
controls. The sweep-only write, passive read, refusal, trusted recovery,
promotion, fresh repeat, ASCII, publication write and publication read
checks passed on each OS. Separate sender and recipient sessions ran
the published chunks successfully on each OS.

For the additional Windows-to-WSL check, take the helper-enabled Windows
matrix's closed `populated/author-only-51.duckdb`. Copy it to a fresh Linux
recipient directory as `study.duckdb` and compare the files with `cmp`.
Place the sender's `create.rds` and `session.rds` in a separate
`<box>/populated` for the checker. From the recipient directory, set
`LEDGR_HANDOFF_HELPERS=1` and run
`Rscript --vanilla <P>/handoff.R <box> <source> inspect populated Windows-to-WSL`
with absolute paths. Inspection, repeat, recovery and the writable variation
passed with zero old-path hits. The RDS files supply test expectations only.
All these checks used one physical machine. [WS13](../../../inst/design/ledgr_v0_2_3_spec_packet/macro_plan.md#ws13-portability)
owns the independent machine and the terminal release check.

**Package verification.** Build once on Windows with `R CMD build <source>`.
The archive contained all 26 rendered articles. The Windows and Linux
copies of `ledgr_0.3.0.tar.gz` shared SHA-256
`4cedc21bf4444367a0fa232afe66178d20f122bf425fff8e68aa140b3112271f`.
Run `R CMD check --no-manual --no-build-vignettes ledgr_0.3.0.tar.gz`
in separate scratch directories with debug on, using the existing WSL
Cut 47 DuckDB library and a private en_US.UTF-8 locale as above. The
build renders the articles. The checks run the extracted scripts.

| Platform | Full debug suite | Vignette scripts | Examples | R CMD check |
| --- | ---: | ---: | --- | --- |
| Windows 11, R 4.6.1 | 10,793 passed | 26/26 | OK | Status OK |
| Ubuntu 24.04.4 WSL, R 4.6.0 | 10,792 passed | 26/26 | OK | Status OK |

Both fresh test processes reported zero failures, warnings and skips.
The checks used `_R_CHECK_CRAN_INCOMING_=false`. Neither check rebuilt
the HTML a second time. No test fixture or expectation changed.

On Windows, with the isolated installation first and Quarto on PATH,
`Rscript --vanilla tools/render-vignettes-gfm.R --check vignettes/strategy-authoring-tools.qmd vignettes/reproducibility.qmd vignettes/experiment-store.qmd`
reproduced the three tracked Markdown articles. The [recipient
instructions](../../../vignettes/experiment-store.md#check-the-copy-on-another-computer)
remain available to WS13.

The separate local `Rscript --vanilla dev/build-site.R` on a scratch
checkout stopped at `build_reference_index()`. The retired topic
`LEDGR_LAST_BAR_NO_FILL` remains in `_pkgdown.yml`. This reproduces the
[existing WS12 repair](../../../inst/design/ledgr_v0_2_3_spec_packet/macro_plan.md#ws12-site-repair)
from Cut 47. The only index change since `19c05266` adds
`ledgr_sweep_strategy`. No site was published. WS12 owns the index
repair, site rerun and the maintainer's cold read of Strategy Authoring
Tools, Reproducibility and Experiment Store on the final API. The
[Cut 52 amendment](../../../inst/design/ledgr_v0_2_3_spec_packet/tickets.yml)
leaves teaching accuracy, disclosures, rendering and execution here.

**Governance.** Use `Rscript --vanilla tools/governance-report.R --root=<root> --tracked=<manifest>`
on the archived tree with `git ls-files --cached` and the working tree
with `git ls-files --cached --others --exclude-standard` in the YAML
`tracked` list. At submission for review the report covered 651 and 652
sources respectively. The first comparison found missing review metadata.
After separating the accepted status from the REVISE verdict, both reports
had the same 1,610 structural findings ignoring line numbers. The 1,607
above belongs to the earlier tree. The report is informational.

### WS90 close dispositions

The maintainer accepted [R1–R4](../../../inst/design/ledgr_v0_2_3_spec_packet/ws90_close_review_4.md#maintainer-disposition).
The following checks supplement the evidence above. No new gate attempts.

**R1.** On Windows R 4.6.1 extract the checked archive above twice.
Replace only `NEWS.md` in the second source tree. Run
`R CMD build --no-build-vignettes <second-source>` to retain the rendered
articles and extract the result. The rebuilt archive SHA-256 was
`f2af8b71b739370ca50851b80a8f3290becc27a3033e23b45262694751ea995d`.
All 638 file paths matched. SHA-256 comparisons found only NEWS and
DESCRIPTION changed. The latter differed only in its Packaged timestamp.
The full checks above apply to the earlier archive.

With the same debug and incoming settings, run
`R CMD check --no-manual --no-build-vignettes --no-tests --no-examples --no-vignettes ledgr_0.3.0.tar.gz`.
Status OK. In a fresh R process with that check installation first on
`R_LIBS`, verify the installed NEWS against the package namespace values
for store 131 and saved-sweep format 8. Both matched. With `src` the
extracted rebuilt package, run
`testthat::test_dir(file.path(src, "tests/testthat"), package="ledgr", load_package="installed", filter="documentation-terminal-disclosure", reporter="summary", stop_on_failure=TRUE)`.
All five expectations passed.

**R2.** The [spike](../../spikes/strategy_bytecode/README.md) measured first
signal setup at 50/50 ms on base, 90/90 before explicit compilation and
80/100 on the fork. [Independent review](../../spikes/strategy_bytecode/review.md)
observed medians of 55, 85 and 85 ms respectively. The maintainer accepted
the observed first-use cost for Cut 52. Keep the inner checks. The cold
cost on the installed candidate and its cause remain uncertain. Neither
the plain construction cell nor warm repeats settle it. [WS9a](../../../inst/design/ledgr_v0_2_3_spec_packet/macro_plan.md#cut-52-signal-setup)
owns the fresh-process comparison.

**R3.** Windows R 4.6.1 at `1b49b7b6`, from the repository root.
Use the [attribution installations](#ws90-admission-attribution) with
`LEDGR_INTERNAL_DEBUG=0` and the matching library first on `R_LIBS`.
Verified the source archive commit IDs, resolved library paths and
schema pairs (130/7 and 131/8). Run
`Rscript --vanilla dev/bench/v0_2_3_cut52_helpers/helper-cost.R base`
then the same command with `candidate`, one fresh process per arm.
The [probe](helper-cost.R) uses a four-instrument, 70-day fixture.
Warm construction CPU ms per experiment, median of seven batches of
24, alternating traversal within the candidate. [Process outputs](helper-cost-final.txt)
also retain preflight, call, serialization and size observations.

| Strategy | Base inline 19c05266 | Candidate inline e4c46f11 | Two helpers | Eight declared | Pair minus candidate inline |
| --- | ---: | ---: | ---: | ---: | ---: |
| Transition | 84.17 | 80.00 | 84.58 | 89.58 | +4.58 |
| Schur | 97.92 | 90.83 | 98.75 | 107.08 | +7.92 |

Relative to the base inline example the pair added 0.42 and 0.83 ms.
Use the same-build columns to isolate the additional declaration work.
The pair also added 4.75 and 8.25 ms in standalone preflight. These
overlapping measurements cannot be added. In both examples the median
**paired** eight-minus-two construction difference was +0.42 ms, one
batch tick. Differences of column medians give a different statistic.
Six unused helpers left identity, JSON, preflight evidence and measured
sizes unchanged. All candidate forms returned identical targets for
the probed pulse. Pair payloads added 227 and 229 serialized bytes over
candidate inline, with eight additional evidence bytes each. These
post-compilation sizes supersede no historical measurement. The larger
base-to-candidate payload and isolated call costs remain visible for
WS9. A single process per arm cannot establish a speed change or price
first use. No offset, rescore or equal-speed claim.

**R4.** `1b49b7b6` retains the named records and independent review.
[Cut 52](../../../inst/design/ledgr_v0_2_3_spec_packet/tickets.yml) records
the verdict count and final dispositions, including the Schur exception.
