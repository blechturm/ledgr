# Content check of the verified-opening protocol: independent confirmation

Role: record · 2027-01-01, 02:00
Subject: `ddd3aadfa..3dd5ed537`, draft side only. Authority: forty-eighth
message. Reviewer: a fresh Codex session (Astra, high) that did not write the
change and saw synthetic stores only. Its report follows unchanged. Equality
of the real private pair is not part of it: the operator establishes that by
the preflight.

---

**CONFIRMED**

Reviewed `ddd3aadfa..3dd5ed537` in full. All nine checks passed using synthetic schema 134 and 137 stores.

| # | Check | Observed result |
|---|---|---|
| 1 | Generated identifiers | PASS. Different generated IDs across all four affected tables produced unequal v1 digests and identical v2 digests. |
| 2 | Member reassignment | PASS. Both a single move and a two-member swap preserving 2+2 membership counts were refused. |
| 3 | List validity and content | PASS. NULL, missing and ambiguous references, and duplicate list content were refused. Changes to universe, effective date, knowledge time and completeness were detected. |
| 4 | Multiplicity | PASS. Four original members yielded four joined rows, duplication yielded five, deletion yielded three. Both mutations changed the digest. |
| 5 | Remaining compared fields | PASS. Changes to `assertion`, `member`, `universe_id` and `gross_cash_per_parent_unit` were detected individually. |
| 6 | Trading status | PASS. Independent changes to `fact_id` and `supersedes_fact_id` changed the private digest. |
| 7 | Public parity | PASS. All six registered-versus-draft digests matched exactly, including both 800,000-fact stores. |
| 8 | Rule selection | PASS. Contrary registry rule/version fields had no effect. Wrong-rule digests were refused for all four fixture names. Preflight generated the expected version-4 receipt. |
| 9 | Scope and documentation | PASS. The registered tree is unchanged and identical to the original draft. The new draft differs only in the authorized projection and accompanying text. Protocol and rule descriptions agree with execution. |

**Blocking findings**

None.

**Notes**

- All 15 rewritten self-test cases passed. No retained refusal expectation became weaker. The four earlier cases still require both exact refusal messages. Their registry setup is narrower, so I independently repeated them with the complete synthetic registry. All eight refusals passed. The historical replay mode was removed as disclosed.
- `DESCRIBE SELECT * FROM` returned identical column names and types to direct `DESCRIBE` for all ten tables in both schemas. No v1 digest change arises from this substitution on the specified schemas and DuckDB 2.0.1.
- The preflight edit passes the fixture name into digest generation. Receipt semantics, integrity checks, economic comparisons, work labels, clocks, repetitions, thresholds and matrix remain unchanged.
- I did not inspect private stores, establish actual Sharadar parity, run economic comparisons, or conduct timed measurements. The checkout was unchanged.
