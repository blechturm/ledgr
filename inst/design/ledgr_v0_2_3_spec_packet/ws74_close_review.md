# Workstream 74 close review: quantity steps

Date: 2026-12-18.
Mode: Type 1, implementation and evidence against the accepted Cut 44.
Reviewer: Codex (GPT-6), independent clean-context session.
Reviewed commit: 93faefae, against base 1c1ff49c.
Brief: drafted by Claude, the implementing agent; the brief states that the
maintainer had not read it. This review does not itself accept that framing
or close the workstream.

Verdict: **CHANGES_REQUIRED** for the material reviewable now.

The arithmetic kernel conforms on the generated and frozen tables, and the
whole-unit control is unchanged. There are two reproduced product defects
(F1 and F2), incomplete acceptance evidence (F3), and a small repeated-budget
computation (F4). No finding requests a change to the accepted design.
The private replay, timing record and subsequent final verification remain
outside this verdict, as the brief requires.

## Findings

### F1. Present-but-null recorded policies evade the current-form refusal

Severity: medium. Blocks: yes. Product defect: yes.

Evidence: `R/config-validate.R:97`, `R/config-validate.R:104`,
`R/quantity-step.R:78`, `R/sweep.R:1036`, `R/sweep.R:1043`,
`R/sweep-persistence.R:740`, `R/config-hash.R:32`.
Authority: `contract-execution-identity`, Cut 44 decisions (4) and (8).

Starting with a valid whole-unit config, setting
`cfg$sizing <- list(quantity_step = NULL)` passes
`validate_ledgr_config()`. It executes the whole-unit policy but has a
different `config_hash` from the config without `sizing`. In the synthetic
reproducer the hashes began `f6fa4292` and `660fed49`. The validator checks
the outer member name, then the policy reader treats the explicit null as
the absence of a policy. The hash retains the extra field.

The optional candidate fields have the same hole. Adding explicit null
members with
`candidate$provenance["quantity_step"] <- list(NULL)` and
`candidate$sweep_meta$execution_assumptions["quantity_step"] <- list(NULL)`
is accepted by `ledgr_candidate_reproduction_key()`, but changes the key of
the whole-unit candidate. The existing malformed-policy probes remove
members with `$<- NULL`; they do not exercise a present JSON null.

Correction: retain NULL as the internal representation of absence, but
reject a present null field at recorded-object boundaries. In the config
validator, extend the existing outer-shape condition with exactly:

```r
|| is.null(config$sizing[["quantity_step"]])
```

For saved sweep assumptions and candidate provenance/metadata, distinguish
`"quantity_step" %in% names(record)` from an absent member before calling
the shared reader, and refuse a present null with
`ledgr_invalid_quantity_step_policy`. Do not repair it by deleting the key.
Add the config and candidate cases above, plus null-in-either/both saved
JSON columns, to the existing malformed-policy cases. Valid omitted fields
must continue to yield the original whole-unit hashes and keys.

### F2. A positive fractional add lost to quotient underflow has the wrong reason

Severity: medium. Blocks: yes. Product defect: yes.

Evidence: `R/strategy-helpers.R:730`, `R/strategy-helpers.R:742`,
`R/strategy-helpers.R:743`, `tests/testthat/test-strategy-outputs.R:642`,
`inst/design/contracts.md:1605`,
`dev/bench/v0_2_3_cut44_precision/README.md:830`.
Authority: `contract-availability-targets`, Cut 44 decision (10).

With H = 0, P = 1e300, positive add_value = 1e-300, and step 0.1, the
quotient underflows to zero. The correct target is zero. The implementation
reports `sizing_rounded`, because its reason test requires
`requested_quantity > 0`. Decision (10) requires a positive add from zero
that collapses to use `sizing_rounded_to_zero_addition`.

This was reproduced both on a context and through a committed three-pulse
synthetic run. Each sizing row had requested/pre-floor/returned quantity
zero, price 1e300 and position_before zero, but reason `sizing_rounded`.
The sizing summary consequently reported zero rounded-to-zero instructions
instead of three. The frozen oracle checks arithmetic, not this mapping.

