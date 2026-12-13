**Verdict: CHANGES_REQUIRED**

Type 1, provisional pending the maintainer reading this report with the brief. Reviewed the files at branch `claude/ws17-diagnostic-records`, ref `ba0cfbced127126af5eb0f4e2171cafefad9ce92`. Git refused ownership; I read the files and HEAD/ref directly, changed no git configuration, and make no clean-tree or commit-diff claim. The remedies below implement the accepted synthesis; none asks to reopen its design.

**F1 - High: opening anchors and exception validation have no complete publication owner.** Decisions (4)-(6), LDG-3341 scope (c)/(e), LDG-3342 scope (b). `R/backtest-runner.R:494-507` invokes `run-resume.R` before entering the fold transaction. That code posts openings; they are not posted by the fold. A strategy exception rolls back the fold but leaves those openings (`fold-loop.R:1114-1126`). Anchors written only by terminal transfer would disappear while their opening ledger rows survive. The new completeness check would then refuse a valid FAILED attempt. This is the third lifecycle gap beyond the two P1 record limitations in input (f).

Also, today's exception writer calls the validating store-summary reduction after rollback (`output-handler.R:560-569`). Replacing that reduction with a producer summary removes its validation unless explicitly retained there. The proposed explicit call inside the fold transaction cannot cover it. The no-pulse branch drains its writer and returns early (`fold-loop.R:839-844`); it also needs an explicit validation owner after this refactor. The permitted registration/restart empty initialization is a separate exception.

The focused probe confirms surviving opening postings after a strategy exception and coverage validation both inside a transaction during initialization and outside it after failure. Relevant authority: `contract-persistence-fold-evidence`, synthesis 2.1, 2.2 and 2.4.

Replace decision (5)'s publication-location sentence and LDG-3341 scope (c)/(e) with:

```yaml
      On the normal fold path, including a no-pulse fold and a stopped
      prefix, explicitly validate persisted evidence after the terminal
      writes and before the fold transaction commits. After an unexpected
      fold error rolls that transaction back, the exception writer reduces
      its row with the same summary function and explicitly validates the
      persisted exception evidence where the store-summary call validates
      it today; preserve original-error precedence and existing exception
      handling. Known-empty registration and atomic attempt initialization
      write empty summary/coverage directly without validation.
```

Add to LDG-3342 scope and acceptance, and replace input (f)'s opening description accordingly:

```yaml
      Opening anchors are published with the opening ledger postings at
      the initialization/replacement boundary in R/run-resume.R, in the
      same transaction, using the configured position and each instrument's
      last opening posting sequence. Terminal transfer writes only the
      accepted P1/P4 anchors. An exception or preparation failure after
      opening publication retains valid opening anchors; a fold rollback
      retains none of its P1/P4 anchors. Restart clears and republishes
      both kinds once. Demonstrate these states, a no-pulse fold, and
      committed-fold finalization recovery without callbacks or a new
      diagnostic guard on recovery. Enumerate configured zero openings
      separately: no ledger event or anchor is fabricated for them.
```

**F2 - Medium: fixture equality is being called proof of an entire omission path.** Decision (3), LDG-3340 boundary-map acceptance and LDG-3342 exact-output acceptance. A family can demonstrate capture of one disposition, not establish that all accepted producer/cutoff states on that path are covered. The stop rule currently triggers on unequal outputs, not on a missing proof with equal sampled outputs. Synthesis 2.1 requires the latter too. The particularly exposed path is a carried opening followed by its first P1 disposition or P4 fill: the configured position and lot net are different authorities until that first event. A proof must establish capture, ordering, and the transition, not just ledger arithmetic.

Replace decision (3)'s proof/return sentences, and use this condition in the two acceptance items:

```yaml
      Omission is authorized per producer path only after the boundary map
      establishes, from the producer and its hand-offs, the exact net owner,
      complete boundary keys, canonical last-event selection and decision
      cutoff for every admitted case on that path. Frozen family equality,
      including position bits and zero signs, witnesses this argument; it
      is not by itself a proof of the path. A missing proof or unequal
      witness stops the path and returns to the maintainer before it ships,
      even if the other sampled outputs agree. The choices remain repair
      or physical residual holds through a separately proved end boundary.
      No fallback implementation is required in advance if every path is
      proved. No unproved path is omitted and no expectation is weakened.
```

