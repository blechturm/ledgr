**Revise before synthesis**

Type 2, Codex, 2026-12-13. Reviewed seed v2 at `0b537334`; executed the
specified installed `131f0c71` library, R 4.6.1, DuckDB 2.0.1. Provisional
until the maintainer reads brief and response together. Code citations are
repository-relative. No worktree edits or private-store writes. D3 stays closed.

1. **D4 does not preserve “refuse before any result.”** Publication validation
   currently protects readers that never validate diagnostics:
   `R/diagnostic-codec.R:35`, `R/output-handler.R:147`,
   `R/backtest-results.R:1222`, `R/run-store.R:782` and
   `R/availability-results.R:118`. On a disposable completed run I changed one
   hold's recorded price. Validation and the diagnostic reader refused
   `ledgr_diagnostic_corrupt`; equity, returns, fills, trades, ledger and run
   comparison all returned results. Thus damage before commit could become a
   successful run with apparently usable results, discovered only when a
   validating surface is used. D4's “every read still validates” is false.
   This is independent of the excluded storage fault. The check is not an
   economic input, but it is a production integrity boundary. Either retain
   bounded production validation before commit, or put whole-trace validation
   before **every** result surface, including comparison and recovery. Debug
   coverage alone cannot establish that stored bytes are readable. Producer
   summaries can replace the read-back reduction, provided sizing totals keep
   the exact reduction order (`R/diagnostic-codec.R:69`). Do not replace these
   totals with sums of pulse subtotals.
   Empty initialization after atomic clearing can write the zero summary directly.

2. **D1 leaves the broad-book cost intact; it should not settle the stored
   form without comparison with all-hold certification.** A runnable
   100-name, 500-pulse buy-and-hold fixture stored 50,000 compact rows:
   100 fills and 49,900 open-position holds, with no zero holds. D1 removes
   none. An exact retrospective encoding needed only 100 position anchors
   for those holds; an as-of lookup reproduced every held position exactly.
   Store the fold's existing exact book nets after changes, with their P1/P4
   phase, and certify all clean holds using the same pulse headers. A hold
   reads the latest P1 change through its pulse or P4 change before its pulse,
   then its sealed close; no event summation or strategy replay is involved.
   This is already the reconstruction used by `R/fold-facts.R:221` and
   `R/fold-facts.R:234`, consumed at `R/fold-loop.R:1040`. Retain opening nets
   and corporate-action/disposition changes too. This alternative removes the
   broad fixture's repeated holds; its complete writer and refusal protocol
   are not implemented by this probe. It adds anchor storage, so it is not
   claimed cheaper for every trading pattern.

3. **D8 is feasible as bounded diagnostic work, but its time and total-memory
   claims are not established.** My scratch validator prepares sparse membership
   states once, checks association and ordering in ranges of 250 whole pulses,
   and checks sequence uniqueness in 65,536-sequence partitions. Every possible
   duplicate belongs to one partition; global count/min/max still check coverage.
   It avoids rebuilding logical hold frames. Results on unchanged stores:

   | Run | Current validation: seconds / peak MiB | Scratch: seconds / peak MiB |
   | --- | ---: | ---: |
   | Month starts | 0.7 / 1,124 | 0.6 / 591 |
   | Every pulse | 3.1 / 5,341 | 7.9 / 655 |
   | Broad fixture | Not measured fresh | 0.3 / 224 |

   These are single focused calls in fresh processes, including preparation,
   not timing gates. Four planted defects—price, decision order, missing row,
   sequence collision—refused with the same class in both validators. Rerunning
   and diffing those results matched; gutting association let the bad price
   escape. This supports a rewrite, not complete refusal parity or today's time.
   State the bound as sparse input preparation plus axis width times batch size,
   bounded sequence work and backend overhead. Preparing all membership states
   still costs memory proportional to facts; 250 pulses is not a universal byte
   bound. Interval-heavy membership and a large dynamic broad book remain unmeasured.

   The supposed fixed 1 GiB is substantially query work over this snapshot,
   not an irreducible validation allocation. It contains 5,481,906 bars and
   290,811 membership rows. Even with both trace tables shadowed empty, the
   current validator peaked at 732 MiB. Removing only its correlated session
   existence expression reduced that to 162 MiB, and the populated month-start
   check to 660 MiB. That expression (`R/diagnostic-decoder.R:259`) is redundant
   **after association succeeds**: association already requires a bar at the
   same snapshot, instrument and time (`:375`). The remaining cost includes
   membership resolution, joins and backend allocations; these measurements do
   not assign allocator bytes to individual operators.