Correction: retain the existing whole-unit predicate. Immediately after the
add branch's `rounded_zero <- ...` assignment, extend it for fractional
instruments using the original positive budget:

```r
if (length(fractional) > 0L) {
  rounded_zero[fractional] <- rounded_zero[fractional] |
    (target[valid_ids[fractional]] == 0 &
      position[valid_ids[fractional]] == 0 &
      add_value[valid][fractional] > 0)
}
```

Add this case to the existing sizing topic, asserting every evidence field,
the durable reason and the summary count. Also assert that add_value = 0
still has its existing `sizing_rounded` reason, and that a collapsed held
add remains `sizing_rounded`.

The installed prose currently says every add from zero that sizes to nothing
gets the addition reason, which is also false for a zero budget. Replace
the two sentences about collapsed adds in the new contract bullet with:

> A collapsed held add keeps H with sizing_rounded. A positive fractional
> add_value from zero that collapses uses sizing_rounded_to_zero_addition;
> a zero budget retains its existing sizing_rounded reason.

Apply the same qualification to the README's collapsed-add sentence. This
preserves the cut's explicit zero-budget and whole-unit behavior.

### F3. Completion evidence does not establish several non-deferred acceptance items

Severity: medium. Blocks: yes. Product defect: not established; this is an
evidence and regression-witness gap.

Evidence: `inst/design/ledgr_v0_2_3_spec_packet/tickets.yml:18785`,
`inst/design/ledgr_v0_2_3_spec_packet/tickets.yml:18801`,
`inst/design/ledgr_v0_2_3_spec_packet/tickets.yml:18808`,
`inst/design/ledgr_v0_2_3_spec_packet/tickets.yml:18831`,
`dev/bench/v0_2_3_cut44_precision/lifecycle_probe.R:52`,
`dev/bench/v0_2_3_cut44_precision/lifecycle_probe.R:95`,
`dev/bench/v0_2_3_cut44_precision/lifecycle_probe.R:151`,
`dev/bench/v0_2_3_cut44_precision/lifecycle_probe.R:156`,
`dev/bench/v0_2_3_cut44_precision/lifecycle_probe.R:163`,
`tests/testthat/test-strategy-outputs.R:604`.
Authority: synthesis gates 5.2 and 5.3, `contract-availability-targets`,
`contract-execution-identity`, and workstream 74's `review.reason`.

The 22 lifecycle checks pass, but their scope is narrower than LDG-3350's
completed acceptance:

- The book has sessions but no membership/leaver or terminal-lifetime facts.
  It does not assert fractional kept/reserved holdings, an off-grid opening
  holding kept by an add versus sold by weighted zero, or terminal outcomes.
- The compiled comparison requests default retention and compares only
  final_equity, total_return, max_drawdown, n_trades and execution_seed.
  It establishes neither retained return/trade equality nor FIFO details.
- Walk-forward extraction checks the reproduction key. It never promotes
  that extracted candidate. Calling the already completed session again is
  not recovery from an interrupted or failed same-format attempt.
- Inspection is compared only on returned quantities, not sizing evidence
  or a before/after persistent-table observation.
- One-effective-step sensitivity is tested using constructed payloads.
  The lifecycle's executed identity contrast is fractional versus whole,
  not a one-step change followed through saved reopen and promotion.
- The three new sizing tests do not assert the fractional diagnostic mapping
  field by field and in its summary. The promised target-semantics and
  compiled-accounting topic extensions are absent from this change.

Existing whole-unit tests and source inspection cannot substitute for these
fractional witnesses. The underflow defect in F2 is a concrete consequence
of leaving the diagnostic part to the arithmetic oracle.

Correction: supply small independent witnesses for those listed acceptance
items, in the existing suitable topic files and/or the evidence probe as
appropriate. Compare complete retained return and closed-trade values on
the supported compiled path; actually promote a walk-forward candidate;
provoke and recover a same-format failed attempt; compare inspection
evidence; and exercise the named fractional lifecycle edges. Use hand
arithmetic or frozen independent expectations, preserving existing tests.
Record one result/pointer for each acceptance item in LDG-3350's evidence.
Do not defer these items to the private replay or label them passed because
the current probes are green.

