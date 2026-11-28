# LDG-3285: the final deletion and merge list

Cut 28 decision 4 and LDG-3285's acceptance, on release/v0.2.3 (R/ unchanged
since the pin 7f65733f). Scripts are in `../../switch_list/`; this directory
holds their outputs and the hand-written classifications. Nothing in R/ or
tests/ changes.

## The reachability list (`reach/`)

`switch_list/reachability.R` is the successor of the measuring probe
(`dev/spikes/cut28_probe/`). It reads whole functions, formals and defaults
included. Its roots are the exports, every registered S3 method and the load
hooks. It propagates production and debug reach through the lean helpers
from the entry points: the envelope, which in production runs the compiled
body of `lean_fold_envelope_plain`, the context method's fast path, and lean
preparation. A branch whose condition also runs in production
(`.lean_debug || x`) stays production.

| Status after the switch | Functions | Code lines |
| --- | ---: | ---: |
| kept | 1,935 | 51,543 |
| old fold only | 42 | 2,005 |
| reached only from lean debug sites | 5 | 87 |
| unreached today | 42 | 1,001 |

- **Controls** (`reach/controls.csv`), each shown to fail with its mistake
  reintroduced (`--broken=`, `reach_broken_*/`):

  | Control | Mistake that fails it |
  | --- | --- |
  | an invoked default (`ledgr_current_schema_definition`) | `body_only` |
  | an S3 root (`print.ledgr_backtest`) | `no_s3` |
  | a debug-only helper (`lean_debug_same`) | `flat_lean` |
  | a condition that also runs in production | `any_debug` |

  The fifth control, the compiled envelope body, passes.
- **Dynamic calls** (`reach/dynamic_calls.csv`): 56 call sites in R/ whose
  target is computed (do.call, exists, get, getExportedValue with a
  non-literal first argument). Read one by one, none can name a deletion
  candidate:
  - the get and exists sites read data environments: diagnostic column
    buffers, the canonical-JSON cache, the indicator registry, a sweep's
    counters, and in determinism.R a strategy's own captured values;
  - do.call and getExportedValue call user or adapter functions (TTR, the
    indicator package), duckdb, rbind and print.

  The `paste0("ledgr_...")` sites in R/ build condition class names, not
  function names. A function a dynamic site could reach would be marked
  unresolved and would block its deletion; there is none.
- **The complete comparison** with the list the LDG-3280 census used
  (`reach/compare_v1_all_changes.csv`): 177 class changes, 163 of them
  unreached to kept and 14 deletion-related. No function moved from kept to
  unreached.
- **Not modelled:** top-level initialisers in the lean files. A helper called
  only while a file is sourced shows as not reached in `lean_functions.csv`.

## The plan (`list/`)

`switch_list/switch_list.R` joins the classes with:
- seed v2 Section 4;
- addendum 1;
- Cut 27 decision 10;
- LR-12, LR-20, LR-27 and LR-29;
- the holistic findings routed to Cut 28.

Each rule names its authority, and `unclassified.csv` is empty.

| Package functions | Count | Code lines |
| --- | ---: | ---: |
| unchanged | 1,912 | 47,318 |
| delete | 43 | 2,027 |
| merged into an owner | 7 | 95 |
| merge owner (receives the fast path) | 10 | 340 |
| body replaced by the lean body | 11 | 851 |
| rebuilt (`ledgr_pulse_context`) | 1 | 36 |
| changed (retirements, holistic findings, fee split, debug placements) | 32 | 3,752 |
| kept inert (compiled FIFO, decision 10) | 4 | 116 |
| kept as a debug check | 3 | 79 |
| kept and moved (`ledgr_fold_plan_event_kinds`, LR-29) | 1 | 22 |

The name map (`list/name_map.csv`) covers the lean functions:

| Plan | Count | Notes |
| --- | ---: | --- |
| move | 56 | to their package names |
| merge | 22 | into the owner named in the seed or the addendum |
| delete | 8 | the pin fallback, the harness and the class (b) comparators |
| replace | 1 | the envelope under the package binding |
| decided by the seam design (LDG-3284) | 1 | `lean_hooks_inert` |
| decided by the refusal census | 2 | the coverage refusal |

