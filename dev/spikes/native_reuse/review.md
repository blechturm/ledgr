# Native reuse · Independent Type 1 execution review

**PASS with findings. One design question returns NEEDS_TYPE_2.**
2026-12-22 · Fresh Claude CLI Fable 5.2, high effort, round 1. Condensed
by Codex. The Codex-drafted brief and review remain provisional pending
maintainer acceptance of the framing. No implementation approval.

**Independent checks.** [Clean replay](check.R) exited 0 with all three
CSVs reproduced. The [damaged reader](projection.R#L81) exited 1.
Both reported unchanged package scope. The 24 changed [exchange rows](evidence/exchange.csv)
were lines 2–7, 14–19, 22–27 and 34–39. Front, back and vector changed
value, restored fingerprint, fills and equity (1,002 ↔ 1,004). Built,
changed and alternate changed only in value and restored fingerprint.
The rule ignores the reversed band. The other four records stayed intact.

All ten values and fingerprints matched on both patches in both directions
and local repeats. Only built and alternate were equal among the 45 [pairs](evidence/pairs.csv)
per runtime. The [sender](worker.R#L80-L91) compares live promotion with
direct execution. The [receiver](worker.R#L107-L124) compares reference
and restored runs on full fills and equity. The [charter verdict](charter.md#decision-rule)
holds within that scope. Product reopen and promotion remain unproved.

## Findings

1. **Admission and delivery.** The [trace](../parameter_identity/observe.R#L5-L9)
   observes admission at `R/backtest.R:176`. Only the first weight, container,
   zero sign and nested maximum influence the [rule](worker.R#L41-L50).
   Delivery of every other attribute to strategy code remains unverified.
2. **Feature and seed coverage.** Every scored candidate uses `n = 2L`.
   No pair differs only in feature parameters. Seeds are recorded and
   compared. The deterministic rule cannot establish draw replay.
3. **Empty records and scope.** By inspection, compare top-level NULL
   and empty records against `R/strategy-provenance.R:36`. The scored
   exchange omits empty feature records, some typed empties, missing
   temporal values, non-ASCII names and levels, and refusal and depth
   boundaries. Equal inputs use two constructions on the same named API.
4. **Narrated evidence.** The first isolated run and the two observations
   motivating fixes lack CSVs. The sender comparison is a stop check.
   Distinguish them from the recorded exchange evidence.
5. **Record hygiene.** The reviewer saw an untracked directory. The
   environment table names versions without independently tying installed
   binaries to source. Both patches share binaries and one host. Keep
   the explicit writer available as the charter's alternative.

**Returned to Type 2.** Can plain vectors pass through until evidence
forces a rule, or should all admitted values be rebuilt in a fixed order
before execution and fingerprinting? Equal values can differ in bytes.
The execution verdict settles neither policy. PARAM-1 remains open.

**Recorder note.** The [freeze](README.md) completed locally at `90fd1b91`
during the review, naming the independent reviewer. The freeze discrepancy
in finding 5 is resolved.

**Disposition, 2026-12-22.** The maintainer accepted the review framing
and chose fixed construction for every admitted value. See the [separate
follow-up and reconciliation](probe_review_findings.md) for F1–F5.