The reviewer separately ran a small fractional bar-native book through both
verbs, a partial reduction and a zero target, with retained returns and
closed trades: canonical R and selected spot-FIFO were identical. That
supports the implementation, but does not supply the missing lasting
witnesses or the other lifecycle checks above. No divergence was observed.

### F4. The scaled weighted budget is computed twice

Severity: low. Blocks: no. Product defect: no incorrect numerical result
observed; a coding-shape and implementation-claim issue.

Evidence: `R/strategy-helpers.R:697`, `R/strategy-helpers.R:703`,
`inst/design/contracts.md:1600`.
Authority: Cut 44 decision (9) and optimization shape 5.

The scale is computed once, correctly. However, the complete
`requested_value * scale` vector is computed for pre-floor evidence and
then recomputed to select the fractional budgets. Thus the installed claim
that budgets are computed once is not literally true on a mixed call.

Exact correction: introduce `scaled_value <- requested_value * scale`
immediately before pre-floor computation, use
`pre_floor_quantity <- scaled_value / price[valid]`, and pass
`scaled_value[fractional]` to `ledgr_target_step()`. This keeps the original
multiply-then-divide order, diagnostics and whole-unit arithmetic.

## Check-by-check assessment

1. **Arithmetic and independent inputs: clean.**
   `R/quantity-step.R:146` implements the represented weighted cost and the
   represented target-minus-holding add cost, the quotient refusal and zero
   budget special case of synthesis Section 3. It does not substitute a
   nominal increment or epsilon.
   `dev/bench/v0_2_3_cut44_precision/sizing_oracle.py:63` rounds exact rational
   operations using integer arithmetic; it shares no numerical kernel with
   the R implementation. Its bisection evaluates the specified predicate
   directly. The generated inputs cover all seven digit counts, adjacent
   values, upper bounds, signed zeros, invalid inputs, underflow and large
   held-position plateaus. The accepted bound and decision-price budget are
   the right inputs for this claim; these tables make no claim about real
   portfolio capacity or typical search frequency. No Type 2 concern found.

   Fresh oracle generation reproduced 39,022 grid, 20,980 budget and 48,386
   add rows, byte-equal to both recorded platform directories. Product
   comparison: zero differences on 20,942 weighted, 48,384 add and 35
   whole-unit control rows; frozen comparison: zero on 237 weighted and
   378 add rows. Search counts were respectively 72 and 7,741, and 52 and
   99 on the frozen table.

2. **Frozen provenance and planted faults: clean.**
   `dev/bench/v0_2_3_cut44_precision/sizing_freeze.R:42` selects rows using fault outcomes, but copies all
   expected statuses and bits from the oracle tables. It does not record
   product outputs. Regeneration reproduced the committed fixture byte for
   byte, sha256
   `bbc6301297a9d25c88c4250a85b12420def65370fb8da6853c1595690552af01`.
   The provenance describes this honestly. The four existing planted R
   rules fail the frozen table as recorded: quotient 108/192 weighted/add
   differences; one-neighbour 52/84; no upper bound 48/57; nominal increment
   0/136. The exact candidate passes. Full-table counts also reproduce the
   README. These were the existing planted variants, not edits to an
   installed library.

3. **Wiring, budgets and atomic refusal: clean except F2 and F4.**
   `R/strategy-helpers.R:688` computes the common scale before selecting
   fractional elements. Weighted sizing uses the scaled requested value;
   add sizing uses add_value. Whole instruments still take the original
   floor expressions, without the fractional range/budget check. The new
   branch does not alter keep, leaver, unavailable-price or zero-weight
   handling. Notes are published only after both sizing branches at
   `R/strategy-helpers.R:766`, so an error cannot return a partial target or
   publish a skip note.

   An additional mixed scaled probe used equity 100, a held unavailable
   exposure of 80, weights 0.4/0.4/0.2 and prices 3/7/unavailable. It returned
   3.3 fractional units, 1 whole unit and the held 8 units. Every evidence
   field of the whole instrument equalled the no-policy call, for rebalance
   and add. Raising equity beyond the fractional range refused with both
   contracted classes and left the notes environment unchanged.

