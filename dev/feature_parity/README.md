# Feature-path oracle

The permanent differential harness of Cut 22 decision 2 (LDG-3249). It runs
the installed pin `d5b3a151` and a candidate ledgr on one case corpus and
diffs what they observe. Any feature-path change is compared with it before
it lands.

| file | role |
| --- | --- |
| `corpus.R` | substrates, definition sets, axes and public-entry fixtures (from `dev/spikes/feature_stage1_probe/fixtures.R`, extended with the RFC's case list); `fx_prepared()` hands each arm its bars in the form its substrate constructor takes (rows on the pin, the prepared planes of `ledgr_hydrate()` since the lean-core switch; Cut 37) |
| `runner.R` | one arm per fresh process: loads ledgr from a library (`--lib`) or a source tree (`--source`), runs every case, writes `observations.csv` and `provenance.csv` |
| `check.R` | diffs a candidate's observations against the pin's and both against `corpus_expected.csv`; exit 0 pass, 1 difference (one `SIGNAL` line per differing component), 2 refusal (missing arm, case or component) |
| `faults.R` | the fault controls: eight deliberate faults, and on a library with the direct path five stage-3 faults (LDG-3264), each exit 1 with their own signal (all_fields not run, and recorded so, on a library without the field selector, checked before running; any runner failure fails the driver); a missing arm, case or component refuses; a cleared treated-fields observation, a dropped causality phase, or the preparation observer's outputs lost on refusing cases in both arms fails; the pin against itself passes |
| `install_arm.R` | installs a commit as an arm (git archive, `R CMD INSTALL`) with its commit marker and R/ source hashes |
| `corpus_expected.csv` | the corpus: every case, and each case's certification, field union, route, refusal class and TTR-route agreement as the pin produced them |
| `gate_expected.csv` | per case and preparation, the cells the conservative gate admits and the instruments it leaves untreated, from the harness's own predicate on the pin (Cut 24 LDG-3264) |
| `declared_cases.csv`, `declared_expected.csv` | Cut 25's declared difference from the pin (below): the 52 frozen case keys, and those cases' observations under the decided behaviour |
| `declared_semantics.R`, `declared_controls.R` | Cut 25: the declared cases' values checked against the pin's fn path, and the controls on the declared comparison |
| `memory.R` | candidate 5's memory rule (LDG-3252): object bytes and peak R heap of sweep feature preparation in fresh children |
| `census.R`, `census.csv` | the engine-version census (LDG-3253): the walk from the preparation roots and the replacement proof of every row |
| `timing_launch.R` | starts the shared timing runner with its temporary directory outside AppData/Local/Temp |
| `evidence/<ticket>/` | each ticket's commands, transcripts and the pin's observations under that ticket's harness |

## Cases (694)

- `compute` (504): 7 substrates x 3 calculation starts (data start, a late
  start, past the end) x 24 definition sets through
  `ledgr_history_compute_feature_series()`. The measuring step's 6 x 3 x 15
  are included unchanged; added: an empty and a 12-bar instrument, every
  package catalogue row (all warmup rules and documented or derived
  outputs, MACD histogram included), `stable_after` greater than
  `requires_bars`, and an unregistered ohlc form beside a custom ohlc
  callback; and (close review round 1, F4) resolved parameterised forms
  (`ledgr_param()` through a feature map): single-output RSI and ATR, a
  BBands bundle, and both beside a custom definition; and (Cut 24 LDG-3264)
  an admitted refusing cell (TTR runSD with n = 1, admitted on the complete
  instruments of the short and empty substrates) alone and competing with
  a custom refusal in both definition orders.
- `read_entry` (22): the single-definition read entry
  (`ledgr_history_feature_planes()`): the measuring step's 14 cases and the
  four resolved parameterised definitions on two substrates.
- `ttr_route` (144): each TTR catalogue row and resolved parameterised TTR
  definition (`param:`) on three one-knowledge-range
  substrates, through the cached raw call (compute) and the emitted closure
  (`ledgr_ttr_call()`, the read entry); the two must be identical.
- `axis` (6): the formatted pulse axis at every consumer (matrix dimnames,
  `pulse_index`, `pulses_posix`, `pulses_iso`, the projection, its slice and
  the precompute `axis_hash`) on UTC, named, empty, New York, fractional and
  unset-time-zone axes.
- `e2e` (18): on both clocks (a bar-native fixed basket; declared sessions
  with gaps, a late-known inactive instrument, input and output carry): a
  run, an implicit sweep, explicit precompute and a sweep reusing it, pulse
  inspection, a run whose scoring starts after the data start, and a
  lookahead feature refusing a run (FAILED, no events, equity or strategy
  call), a sweep and a precompute.

## Components

Every case records `route` (calls of the built-in SMA, the registered raw
TTR call `ledgr_ttr_raw_call()`, `ledgr_ttr_call()` and the two callback
entries), `callback` (the columns and rows of every frame handed to a
custom callback), `causality` (the probe's definitions, instruments and
sampled positions in order), `refusal` (condition classes and every
identifying field), `refusal_class` and `rng` (the caller's
`.Random.seed` unchanged) and `treated_fields` (the fields every
`ledgr_history_feature_inputs()` call actually treated, marked `prep:` or
`causality:`; close review round 1, F3). check.R does not compare
`treated_fields` between the arms: an arm with the field selector must treat
exactly the certified union recorded as `field_union` on a compute case, an
arm without it (the pin) all five fields, and the single-definition read
entry all five on every arm, each phase on its own. `handoffs` (re-review
1, G1) records, from other seams, the hand-offs each case reaches per phase
(the ranges the calculation and the causality probe get, the read entry's
bounded prefix, the definitions the probe checks) and how many were
observed; it is compared between the arms, and check.R requires a phase's
`treated_fields` entries exactly where that phase was observed, every
reached hand-off observed (a preparation refusal may stop early, but a case that reached preparation observes at least one hand-off; re-review 2, H1), and the
causality phase present exactly when the probe checked a definition.
Compute cases add `certification`, `field_union`,
`values`, `na`, `planes` (plane records), `proj` (the projection with its
indexed planes) and `reads` (history-read evidence over every instrument and
session). Values are sha256 digests of the R objects, so types, attributes,
names and encodings are compared exactly. The declared differences of
decision 1 are left out: the engine version (passed as `"fixed"` or
removed) and the precompute payload's physical shape (compared by feature as
matrices with planes and fingerprint-to-ID mapping). The generated snapshot
ID is compared only as agreement with its fixture. So is the snapshot hash
in a history frame's metadata and in a precompute object (Cut 37,
maintainer disposition 2026-12-09): hash rule 5 (Cut 33) changed its value
by decision, so the pin's bytes are no longer the expectation; each arm's
hash must equal its own fixture snapshot's.