This makes the all-omission plan a conditional implementation of the accepted rule, rather than a waiver of it.

**F3 - Medium: whole-boundary eligibility omits the second explanation condition.** Decision (8), LDG-3343 scope. Synthesis 2.5 requires both a whole boundary and an anchor exact for the economic prefix. The draft states only the former. With a carried lot of `0.1` and configured position `(1000 + 0.1) - 1000`, the installed build completes: diagnostic position bits are `00a099999999b93f`, while `ledgr_availability_positions_timeline()` returns `9a9999999999b93f`. An opening anchor must contain the former; the economic projection uses the latter. The complete opening boundary therefore does not justify substituting that anchor. This probe establishes unequal dependency nets, not a changed public explanation row on this particular nonzero-holding fixture.

The timeline helper also serves standalone availability (`availability-results.R:468,552`); replacing that helper wholesale would exceed the explanation-only scope. Relevant authority: `contract-result-read-surfaces`, synthesis 2.5.

Replace decision (8)'s eligibility sentence and the corresponding LDG-3343 scope sentences with:

```yaml
      The explanation-only position lookup may use an anchor only when
      the economic cutoff takes every coalesced boundary whole and that
      anchor is proved exact for the accounting-derived economic prefix.
      Keep today's projection inside a boundary and on any unproved
      producer prefix, including a carried opening whose configured net
      differs from its opening-lot replay. Freeze that carried case and
      demonstrate that the eligibility check prevents substituting its
      configured opening net for the replay net. Preserve the shared
      standalone availability path and its existing validation boundaries.
```

**F4 - Medium: the prohibition on changing fixtures/expectations blocks the required format update.** Decision (12), LDG-3342 last acceptance. `test-persistence-current-format.R:8-27` pins schema 128 and its complete catalogue; its fingerprint fault also pins codec rule 1. Adding two tables, changing nullability, dropping an index and bumping the version necessarily changes those approved format expectations. "Fixture, fault and expectation otherwise unchanged" also needs a distinction between the physical injection and the corruption property it witnesses: the existing order test damages compact hold rows that will no longer exist. Returning these unavoidable changes as unexpected cases leaves implementation instructions contradictory. This is an authorized format change, not permission to weaken a product test (`tests/README.md`).

Replace decision (12)'s test-movement sentences and LDG-3342's last acceptance with:

```yaml
      LDG-3340 inventories stored-table tests and maps each existing
      behavior, corruption property, refusal class and required message to
      the new form. Preserve their input scenarios and logical expectations;
      change a physical injection only as needed to damage the same
      property in the new evidence, and show that its detector still fails.
      Explicit format exceptions: update schema/version/codec literals,
      fingerprint probes and the two persistence-current-format catalogue
      fixtures to the accepted DDL. Review the catalogue value diff against
      that DDL and update PROVENANCE.md with the extraction command and
      authority; do not silently regenerate other pin fixtures. Any logical
      expectation that cannot be preserved returns to the maintainer.
```

**F5 - Medium: the ticket schedule separates arms that the protocol requires to alternate.** LDG-3340 final acceptance requires the base records before WS72; LDG-3210 says it runs the candidate arm against those records. Decision (13), synthesis Section 5 and `dev/bench/timing/protocol.R:110-120` instead require adjacent base/candidate slots, with arm order alternating by pair. A base window before implementation and a candidate window days later cannot be that record; host drift can change the ratios. The higher-level decision is correct, but the tickets do not carry it out.

Replace LDG-3340's final acceptance with:

```yaml
        Register the protocol, frozen inputs and queries, exact output
        projection with every excluded wall-clock field named, endpoints,
        phase sampler, thresholds and checker before the first slot. Probe
        each gate and the host rule with failing records. Run the base A/A
        and entry measurements only when the maintainer releases the host;
        otherwise leave this item open while LDG-3341 proceeds on items
        1 to 5. Entry measurements do not supply the denominator of a later
        separately run candidate window.
```