4. **Diagnostic fields: ordinary cases clean; F2 and F3 prevent full signoff.**
   The code retains requested and pre-floor target units, full returned
   targets, position_before and price. Ordinary collapsed held adds remain
   holds with sizing_rounded; ordinary positive collapsed adds from zero
   have the addition reason. No new field or reason vocabulary was added.
   The positive-underflow reason and its summary count are wrong. A zero
   add preserves its target and existing reason. The arithmetic table alone
   establishes none of these diagnostic assertions.

5. **Whole-unit controls: clean.**
   Fresh omitted, NULL and all-ones runs each reproduced the workstream 73
   Windows control byte for byte: 72,522 recorded cells per spelling,
   including config identity, snapshot root, targets/diagnostics, fills,
   ledger and equity, through both verbs and clocks at zero and nonzero
   costs. Recorded declaration-build and sizing-build controls also equal
   the corresponding Windows and Ubuntu references. The edited binding-list
   expectation adds quantity_step_rule and shifts type positions exactly;
   it retains exact membership/type checking and is a contracted addition,
   not a weakening.

6. **Declaration and normalization: clean on constructor output.**
   `R/quantity-step.R:29` refuses unnamed, empty, dimensioned, nonnumeric,
   parameter-reference, duplicate/blank/missing/unknown-name and nonliteral
   step inputs with the contracted classes and useful offending-entry
   detail. All eight admitted literals normalize correctly. Whole units
   leave no field. Dropping a valid snapshot instrument outside the fixed
   experiment universe is allowed by decision (2)'s snapshot-name domain
   and decision (4)'s effective-policy identity rule: it cannot affect this
   experiment. It is not a fallback for an unknown snapshot ID. Membership
   universes retain the full possible execution axis before normalization
   (`R/experiment.R:327`).

7. **Stored form and identity: clean except F1.**
   The fractional policy has the three required members, sorted IDs and
   integer digits/version, with the specified canonical bytes. The reader
   rejects the tested noncurrent, extra-member, unsorted, repeated, empty
   and wrong-type policies without sorting or coercing them into validity.
   Returning members in one named-list order makes comparisons independent
   of raw JSON member order. Explicit null presence remains an untested
   noncanonical escape.

   Constructed identities change for a one-effective-step change:
   config_hash, experiment_hash/session_id, train/test candidate_key and
   reproduction key. Whole-unit projected identities stay unchanged and
   cost identity is untouched. The executed before/after-reopen/promotion
   sensitivity evidence is incomplete as detailed in F3. Fresh
   identity_probe output equals the 37-row declaration-build record;
   the committed comparison records 36 equal identities versus workstream
   73, only the fingerprint differing.

8. **Store binding and refusals: clean.**
   Rule 7, store schema 129 and saved-sweep schema 7 remain unchanged;
   quantity_step_rule = 1 joins the fingerprint. The sizing-build
   fingerprint digest is
   `f0aad09b8c11c9b042f217ae3d041814976dbd03f125ca2d50d2ce28b87b2773`.
   New synthetic stores written by each installed build opened on their
   own build and refused on the other with ledgr_store_rebuild_required.
   No migration, older-store reader or new DDL was introduced.

