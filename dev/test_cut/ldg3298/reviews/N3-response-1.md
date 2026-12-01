N3 review round 1 response

- N3-1 — fixed: `ledger/N3.csv` records LCL-0547 absorbed by LCL-0252, including both transferred decoder rows, and names LTB-0254's actual counters and corruption assertions. The integrated LCL-0252 scope already contains the full diagnostic-validation clauses.
- N3-2 — fixed: `test-verification-store-and-codebase-gates.R` LTB-0270 restores the complete source-line scan and file:line comparison; `fixtures/schema-version-literal-census.csv` is byte-identical to cdf04d56. LCL-0268 and the ledger describe the restored oracle.
- N3-3 — stopped (contract anchor only): `test-documentation-example-style.R` LTB-0126 now checks the four previously checked articles by maintainer decision and passes both debug modes. No contracts.md anchor states all of its generic lint rules; adding that authority is outside N3's permitted files. The checks remain pending the integrator's contract repair.
- N3-4 — fixed: decoder LTB-0557/0558/0560 ledger rows record LCL-0543/LCL-0545 as `kept` through F2, rather than absorbed by the new local subclaims.
- N3-5 — fixed: store/codebase header points to `test-persistence-current-format.R` LTB-0263 and `test-snapshot-identity.R` LTB-0254; validation header points to `test-result-fills-and-sweep-restoration.R` LTB-1844. These files and blocks exist.
- N3-6 — fixed: LCL-1607/1619/1621/1622/1623 scopes use proper function names and prose; LCL-1636 and its PBO title say recorded reference; the scoring comment loses its history wording. Every N3 review/heavy marker has a specific one-line reason.
- N3-7 — fixed: unchanged LTB-0485 declares restored LCL-0475 in fast in `test-result-standard-metrics.R`; the duplicate arm leaves LTB-0011. `reports/N3.md` and the table below explicitly disclose both review-to-heavy metric-oracle transfers.
- N3-8 — fixed: `reports/N3.md` names the loss of write_in_loop from deleted LTB-0016 and the lack of a surviving N3 detector; `ledger/N3.csv` follows the integrator's suspended LCL-0014 disposition.
- N3-9 — fixed (disclosure): `reports/N3.md` records 8.10 s fast against 7 s, keeps LTB-0331's review placement for the maintainer to decide, and records the current scoring-block times. No budget or profile exception is claimed approved.

All nine owned files pass with debug off and on against the installed build.
The claims generator passes. The three clean preview conditions pass and all
12 refreshed metric fault conditions are detected; the summary retains 19
selected detections overall. No commit was made.

## For the integrator

- In `ledger/integrator.csv`, replace the obsolete LCL-0547 absorption into LCL-1604/1605 with LCL-0252. Reconcile N1's `kept` ends for the removed LCL-0547; N3's ledger already points to the surviving full scope and assertions.
- Promote the accepted generic documentation-lint rules to the appropriate contracts.md rule group, then align LTB-0126's rule and LCL-0126's source. Current example-style text does not state them; N3 cannot edit contracts.md. The four articles with disabled chunks remain routed to product cleanup.
- Decide the 1.10 s fast-budget excess, LTB-0331's review placement and the two review-to-heavy metric transfers below. Check suite-wide write_in_loop coverage; N3 no longer detects it.
- Regenerate `tests/claims-index.md` after integrating. The generator was verified clean; its generated artifact is left to integration.

## Narrowing table

| Claim / source | Narrowing or profile change | Disposition |
| --- | --- | --- |
| LCL-0381 -> LCL-1620 (LTB-0391) | Plan retains only read membership columns; memo retains one barrier plane per mask. These source-shape assertions are removed; cutoff answers and barrier reasons survive. | Accepted removal; now ledgered as `narrowed`, awaiting the maintainer's narrowing-table decision. |
| LCL-0404 -> LCL-0126 (LTB-0414) | Causal-history article content and committed-output pins are removed; disabled-chunk and error-passthrough checks survive. | Accepted removal; now ledgered as `narrowed`, awaiting the maintainer's narrowing-table decision. |
| LCL-0126, expanded registration | Disabled-chunk/error-passthrough scanning returns from every article to causal-history, survivorship-bias, corporate-action-cash and corporate-action-adapter-authoring. Other documentation scans retain their populations. | Maintainer decision, 2026-12-02. Four articles with disabled chunks go to product cleanup. |
| LCL-0321 -> LCL-1600 (LTB-0331) | Fast -> review; architectural branch-census assertions survive. | Work row explicitly says review; the budget/profile exception is still routed to the maintainer. |
| Unregistered metric-oracle rows at old lines 241 and 276 -> LTB-0011 | Review -> heavy_protocol for summary/comparison/run-list agreement and geometric risk-free conversion. Assertions survive on the existing durable metric fixtures. | Accepted merge target; explicitly disclosed for the maintainer. |
