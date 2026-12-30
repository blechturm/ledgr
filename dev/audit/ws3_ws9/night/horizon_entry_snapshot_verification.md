# Draft Horizon text: verification cost of wide native evidence rows

Proposed as a dated addition to H007 ("Close the gap between the committed
run and the ephemeral sweep", `inst/design/horizon.md` lines 1722 to 1740
on `origin/integration/v0.3.0` at `a44bc0134dcf`), whose live question
already includes verification cost and snapshot rehashing. To be put into
Horizon's dated form by the release lead. No release is committed.

**2026-12-30, open question: order narrow keys before retrieving wide
rows, keeping exact rule-6 verification.**

Observation. Cut 57's switch to snapshot rule 6 widened the hashed
evidence rows (lifetime 9 to 24 fields, membership 10 to 25, trading
status 12 to 26). On an 800,000-row sparse lifetime control the section
rose from 0.675 s and 475 MiB to 1.103 s and 707 MiB; with equivalently
populated evidence it was almost equal in time (1.306 against 1.311 s)
and lower in peak memory (920 against 755 MiB). Sparse and equivalently
populated evidence are two different comparisons, not one regression
(`dev/bench/cut57/README.md` lines 637 to 670). The added time sits in
DuckDB's ordered block construction and encoding of the wide rows, not in
boundary planning; which operator inside it is not established
(`dev/audit/ws3_ws9/night/verified_open_attribution.md`).

Candidate, for investigation only: number the narrow keys and establish
block membership first, then retrieve the wide payload
(`dev/bench/cut57/README.md` lines 674 to 677; `ws113_optimization.md`
lines 51 to 62). Other approaches stay open if profiling supports them.
Known trade-off: smaller physical batches of 400,000, 200,000 and 100,000
rows gave 755, 556 and 447 MiB at 1.311, 1.536 and 1.873 s
(`dev/bench/cut57/README.md` lines 672 to 677).

Real data so far (WS3/WS9, 2026-12-30, one rule-6 long-window
Sharadar-backed store, counts only): 829 lifetime rows, 290,811
membership rows, no trading-status rows; sparse in civil time, with
partly populated provenance. On Cut 57's real fixture W1 at default
threads the whole verified open went from 3.465 to 3.527 s on the first
native build, a paired loss of 54.0 ms with 15.6 ms same-build noise; no
part of that is verified as belonging to a section, and the corrected
build has no full installed comparison yet
(`dev/audit/ws3_ws9/night/verified_open_representativeness.md`).
Prioritization follows demonstrated researcher impact on real datasets.

Any optimization must preserve: exact rule-6 hash bytes and snapshot
identity; complete verification coverage, including missing-value
semantics; deterministic ordering and block boundaries; all existing
corruption refusals and trust guarantees; bounded memory behaviour and
qualification on representative real data.