9. **Carriers: no missing production route found; F1 and F3 qualify proof.**

   | Carrier | Inspected hand-off |
   | --- | --- |
   | Experiment to run config | `R/backtest.R:233`; strict construction at `R/backtest-config.R:334` |
   | Sweep and workers | `R/sweep.R:1460` payload; execution at `R/sweep.R:1795`; success and failure provenance at `R/sweep.R:1497`, `R/sweep.R:1581`, `R/sweep.R:1941` |
   | Sweep metadata and save/open | `R/sweep.R:445`; both JSON policies read and compared after shared-reader normalization at `R/sweep-persistence.R:740` |
   | Retained attribute copying | Existing execution_assumptions copying at `R/sweep.R:1012` carries the policy; row selection probe passes |
   | Candidate key and promotion | `R/sweep.R:692` binds it explicitly; `R/sweep.R:817` replaces the destination experiment policy, including whole-unit candidates |
   | Walk-forward base config | `R/walk-forward.R:470` |
   | Train and test identities | `R/walk-forward.R:629`, `R/walk-forward.R:715`; explicit policy binding at `R/walk-forward-identity.R:59` |
   | Linked-run reconstruction | `R/walk-forward-inspection.R:267` reads the linked run's recorded policy into provenance |
   | Committed-run preparation | `R/backtest-runner.R:714` prepares one aligned digit vector |
   | Shared fold and context | `R/fold-loop.R:77`, `R/fold-loop.R:279`, `R/pulse-context.R:36`, `R/execution-spec.R:303` |
   | Experiment-derived inspection | `R/pulse-snapshot.R:357`, then the sweep payload/preparation and the same fold core |

   The lifecycle rerun confirms Windows worker sizing, sweep save/open,
   ordinary sweep promotion into same/whole/different declarations,
   reopened fills and policy, and walk-forward extraction. There is no new
   execution-mode branch or second fold engine. Source inspection supports
   policy preservation on recovery; the fractional recovery witness is
   still missing, not counted as passed.

10. **Public surface, inspection and literal targets: clean within F3's limit.**
    The only new sizing input is the private digit hand-off. Preflight
    refuses direct strategy access to it (`R/strategy-preflight.R:399`).
    There is no helper override, snapshot column, public context field or
    inspection argument. Experiment inspection uses the shared fold's P2
    capture and memory handler; snapshot inspection remains whole-unit.
    The existing probe confirms first-pulse quantity equality and the
    snapshot distinction; source confirms no persistent output publication.
    Raw off-grid targets fill literally. Supported compiled admission is
    unchanged and declared sessions still refuse at preparation.

11. **Behavior on both clocks: partly established, not fully passed.**
    Whole-unit controls cover both clocks; the fractional lifecycle covers
    declared-session runs and bar-native sweeps with actual fractional
    fills. Source retains the original keep/reservation/leaver/price and
    action-threshold logic. The missing fractional edge-case assertions,
    terminal outcomes and recovery are F3, rather than a claimed pass or a
    replay-dependent deferral.

12. **Tests and records: authentic but narrower than complete acceptance.**
    New blocks are in existing topic files, with arithmetic expectations
    from the independent frozen table or small hand calculations. No
    previous setup, fixture or expectation was weakened; the sole changed
    previous expectation is the exact fingerprint binding list. The
    declaration, identity and disclosure additions are appropriate.
    F1/F2 expose missing boundary/diagnostic cases; F3 identifies absent
    fractional contract witnesses.

    Recorded counts agree with the files: declaration probe 212/0 on both
    platforms; installed probe 211/0; lifecycle 22/0 Windows and 20/0 Ubuntu;
    declaration suite 8,382 expectations with the stated single binding-list
    failure in each debug mode, corrected topic run 205/0; sizing suite
    8,407/0 in both modes. Sizing tests on the declaration-only build record
    five failures and two errors. The two platform lifecycle records agree
    on the 36-fill digest. No claim is made here to have independently rerun
    the recorded whole suites, debug comparison or lint.

    The README's unqualified compiled-equality description exceeds its five
    compared scalar columns; its collapsed-add description needs F2's
    qualification. The ticket's completed status does not establish the
    omitted acceptance items. Other inspected numeric counts and identity
    descriptions agree with the supplied records. The record explicitly
    reports the two Ubuntu worker checks as not run because mirai was absent.

13. **Installed text: mostly correct; F1, F2 and F4 are exceptions.**
    Contract groups, experiment/target/inspection help, condition reference,
    NEWS and the article describe the implemented step set, whole-unit
    default, identity, raw-target behavior, range refusal and action
    tolerance. The generated help matches its source comments. There is no
    speed or crypto readiness claim. The decisions bridge, pipeline and
    macro plan leave the cut open and keep sizing basis/affordability with
    their owners. Correct the strict-reader, collapsed-add and budget-once
    overstatements as above; do not weaken the accepted behavior to match
    the defects.