Replace LDG-3210's candidate-arm scope sentence with:

```yaml
      Run one complete base/final-candidate paired record on the shared
      harness, with at least eight fresh-process pairs per gated cell and
      adjacent arms in alternating order. Use the pinned base installation
      again in these slots and compare candidate median with base median
      from this same valid record. Retain the registered A/A, host checks
      and no-retry rule. Entry output oracles remain frozen artifacts.
```

Add to LDG-3210's records acceptance:

```yaml
        Record used and allocated producer/writer buffer capacities as well
        as stored row categories, including zero residual-hold counts when
        applicable. Report the six Cut 41 cells without applying a new
        pass/fail threshold to their invocation-time or peak records.
```

**F6 - Low: "no process state survives a read" contradicts the retained proof.** LDG-3343 last acceptance, decision (8). `backtest-handle.R:21-22,254-269` retains the diagnostic validation cache across operation scopes; decision (5) and synthesis 2.5 expressly preserve its persisted-state discipline. Literal compliance with LDG-3343 would remove that proof reuse and could defeat the later-read gates.

Replace "no process state survives a read" and "no state is kept between reads" in this ticket with:

```yaml
        No new prepared provider, position timeline or mutable query cursor
        survives an explanation read. Preserve the existing diagnostic
        validation proof and its persisted-state/transaction invalidation
        rules; this ticket adds no other cross-read state.
```

**Checked against the questions.**