- A lean name whose prefixed form is a package name takes that function's
  merge or replacement and never replaces it unasked. `lean_cost_steps` is
  deleted, not renamed over the public `ledgr_cost_steps`.
- `by_file.R` records the code by file (`list/by_file_*.csv`): 2,122
  package lines deleted or merged away, 2,319 lean lines that move or merge,
  and 79 lean lines deleted. plan.R's old P3 seat (281 lines) goes with the
  harness.

## The debug sites (`debug/`, `classify_debug_sites.csv`)

`switch_list/debug_sites.R` lists every debug-only branch in the moving
modules: 34. Each is classified by hand, and the script fails on a missing
or unknown class:
- **20 (a):** property checks on the lean code's own output, kept in debug
  (pulse plumbing R1);
- **14 (b):** comparisons with a second package implementation, deleted with
  it (holistic B H2).

LR-29's kind check in the old P3 seat is (b) there. Cut 28 adds it to lean
P3 as an (a) site.

## The refusal census (`refusal_sites.csv`, `census/`)

Pulse plumbing Section 4's repository-wide census. `refusal_sites.R` finds
every refusal and assertion site in R/ and the moving lean code: 1,727
sites, each a call to rlang::abort(), stop(), stopifnot() or a ledgr
condition constructor. `refusal_census.R` joins each site with its
function's plan:
- 1,570 sites sit in functions the switch leaves unchanged (3 of them in the inert compiled-FIFO wrappers), and keep their
  production refusal and tests;
- 157 have a hand-written disposition (`census/write_dispositions.R`, then
  `census/refusal_dispositions.csv`), each with its boundary (external,
  internal, economic), its authority and its witness.

