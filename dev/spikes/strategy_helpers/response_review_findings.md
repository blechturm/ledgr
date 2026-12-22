# Strategy helpers, stage 4 probe

Role: record, WS11 helper RFC stage 4, 2026-12-21.
Status: working evidence for the response review.
Authority: observations on the installed package only.

**Red on Cut 51.** An ordinary attached package changed a Tier 1 result on
workers and after recovery. Numeric source loss is independently reproducible
without a free user name. No composer, resolver or package change was tested.

Windows x64, installed ledgr 0.3.0 at `1ededc25`, R 4.6.1, DuckDB 2.0.1,
codetools 0.2-20, dplyr 1.2.1, rlang 1.3.0, mirai 2.7.4. From the repository
root with that installation on `R_LIBS` and `LEDGR_INTERNAL_DEBUG=1`, run
`Rscript --vanilla dev/spikes/strategy_helpers/response_review_probe.R --check`.
For a new record replace `--check` with a new directory. No private data.
The [runner](response_review_probe.R) starts fresh author and recipient
processes. On nine daily AAA bars at 10 through 18, one share filled at 11
adds seven to 1,000 cash by the final mark. Read each order as a quantity.
The reader opens a renamed copy, checks the text without trust, then recovers
only these synthetic strategies with trust and executes under fresh IDs.

| Observation | Evidence |
| --- | --- |
| With dplyr attached, `lag` bought one locally and two after recovery. Both hashes matched. Two workers ended at 1,014 against 1,007 serially. Both qualified calls and an inline local function reproduced. The numeric `setdiff` example agreed. | [Author and globals](response_evidence/author.csv), [workers](response_evidence/workers.csv), [recovery](response_evidence/recovery.csv) |
| The globals report omitted calls in `weights <- weights(params)`, `signal <- signal(ctx)` and a call after assigning a local number. All passed Tier 1 and failed on recovery. A nested default and masked operator changed fills under matching hashes. A captured `pi` changed fills with a different config. Captured `gamma` and a captured name matching a string failed. | [Recovery](response_evidence/recovery.csv), [cases](response_review_probe.R#L105-L145) |
| A threshold comparison with 1.0000000000000002 versus 1 produced two versus one. Same stored text, source and config hashes. Asking for the second strategy on the first ID returned two. | [Literals](response_evidence/literals.csv) |
| Preflight read an active binding and forced a delayed one before refusing each. Flag queries alone triggered neither. Re-sourcing changed the old list's outer call from two to one while its listed leaf still returned two. | [Binding counters](response_evidence/bindings.csv), [re-sourcing](response_evidence/resourcing.csv) |
| A reopened saved sweep had no committed run or exposed source field. Changing a Tier 2 capture changed promoted quantity without warning. Changing the body warned. Walk-forward sessions differed, train and test keys and seeds matched, test fills differed. | [Second store](identity_review.R), [saved](response_evidence/saved.csv), [promotion](response_evidence/promotion.csv), [walk](response_evidence/walk.csv) |

All nine CSVs reproduced. Appending `--gut` substituted only the qualified
lag control. The checker exited 1 on the author, worker and recovery rows for
that case alone. The tier became 2, the dependency was named and all paths
agreed. Existing design edits were included in the before/after scope check.
The [original probe](probe_findings.md) and its evidence remain separate.
This small fixture establishes examples, not prevalence or platform parity.