14. **Seven shapes: bounded exception confirmed; shape 5 has F4.**

    | Shape | Changed sizing/fold lines |
    | --- | --- |
    | 1. One-row frames | No new per-instrument frame/list-row construction; the kernel returns typed vectors |
    | 2. Repeated full-table subsets | No new table scans; digits prepared once on the run axis, with one match only for a different context axis |
    | 3. Scalar parsing/formatting | No new timestamp or value parsing in the fold/helper |
    | 4. Per-row JSON | No new JSON in the fold/helper |
    | 5. Discarded/recomputed work | Scale and run-axis digits hoisted correctly; scaled weighted budget repeated (F4) |
    | 6. Quadratic validation | No pairwise validator introduced |
    | 7. Environment-vector scalar writes | New search buffers are local vectors, updated by vector indices |

    The sole new loop is bisection on the subset not bracketed by the
    vector neighbour check (`R/quantity-step.R:180`). Its iterations are
    bounded by the fixed integer search interval, not bars or candidates;
    at most 53 is a valid upper bound. Measured searched-element counts
    exactly reproduce the record. The two touched fold hand-offs only
    carry the prepared vector. The saved-sweep reader adds work inside an
    existing cold candidate loop; it does not add a fold-path loop.

## Deferred checks, neither passed nor failed

- **Paired timing:** no record yet to recompute against pre-frozen A/A
  bounds; host-process validity, pair count, attempt retention and retry
  disposition cannot be assessed. No timing job was run.
- **Private final-core replay:** no replay completion/coverage, collapsed-add,
  range or affordability counts, public-adapter capability list, durable
  reread or first-failure verdict can be assessed. Nor can the absent
  committed replay record be checked for counts-only privacy. No private
  data or private checkout was opened.
- **Post-replay final verification:** LDG-3352 remains open. The inspected
  suite records concern the installed sizing build; they are not the owed
  final verification after replay or after review fixes. The concurrent
  commit-specific package-check logs were unavailable/locked when read;
  their success is not asserted. No package check was started.

These are the timing and private-record clauses of `review.reason`, and
the subsequent final-verification review point. The separate public
evidence gaps in F3 are reviewable now and are not included in this deferral.

## Execution record and limits

All ledgr execution loaded only the named installed libraries; no
load_all(), product edit, commit, push or branch change was made. Only this
report was written inside the review checkout. Fresh evidence outputs used
new reviewer-ws74 names in the authorized synthetic scratch area.

Ran on Windows:

- sizing_oracle.py; dir_equal.R against the Windows and Ubuntu tables;
  sizing_freeze.R and files_equal.R against the committed fixture.
- sizing_check.R product against the full and frozen tables using
  cand-3350-a; sizing_demo.R's exact and four planted rules against both.
- step_policy_probe.R installed mode: 211 checks, zero failures;
  lifecycle_probe.R: 22 checks, zero failures, including both worker checks.
- control_cases.R on cand-3350-a, omitted/NULL/ones, and byte comparisons
  with workstream 73; inspected matching recorded platform controls.
- identity_probe.R on cand-3350-a; compared its 37 identities with the
  declaration-build record and the committed base comparison.
- store_refusal_probe.R writes on cand-3347-b and cand-3350-a, then own-build
  and cross-build opens in separate processes.
- run_suite.R for five individual topic files, debug enabled before load:
  config construction 193 expectations, execution/feature identity 164,
  strategy outputs 262, plan/result disclosure 68, store/codebase gates 41.
  Total 728 expectations, zero failures/errors/skips.
- Direct installed-library probes for explicit-null config/candidate
  identity, mixed scaled sizing and note atomicity, positive-underflow add
  diagnostics and durable summary, and fractional compiled retained parity.
- Read and compared the supplied diff, base/current design and fixture
  provenance, evidence scripts, committed records and the exact named
  external synthetic records. Routine failed path/quoting reads were
  corrected; an early R -e quoting error occurred before library load and
  the intended probes were rerun successfully via stdin. Windows startup
  locale warnings did not change the recorded equality results.

Did not run: a whole suite, package build/check, timing, private replay,
independent Ubuntu execution, or a fresh debug-comparison/lint job. Did not
mutate the installed implementation; planted-fault evidence uses the
existing candidate variants. The full fractional edge/recovery/identity
witnesses enumerated in F3 were not run and remain required.