| Disposition | Sites |
| --- | ---: |
| production, moved verbatim to its owner | 41 |
| production, retained at another boundary | 16 |
| production, unchanged inside a function that changes | 36 |
| debug only | 20 |
| retired, with its authority | 41 |
| not a refusal (facts.R's local stop-result constructor) | 3 |

`census/refusal_census.csv` is the complete census; the census fails on a
site without a disposition.

One retirement had no accepted authority: the pin's equity capacity refusal
("Internal equity record exceeded its capacity."). Both cores size the
equity record at one row per pulse and add at most one row per pulse, so no
input can reach it. It is rules-ledger entry **LR-30**, approved by the
maintainer on 2026-11-28 ("retire it"), on the pattern of LR-28.

### Placement rules inside unchanged functions (supplement review F4)

The census first kept every refusal of an "unchanged" function in
production. But LR-13 to LR-18 and pulse plumbing Section 4 move some checks
to debug inside package functions the fold calls. The supplement review
found this through row R081.

`switch_list/placement_check.R` lists every source address those rules cite
(41 addresses in 21 functions; `placement_check.csv`). Ten cited functions
were "unchanged", and the lean fold calls five of them in production
(call-site scan):
- `ledgr_fill_event_payload`: its event-sequence check, its input check
  (`ledgr_fill_input_check`) and its re-parse of prepared epochs go to debug
  (LR-18; Section 4, Publication and append);
- `ledgr_carrier_settlement_install`: its shape check goes to debug (LR-18);
- the fold's own equity-carrier validation goes to debug (LR-17);
- imported state (`ledgr_carrier_import_state`), the reconciliation stop
  (LR-14) and the disposition's economic rules stay in production.

`call_placements.csv` records each placement as one site: its owner (a
function, or `outer/closure`), the call or the specific refusal inside it,
optionally the literal that picks it out (a group name, a message), the
exact number of such sites, and the branch they must sit in. A row governs
only its owner, so shared functions such as `ledgr_carrier_new` and
`ledgr_assert_whole_second_utc` keep their other production callers.
`switch_list/placement_sites.R` checks every row at its site; `switch_check.R`
runs it on the candidate.

The supplement's re-review 1 corrected the first version, which turned a
refusal-site ID into a callee and checked only two rows:
- **N1:** LR-18 moves only the settlement installer's shape assertion. The
  installation, its coercion and its position-facts update stay in
  production, and the table checks both sides.
- **N2:** every row is checked, and the missing placements are added: the
  payload's two publication-group validations, and the lot kernel's
  applied-row and book checks (with the kernel's local `debug` flag, which
  must be assigned from `.ledgr_debug`).
- **N3:** `ledgr_output_handler` also changes under LR-15: the generic
  accounting validator on write runs in debug only. Its plan authority now
  names LR-15, and the table checks it.

The lean capture of P1 posts (`ledgr_facts_accept`, facts.R:82) ran the
validator in production, while R4 lists P1 producers as appending without it.
The maintainer decided on 2026-11-28 that it follows R4 (amendment_ws48 (7)):
the switch moves it to debug, and the table checks that.

Re-review 2 found the table still incomplete and the checker too easy to
pass. The maintainer chose to fix the substance and keep the checker simple
(amendment_ws48 (8)):
- **P1, the missing placements:**
  - the leg builder's group check;
  - the provider adapter's key assertion, keeping its conversion;
  - the diagnostic writer's two block assertions, keeping its `chunk_rows`
    admission;
  - the execution view's key and group checks, keeping its dictionary
    refusal;
  - the plan result's carrier check;
  - P2's post-risk quantity check (LR-16);
  - LR-29's kind check in P3, which Cut 28 adds.

  `ledgr_fill_leg_block` and `ledgr_carrier_provider_view` are now
  "change", and the provider assertion is debug_only in the census.
  `debug_site_placements.csv` maps each of the 20 class (a) debug sites to
  its row or to a stated exclusion: the debug wrapper, bookkeeping, or the
  merged lot input. switch_check.R fails on an unmapped site.
- **P3:** every mandatory row has an exact count. Removing a debug check
  entirely fails.
- **P4:**
  - refusal_sites.R recognizes `.ledgr_debug`;
  - a debug-only refusal that no placement row covers must sit in its
    owner's debug branch, and not in the owner's production code unless
    another census row keeps the same refusal there;
  - `behaviour_witnessed.csv` names the one site this cannot check: the
    merged `ledgr_lot_input` shape check, whose message the economic
    refusal shares.
- **P5:** each placement owner's installed definition must equal the
  candidate tree's.
- **P6:** digests read CRLF as LF (`switch_list/baseline_digest.R`, which
  also freezes), so Windows and Unix checkouts agree.
- **Not done, P2:** the checker is not hardened against lexical tricks such
  as nested owners and negated or reassigned flags. LDG-3292's behaviour
  witnesses cover the placements on the installed candidate instead.

Re-review 3 (`inventory_supplement_rereview_3.md`) found five more. The
maintainer had them applied as written, with no fourth review; the
workstream 48 close review checks them (amendment_ws48 (9)):
- **Q1:** LR-29's second kind check,
  `ledgr_require_compiled_spot_fifo_event_kinds`, runs in P3 in debug under
  spot_fifo. It has a row.
- **Q2:** the cost resolver's shape assertion. `ledgr_plan_resolve` is
  deleted, and the assertion is checked in debug on the merged
  `ledgr_cost_model_resolve` (seed v2 Section 4.4). It has a row, and
  `owner_of()` maps it.
- **Q3:** a debug-only refusal must still exist in its final owner, even
  when a placement row places it through a guarded call. The validators those
  rows call are compared with their installed definitions too. A lean site's
  message may name its function by the renamed ledgr_ spelling.
- **Q4:** LDG-3292's behaviour-witness item uses the review's wording:
  per-site coverage, and violating fixtures for direct assertions.
- **Q5:** `placement_check.csv` and this README's counts are refreshed.

Controls:
- **`switch_list/placement_sites_controls.R` and `placement_controls.csv`:**
  - a synthetic candidate meeting all 37 rows passes;
  - 20 single mistakes each fail with exactly their expected problem. The
    eight from re-review 1 are: the owner missing, the site absent, a call
    left unguarded, the whole installer call guarded, a same-message debug
    assertion elsewhere, an extra site, the coercion dropped, and the flag
    alias. Round 3 adds: a mandatory check removed, the epoch check removed,
    the provider assertion and conversion, the leg, writer and plan-result
    checks left in production, and the kernel comparison moved out of its
    debug condition. Round 4 adds: the compiled kind check unguarded or
    omitted, and the merged cost check deleted or left in production.
  - A model of today's code (R/ plus the lean modules renamed through the
    name map) fails on exactly the 15 placements the switch still has to
    make.
