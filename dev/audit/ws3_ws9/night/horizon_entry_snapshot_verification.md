**2026-12-30.** Could numbering narrow keys and establishing block membership
before retrieving wide payloads reduce verified-open cost for sparse native
evidence while preserving exact rule-6 verification?

Cut 57's switch to snapshot rule 6 widened the hashed
evidence rows (lifetime 9 to 24 fields, membership 10 to 25, trading
status 12 to 26). In a one-thread synthetic section control with
800,000 sparse lifetime rows in key order, the section
rose from 0.675 s and 475 MiB to 1.103 s and 707 MiB; with equivalently
populated evidence it was almost equal in time (1.306 against 1.311 s)
and lower in peak memory (920 against 755 MiB). Sparse and equivalently
populated evidence are two different comparisons, not one regression
(`dev/bench/cut57/README.md` lines 637 to 670).

A separate synthetic block-query profile at default threads places
the added time in
DuckDB's ordered block construction and encoding of the wide rows, not in
boundary planning; which operator inside it is not established
(`dev/audit/ws3_ws9/night/verified_open_attribution.md` lines 38 to 39 and 49 to 59, on
`origin/prep/ws9-verified-open` at `7d5d6514ea1b`).

Candidate, for investigation only: number the narrow keys and establish
block membership first, then retrieve the wide payload
(`dev/bench/cut57/README.md` lines 674 to 677; `ws113_optimization.md`
lines 51 to 62). Other approaches stay open if profiling supports them.
In the one-thread matched native key-order control, smaller physical batches
of 400,000, 200,000 and 100,000
rows gave 755, 556 and 447 MiB at 1.311, 1.536 and 1.873 s
(`dev/bench/cut57/README.md` lines 672 to 677).

Real data so far (WS3/WS9, 2026-12-30, one rule-6 long-window
Sharadar-backed store, counts only): 829 lifetime rows, 290,811
membership rows, no trading-status rows; sparse in civil time, with
partly populated provenance.

Separately, on Cut 57's historical W1 fixture at default
threads, installed verified open went from 3.465 s on `be7c1d87` to 3.527 s on
`e9b46a70`, a paired loss of 54.0 ms with 15.6 ms same-build noise; no
part of that is verified as belonging to a section, and the corrected
build has no full installed comparison in that record. Real-store section shares,
current-build materiality and generalizability remain open
(`dev/audit/ws3_ws9/night/verified_open_representativeness.md`).

> Prioritization should follow demonstrated researcher impact and the characteristics of real datasets. No commitment to v0.3.1 or any subsequent release is made.

Maintainer request, section 3, `origin/plan/release-v0.3.0:dev/release/v0.3.0/maintainer_decisions_2026-12-30.md`.

Any optimization must preserve: exact rule-6 hash bytes and snapshot
identity; complete verification coverage, including missing-value
semantics; deterministic ordering and block boundaries; all existing
corruption refusals and trust guarantees; bounded memory behaviour and
qualification on representative real data.

<!-- Insert in live H007 after the line ending
[reconstructing accounting results](#h128)?, before the archived note's <details>.
Reference: origin/integration/v0.3.0:inst/design/horizon.md:1740 at a44bc0134dcf. -->