## Commands

For Cut 53 use the [two comparisons and saved inputs](evidence/ldg3386/COMMANDS.md).
The historical pin takes the original fixtures. Pass `--prices=legacy8`
only to the current arm and its fault campaign when comparing with that pin.
For base against candidate, run both with full prices (the default) and
pass `--pair=current` to the checker. This keeps all 694 cases in the
comparison, including the 52 whose historical refusals changed.

The [complete Cut 53 comparison](evidence/ldg3390/README.md) preserves
those historical results. Use `--pair=cut53` with the independent reference
and full prices, `counts.R --cut=53` for the four restart cells, and
`faults.R --cut53=<root>` to check captured fault arms. These options
leave the historical pins and default comparison unchanged.

    Rscript dev/feature_parity/install_arm.R --repo=<git tree> --commit=<sha> --lib=<new dir>
    Rscript dev/feature_parity/runner.R --arm=<label> --lib=<library> --out=<dir> --debug=<0|1>
    Rscript dev/feature_parity/runner.R --arm=<label> --source=<tree> --out=<dir> --debug=<0|1>
    Rscript dev/feature_parity/check.R --pin=<pin out> --candidate=<candidate out>
    Rscript dev/feature_parity/faults.R --lib=<pin library> --pin=<pin out> --declared=none --scratch=<dir> --evidence=<dir>