- **`switch_list/switch_check_source_controls.R` and `source_controls.csv`:**
  on copies of the model:
  - emptying `ledgr_fill_input_check` or `ledgr_facts_debug_settled` adds
    exactly its missing-refusal problem;
  - moving the cost check into the merged resolver removes exactly its two
    problems.
- **`check_control_model_sources.txt`:** the model as a candidate tree
  (`--sources-only=1`). Besides the 15 placements and the retired refusals
  still in the old code, it shows only switch work: the cost check moving
  into the merged resolver, and the risk-step merges.
- **On the pin as the candidate:** 32 of the 37 rows are unmet.
- **`check_control_installed_owner.txt`:** tampering with one installed
  placement owner (`--tamper=ledgr_fill_event_payload`) adds exactly that
  problem. On the pin, no owner differs from its source.

## The frozen baseline and the successor checker

`baseline_manifest.csv` freezes the inputs workstream 49 is checked against,
with their md5 digests:
- the reachability outputs;
- the plan and the name map;
- the debug classification and its placement map (`debug_site_placements.csv`);
- the refusal sites and the census;
- the placement table and its behaviour-witnessed sites (`call_placements.csv`,
  `behaviour_witnessed.csv`).

The digests read CRLF as LF (`switch_list/baseline_digest.R`, which also
re-freezes).

`switch_list/switch_check.R` compares that baseline with an installed
candidate build and its R/ sources. It does not source dev/lean_core and
does not accept the pin as the candidate. It fails on:
- a planned deletion still present;
- an "unchanged" function whose body differs from the pin's;
- a missing owner or moved name, or a lean_ name left behind;
- an unaccounted function (unless `additions.csv` lists it with a reason);
- a production refusal its owner no longer raises;
- a debug-only refusal raised in production;
- a retired refusal still raised;
- a changed baseline file.

Controls:

| Control | Result |
| --- | --- |
| the pin as the candidate (`check_control_pin.txt`) | fails: the pin is the candidate; 50 planned deletions present; 58 moved names missing; 25 retired refusals raised; 13 production refusals not raised by their owner; 7 debug-only refusals missing or misplaced; 32 of 37 placements unmet |
| one unchanged function tampered (`--tamper=ledgr_run`, `check_control_tamper.txt`) | fails on exactly that function |
| one production refusal dropped from a copy of R/ (`check_control_dropped_refusal.txt`) | fails on exactly that site. An earlier version keyed refusals by class and message only; another function raising the same message masked the drop. It now keys each refusal to its owner. |

Workstream 49 runs `switch_check.R` on its final installed candidate.
Unexplained differences block acceptance.

## Retired harness cases

See `dispositions.csv`, `examined.csv` and `population.md`, the oracle
cases whose harness subject retires.

## Commands

```
Rscript dev/lean_core/parity/switch_list/reachability.R --lib=C:/Users/maxth/ledgr-wt/pin-lib-7f65733f --tree=<repo> --out=<repo>/dev/lean_core/parity/evidence/ldg3285/reach [--broken=<kind>]
Rscript dev/spikes/cut28_probe/compare_v1.R --tree=<repo> --out=<repo>/dev/lean_core/parity/evidence/ldg3285/reach
Rscript dev/lean_core/parity/switch_list/switch_list.R --reach=<ev>/reach --tree=<repo> --out=<ev>/list
Rscript dev/lean_core/parity/switch_list/debug_sites.R --tree=<repo> --out=<ev>/debug --classes=<ev>/classify_debug_sites.csv
Rscript dev/lean_core/parity/evidence/ldg3285/refusal_sites.R --tree=<repo> --out=<ev>/refusal_sites.csv
Rscript dev/lean_core/parity/switch_list/refusal_census.R --evidence=<ev>
Rscript dev/lean_core/parity/evidence/ldg3285/census/write_dispositions.R --evidence=<ev>
Rscript dev/lean_core/parity/switch_list/refusal_census.R --evidence=<ev> --dispositions=<ev>/census/refusal_dispositions.csv
Rscript dev/lean_core/parity/switch_list/by_file.R --evidence=<ev> --tree=<repo>
Rscript dev/lean_core/parity/switch_list/switch_check.R --baseline=<ev> --pin=<pin lib> --candidate=<candidate lib> --candidate-tree=<candidate repo> [--additions=<csv>] [--tamper=<fn>]
```