Answers to Section 6, including the remaining decisions:

- **Q1:** The current clean predicate and terminal expansion fix hold price,
  source and age to finite current close / `current_close` / 0
  (`R/fold-marks.R:371`, `R/fold-loop.R:603`, `:1024`). P2/P3 stops retain
  explicit decisions; skips have no decision cells. Zero-position cells can
  have other marks: the every-pulse store has 534 explicit zero-position
  decisions with noncurrent/missing mark evidence. They must stay explicit.
  A strategy returning `-0`
  produced five positive-zero logical decisions. Book initialization and flat
  closure write positive zero (`R/lot-accounting.R:29`, `:827`). No negative-zero
  hold was found; do not make SQL equality a bitwise guarantee: retain any
  signed-zero exception explicitly if certifying literal positive zero.
- **Q2:** For D1, derive members with the existing sealed point-in-time resolver,
  then append retained nonmember decision IDs in provider order
  (`R/availability-provider-prepared.R:560`). Held nonmembers remain stored;
  membership facts alone omit them. Today's validator ranks surviving rows
  (`R/diagnostic-decoder.R:241`); it does not independently enumerate missing
  cells. The new reader must do that, including wholly omitted decision blocks.
  My set-backed SQL reconstruction matched sequence, order, time, ID and price
  for all 168,034 / 3,542,315 removed zero holds. It does not cover interval
  precedence or establish a cheaper reader than a distinct-axis dictionary.
  Prefer derivation provisionally; exits/relisting must use the existing resolver,
  not a new membership interpretation.
- **Q3:** Compare all-hold certificates with exact change anchors, as finding 2.
- **Q4:** Splitting tables solely to eliminate nulls has no demonstrated reader
  benefit. Keep sequence uniqueness in the proposed format. The execution key
  serves fill uniqueness; the instrument index serves selective access, not
  full validation (`R/db-schema-current.R:332`, `:402`). Measure their separate
  sizes and query plans before dropping them. The 307-to-23 MiB projection
  has no measured index attribution.
- **Q5:** Full, history and point public-reader parity, cold and subsequent,
  remains unproved. My SQL reconstruction is not an integrated D5 reader or
  the eventual shared-harness gate; full requested output still costs memory.
- **Q6:** Finding 1. No single cheap current query replaces coverage,
  association and both ordering checks. A physical readability scan detects
  unreadable segments but misses a readable wrong price or sequence.
- **Q7:** Finding 3: bounded work demonstrated, sampled refusals preserved,
  time parity not demonstrated. Assign WS17/LDG-3210 ownership explicitly.
- **Q8:** Validate the whole trace before any result, including a point read.
  Otherwise a corrupt distant pulse can escape, contrary to the brief's fixed
  rule. Decode only the requested window after that proof. Preserve the existing
  persisted-state cache invalidation and transaction checks (`R/diagnostic-decoder.R:285`).

Section 4 estimates: confirmed 77,112 retained compact rows and 7,213
certificates on the every-pulse store. The private counts and first-read
validation peaks reproduce the seed's scale. New store bytes, publication
savings, D1-only 1.9/1.1 GiB peaks, D4's 1.2–1.5 GiB run peak and D5 latency
remain guesses; no redesigned committed run was executed. Keeping the full
trace by default does not require making those guesses acceptance evidence.

Next: resolve the production integrity boundary, compare the two hold encodings,
then bind the axis/anchor protocol and bounded validator before cutting WS17.
Keep the format/codec bump and older-store refusal. These findings address
`contracts.md#contract-persistence-fold-evidence`,
`#contract-result-read-surfaces` and `#contract-persistence-current-format`;
acceptance changes no shipped behavior.

Runner, commands, aggregate CSVs, checker and limits:
[probe inventory](seed_v2_response_probe/README.md).

Installation note (Claude, 2026-12-13): the text above is the response as
written. Its probe inventory and scripts stay in the scratch reviews folder
and are not committed, because they hold local paths and database files; the
link above does not resolve in the repository.