Identities (Cut 22 decision 6; Cut 23 decision 5b adds the unchanged-engine
mode, in which an old precompute must be reused with the same result as fresh
preparation and each arm's record names must equal the committed
identity_names_unchanged_engine.csv, close review F1), the census (decision 5)
and the stored-config rebuild coverage (Cut 23 decision 5a):

    Rscript dev/feature_parity/identity.R --lib=<base library> --out=<base dir> --save-store=1
    Rscript dev/feature_parity/identity.R --lib=<candidate library> --out=<dir> --old=<base dir>
    Rscript dev/feature_parity/identity_check.R --base=<base dir> --candidate=<dir>
      [--mode=changed-engine | --mode=unchanged-engine --engine-prefix=<hex> [--expected=<csv>]]
    Rscript dev/feature_parity/identity_controls.R --base=<base dir> --candidate=<dir> --scratch=<dir> --engine-prefix=<hex>
    Rscript dev/feature_parity/census.R --source=<tree> --out=<dir> --census=<tree>/dev/feature_parity/census.csv
    Rscript dev/feature_parity/rebuild_coverage.R --lib=<library> --out=<scratch dir>

Cut 24 (LDG-3258 and LDG-3259) adds:
- the changed-engine mode's completeness guard (cut review 24, R4): each
  arm's record names must equal the committed identity_names_changed_engine.csv
  (the unchanged-engine set without the two records written only when an
  old precompute is reused), with one engine record per arm; controls with
  `--mode=changed-engine` (removed from both arms, renamed in both, dropped
  from one, duplicated, engine record removed) must fail;
- the emitted-function pin (synthesis rule 13): identity.R's records of the
  built-in, concrete, parameterised and bundled TTR forms against the frozen
  emitted_pin_expected.csv, with a population fixed in the script;
- the calculated-count observation (synthesis rule 7, cut review R5): the
  calculated_count matrix at the causality-entry seam against the frozen
  base matrices in counts_expected.csv; `--fault=count` must fail;
- the certification outcomes of every catalogue row and the hostile
  witnesses (tests/testthat/helper-cut24-certification.R), frozen on the cut
  base in tests/testthat/fixtures/cut24-certification-outcomes.csv.
  Historical: that helper and fixture no longer exist, so
  certification_outcomes.R does not run on the current tree.

    Rscript dev/feature_parity/identity_controls.R --mode=changed-engine --base=<dir> --candidate=<dir> --scratch=<dir>
    Rscript dev/feature_parity/emitted_pin.R --record=<identity.R out dir> [--write-expected]
    Rscript dev/feature_parity/emitted_pin_controls.R --record=<identity.R out dir> --scratch=<dir>
    Rscript dev/feature_parity/counts.R --lib=<library> --out=<dir> [--write-expected] [--fault=count]
    Rscript dev/feature_parity/certification_outcomes.R --lib=<library> (--write | --out=<csv>)   # historical, see above

Cut 24 stage 3 (LDG-3264, synthesis rule 11; the test-change reason: the
direct path removes treatment hand-offs and adds debug shadow work, so
these mechanism observations no longer equal the pin's as text) adds
four components to every case and replaces three comparisons:
- `gate_expected`: the harness's own conservative predicate (rule 6),
  computed from the arm's substrate primitives taken before any fault or
  recorder, on each preparation's own arguments; equal on every arm to the
  committed `gate_expected.csv` (written from the pin with
  `check.R --write-gate-expected=`).
- `gate`: per preparation, the cells the direct calculator computed and
  the instruments whose inputs it read untreated, observed at those seams.
  An arm with the direct path must match the expectation exactly
  (untreated instruments only with debug off; a refusing case may stop
  early, so its observations are a prefix); an arm without it (the pin)
  records none.
- `shadow`: the debug shadow's work (cells and calls), kept out of
  `route`, which counts production work only and still equals the pin.
  Debug off: none; debug on: one shadow cell per direct cell.
- `calculated_count`: the calculated-count matrices as the causality
  probe receives them, recorded innermost; compared with the pin.
- `handoffs` gains `prep_direct` (ranges read untreated); the reach and
  causality fields must equal the pin's and inputs observed plus untreated
  ranges the pin's inputs observed; the treated-fields rule counts
  untreated ranges as observed hand-offs.
Stage 3 was dropped at measurement (Cut 24, LDG-3265: decision 7's
retention test failed on three records). The released library has no
direct path and no debug flag: `gate` and `shadow` are empty on every arm,
`--debug=0` is the only meaningful setting, and the stage-3 faults below
do not run. gate_expected, calculated_count and the 63 added corpus cases
stay active checks of the stage-2 path; the gate and shadow components,
prep_direct and the stage-3 faults stay so a later direct path is checked
by the same harness.

Stage-3 faults (`faults.R`, run only on a library with the direct path):
`wrong_admission` (gate), `missing_treatment` (gate),
`missing_raw_sharing` (route), `wrong_payload_refusal` (refusal),
`count_only` (calculated_count).

    Rscript dev/feature_parity/check.R --pin=<pin out> --write-gate-expected=<csv>
    Rscript dev/feature_parity/faults.R --lib=<candidate library> --pin=<pin out> --declared=<csv> --scratch=<dir> --evidence=<dir>

## Declared differences (Cut 25)

Post-warmup `NA` from a series path (a custom `series_fn` or the TTR
adapter) is accepted since Cut 25 (maintainer decision 2026-11-04; rules
ledger LR-24). The pin `d5b3a151` refuses it, so 52 compute cases differ
from the pin by decision: the definition sets `runsd_one` (TTR runSD with
n = 1), `competing_first` and `competing_second` (runSD n = 1 with an
all-NA custom series), 14 each, and `custom_volume_strict` (a volume series
with missing volume), 10. They refused with `ledgr_invalid_feature_output`
on the pin and now complete.

- `declared_cases.csv` holds their keys, frozen from the measuring step's
  `dev/bench/v0_2_3_cut25_chores/results/oracle_flips.csv`, not from a
  candidate.
- `declared_expected.csv` holds every component but `treated_fields` of
  those cases as the decided behaviour produces them, written once by
  `check.R --write-declared=` from the final Cut 25 candidate, after
  `declared_semantics.R` showed the candidate's values identical to the
  pin's fn path on fn-only twins of the same definitions (the decision is
  that series output follows the fn path). Never regenerate it for a
  control.
