# Codex task, campaign preparation 22: parity on the integrated Cut 64 tree

Role: task brief for a Codex run in this checkout
(`audit/ws3-ws9-v0.3.0`). A follow-up to preparations 17 to 20; their
rules, paths, pin library and pin digest condition apply unchanged. Not to
be started while a timing window holds the machine.

## Why

The parity evidence so far compares the pin `7f65733f` with the installed
build `40343f75`. The maintainer accepted Cut 64 on 2026-12-30 and asked for
"the required integrated parity comparison" (verbatim record: `git show
origin/plan/release-v0.3.0:dev/release/v0.3.0/maintainer_decisions_2026-12-30.md`,
"Ninth message"). The integrated tree is `integration/v0.3.0` at `5bec69a3e`
(store schema 137). It is installed read-only at
`../ws3-ws9-env/lib-5bec69a3` with its `SOURCE_COMMIT.txt`. Between the two
builds 31 files under `R/` differ, among them `fold-loop.R`,
`pulse-snapshot.R`, `sweep.R`, `walk-forward.R` and the store gate. List the
integrated changes yourself with `git log --first-parent
40343f75..5bec69a3e`.

His standing direction for parity: prefer direct comparison of recorded and
current values; do not build another implementation of the economic engine;
no relaxation.

## What to do

1. **Rerun the current arm, unchanged, on the new build.** Every step of
   preparations 6 to 20 that executed `40343f75` to produce a capture, a
   port record, a replay input, a restart store or a direct-comparison
   endpoint runs again with the library `lib-5bec69a3` and nothing else
   changed: same scripts, same recorded inputs, same seeds and run
   identities, fresh scratch under `E:/ledgr-tmp/pin-port-all/prep22/`.
   Pass the library as the scripts' existing argument. Change a script only
   where it names the build in a file name or cannot take the library as an
   argument, and say where.
   - A store written by `40343f75` is refused by the new build. That is the
     product's rule, not a finding. Rebuild such a store with the new build
     in scratch from the same recorded inputs. Never write to an earlier
     scratch folder, a pin store or a research store.
   - Where a recipe now meets a refusal that one of the integrated cuts
     introduced, record the classed condition and its owner. Do not alter
     the recipe to get around it.
   - The pin arm is not rerun. Pin values are read from the recorded
     outcomes as before.
2. **Compare build against build, by key.** Every current-arm value of the
   new build against the value at the same key from `40343f75`: literal
   equality, unique keys, explicit missing sides, types recorded. Reuse the
   existing comparators and key definitions. Stored-format fields that the
   schema step changes by design are listed by table and field, not
   compared as economics.
3. **Rerun the pin comparisons on the new current arm.** The existing
   comparators that take current captures as input (the direct event
   comparison, the port comparison, the exact replay, the identity and
   union comparisons, the restart comparison, direct comparisons 1 and 2)
   run again on the new captures against the unchanged pin records. The
   integrated build gets its own counts; equality with `40343f75` alone is
   not offered in their place.
4. **Show that the build-against-build comparator can fail.** In a scratch
   copy of the new captures substitute one economic value, remove one key
   and duplicate one key; the comparator must flag each. Keep the outputs.

Comparisons 3 and 4 of preparation 20 do not exist yet and are not part of
this task.

## States

Every key ends in exactly one of the four states of preparation 20, for the
pin comparison and for the build comparison separately: independently
established agreement, attributed difference (owning cut, ticket or
contract rule with its line), unavailable evidence (which side, why),
untested behaviour (why).

A difference between the two builds that no integrated change owns, or a
pin difference that was an agreement on `40343f75`, is a **possible
behavioural difference**: stop at once, write the keyed rows and what you
checked, and end with a report whose first line says so. Do not explain it
away and do not continue.

## What to produce

1. `dev/audit/ws3_ws9/parity/integrated_comparison.md`, at most 60 lines:
   what ran, on which build, with which inputs; the state counts by class,
   kind and workload for both comparisons; every attributed difference
   with its owner; every refusal met; what could not be rerun and why; the
   wall time of each rerun step. Plain words and short sentences.
2. Scripts only where step 1 needs them, in `dev/audit/ws3_ws9/parity/`,
   named `pin_integrated_*`, each with its usage line.
3. In `maintainer_table.md`: a closing section "On the integrated build
   5bec69a3e" with the class counts on both builds side by side, and the
   two lines that say the joint comparison is owed brought up to date. No
   recorded count of an earlier preparation may change silently: if one
   must, say which and why.
4. A closing report: done or not done per step and why; the state counts;
   whether any possible behavioural difference appeared.

## Rules that stay

- One R parent session at a time. The pin library, the pin source tree, the
  recorded outcomes, both installed build libraries and every earlier
  scratch folder are read-only. Original research stores are never written
  and never exercised with a destructive retry.
- Nothing is called equal that was not compared. Do not judge acceptability
  and do not write PASS.
- No private market data, no private adapter code and no path that names a
  user in any file. Do not commit, push, create branches or change git
  configuration. Do not touch anything outside `dev/audit/ws3_ws9/parity/`
  in this checkout.
- Do not start anything this brief does not name.