- **Clause ownership:** 2.1 maps to decisions (2)-(4)/(7), LDG-3340/3342; 2.2 to (5)/(11), LDG-3341/3342; 2.3 to (5), LDG-3342; 2.4 to (6), LDG-3341; 2.5 to (7)/(8), LDG-3342/3343; 2.6 to (2)/(7) and the identity section, LDG-3342/3344; Section 3 to LDG-3344; Section 5 to LDG-3340/3210 and both close reviews. The gaps and conflicting conditions are above. Decisions (14)-(15) are scope/stop rules, not additional deliverables. The remaining implementer choices are mechanical SQL plans, typed DDL details, batch sizes and sampler implementation; they cannot weaken the accepted checks.
- **Departures:** the three rounding changes are explicit and match revision 2: running scale, configuration-checked opening outside the chain with its postings merged into the first compared boundary, and nonfinite/large-count refusal. `2^1022` is not made a hard ceiling. Omitting a separate ordinal is supported by `lay$dec0 + k` for residuals and compact rows (`fold-loop.R:975,1051`); the field-map return condition handles a counterexample. All-hold omission is conditional on F2. The five NOT NULL fill fields follow accepted actual fills; holds, rejections and final-pulse no-fills must not be sent to that table. They are a physical constraint strengthening, not a change to the logical trace. Schema 129/codec 2, key retention and optional-index removal match 2.6.
- **Boundary map:** no fourth lot-changing event type was found. Cash-only corporate-action posting retains positions; both disposition routes call the same kernel and install its net; P4 copies `book$net_by_inst`, including continued-window fills. P1's changed-net buffer really lacks event association and cannot represent equal-net/sign-only changes; repeated writes to one pulse slot would need canonical last selection. However, the current public P1 producers only dispose live positions to zero: scheduled disposition runs first, lifetime resolution then sees what remains held, and one disposition block refuses duplicate parents. Several settlements in one pulse do not by themselves demonstrate repeated same-instrument changes. The prototype's 2-then-3 helper witness is not a public corporate-action execution proof. F1 supplies the omitted publication lifecycle; F2 requires actual reachable producer witnesses or an explicit reachability argument.
- **Keys and coverage:** the proposed phase key distinguishes opening/P1 on the first pulse; disposition-to-zero is retained; coalescing plus last-event association handles several events. All-hold and all-physical blocks need headers, skips/empty axes need none, and stops certify only actual decision extents. The six checks of 2.2 are explicitly assigned, including interval/singleton coverage, axis-conditioned closes and a bidirectional anchor-key check. A recording key plus its ledger event can support economic-time lookup, but only with F3's eligibility and ledger-derived whole-boundary test. The durable file/WAL token is table-independent and can cover the new tables; explicit transactions and unavailable tokens still disable reuse. No new proof token design is needed.
- **Summary and split:** no arithmetic obstacle to WS71 was found. The sizing buffers can feed one sequence-ordered terminal reduction; counts must include empty-ID decision disclosures while sizing's decision-time domain excludes them. Do not introduce per-pulse floating subtotals. Empty registration, exception, stale/frozen, unavailable and restart cases are named. WS71's unchanged-store/summary claim is independently reviewable; WS72 necessarily reruns parity with the new representation, rather than redoing that implementation. LDG-3342 is large but one coupled codec transition; schema, writer, validator and decoder must land together because there is no dual-format runtime. Resolver preparation can be its first internal step.
- **Resolver and gates:** a grouped resolver is plausible: the existing validator already groups partial/complete-set ranks and interval precedence, and the provider supplies the normative member-then-held ordering. Neither that code nor the complete-set prototype establishes the new resolver's complete cost. Decision (15) is sufficient to prevent shipping a miss; a measured resolver before accepting LDG-3342 would reduce implementation risk, but is not an additional gate imposed by the accepted synthesis. All numeric gates match: validation 0.75 s, real-run memory 1,536 MiB, later full 1.60, later history 1.05, first full/history 1.05, later/first point 1/2 s. The scale-memory and integrated-peak questions remain record-only. The six-cell slower-than-noise disclosure is a record, not a new gate. History 1.05 remains unshown (estimated anchor-only 4.4 s versus about 4.19 s); filtered decode improvement is in scope, and a miss returns with the provider-reuse question. It cannot be declared unreachable or passed from the point-query measurement.
- **Oracles and tests:** standard frozen data plus explicit binary-double projections can discriminate changed value, zero sign, order and sequence. "Outside any runtime reader" must mean the comparison reads frozen artifacts: extracting them executes the pinned base's public readers before product edits. It cannot literally prohibit those extraction reads. The seven original proof families and all WS17 additions are assigned, including both private runs; none can be replaced by an aggregate timing result. The inventory must include direct table users in `test-persistence-fold-evidence.R`, `test-persistence-current-format.R`, `test-persistence-completion-evidence.R`, `test-result-reads-and-explanations.R`, `test-verification-terminal-and-snapshot-gates.R`, `test-fold-core.R`, `test-event-staging-and-parallel-sweeps.R`, `test-context-inspection.R`, `test-context-feature-path.R` and `test-context-planes-and-strategy-state.R`. Physical risk rows, stop-row damage/restoration, sequence rollback and transfer-failure boundaries stay meaningful. Compact order/association damage needs F4's representation mapping; schema goldens need its explicit exception. No source-reading test, timing assertion or new test framework is authorized. The seven optimization shapes are assigned to touched producer, validation and reader lines; grouped preparation and bounded typed publication are required, not established by this draft.

**Execution and limits.** Read the brief's required design/code/test sources and searched consumers independently. Ran only the short, single-threaded installed-library probe [review43_probe.R](review43_probe.R), with final output [review43_probe.txt](review43_probe.txt): carried dependency bits, zero opening, exception transaction sites and retained opening posting. The zero-opening run returns positive-zero holds despite its configured negative zero and has no opening posting; it is not evidence of a current signed-zero mismatch. Exploratory zero/nonzero-lot and signed-offset carry shapes were refused and were not used as witnesses. An initial driver-wrapper setup failed; the final probe sets one thread immediately after connection creation and reports it. R startup emitted locale warnings. No timing job, suite, package check, installation, full-history run, private E: store access, power-plan change, worktree edit, commit, push or stash was performed. No candidate implementation exists to verify. Review scripts, synthetic stores and saved outputs were written under `quiet-shared/reviews/` only.

## Installation note

Added by Claude, 2026-12-13. The text above is Codex's report on draft
`ba0cfbce`, verbatim. Its probe script and output
(`review43_probe.R`, `review43_probe.txt`) and its synthetic stores are
scratch on the maintainer's machine and are not in the repository; the two
links to them do not resolve here. All six findings are applied to cut 43
with the review's text; the cut's `cut_review` field in
[tickets.yml](tickets.yml) summarizes them and names what Claude added
beyond the patches.