- `check.R` reads both by default: a declared case's candidate is compared
  with the declared file instead of the pin, the corpus and the pin's
  hand-offs; the pin is still compared with the corpus, so it must still
  refuse; the declared file must hold exactly the declared cases, each
  complete, unique and not refusing, or the check refuses (exit 2).
  `--declared=none` compares every case with the pin: use it for the pin
  repeat and for controls made only from pin observations.
- `faults.R` takes `--declared=<csv|none>`: its product faults run on
  `--lib` with that comparison after an unfaulted run passes it.
- `declared_controls.R` changes one declared case's values, na, planes or
  hand-offs (each must fail with its signal), one undeclared case (fails
  against the pin), uses the pin as the candidate (the old refusal
  restored; fails), and feeds a declared file with a case missing, a row
  duplicated or an undeclared case added (each refuses).

    Rscript dev/feature_parity/check.R --pin=<pin out> --candidate=<out> [--declared=<csv> | --declared=none]
    Rscript dev/feature_parity/check.R --pin=<pin out> --candidate=<out> --write-declared=<csv>
    Rscript dev/feature_parity/declared_semantics.R --arm=pin_fn_twin --lib=<pin library> --out=<dir>
    Rscript dev/feature_parity/declared_semantics.R --arm=candidate --lib=<candidate library> --out=<dir>
    Rscript dev/feature_parity/declared_semantics.R --compare --out=<dir>
    Rscript dev/feature_parity/declared_controls.R --pin=<pin out> --candidate=<out> --scratch=<dir> --evidence=<dir>
    Rscript dev/feature_parity/faults.R --lib=<library> --pin=<pin out> --declared=<csv|none> --scratch=<dir> --evidence=<dir>

## Repair on the current build (Cut 37)

No ticket after Cut 25 left evidence here, and the harness stopped running:
the lean-core switch changed what the substrate constructor takes, Cut 31
removed a census root, and Cut 33 changed every snapshot hash. Cut 37
(LDG-3333)
repaired the corpus hand-off, the snapshot-hash comparison and the census
table, and ran every standing tool here on `26f3f369`. `census.R` was run
with `--lib=`; `census.csv`'s `location` column comes from a static scan of
`R/`. The one-off ticket tools (`memory.R`, `lines.R`,
`census_reconcile.R`, `lean_gate.R`, `timing_launch.R`,
`declared_semantics.R`, `certification_outcomes.R`) were neither run nor
changed.

Each ticket's exact commands and results are in `evidence/<ticket>/COMMANDS.md`.
