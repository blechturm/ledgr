# LDG-3463 terminal transition evidence

The definitive diagnostic ran on `ebc9cb24af6697e3e1bf00c7e744aa56fefc07c6`.
All 16 stages completed and all 27 assertions passed. The original exact
comparison refused with 25 identity differences. The 25 paths and their
old and new values match the earlier LDG-3462 diagnostic on `f305e6fc`.
The [transition record](../../../bench/v0_2_2_long_window_regression/evidence/terminal_release/identity_transition.json)
binds the redacted files by SHA-256. The saved candidate payload is in
`terminal_release.json`. Its redacted provenance paths make it suitable
for payload comparison. The checker witnesses use the original saved
record with its original build paths.

`moves.csv` records the bisection and same-build fixture edits. Reopened
and resumed identities match their straight and interrupted counterparts,
respectively. The old and new probes used the same installed build of
`bdf950b9d` under R 4.6.1. The old probe reproduces every pinned identity
it reads. The new probe changes just the strategy source and configuration
hashes. The direct family checks in `family.log` reproduce the parameter,
feature, risk and snapshot values on their respective installed builds.
`config_inputs.log` recomputes `config_hash` on every build of the chain
and lists each input that changed. The [attribution](attribution.md) describes the evidence for each cut.
Expand `<home>/` to the local home directory when reproducing the scripts.

Run `witness.R` from the transition checkout with R 4.6.1,
`LC_ALL='English_United States.utf8'`, `LEDGR_INTERNAL_DEBUG=1` and
`TMPDIR` set to the transition scratch directory. Pass the original
definitive candidate checkout and definitive output directory as arguments.
The harness verifies that build, replays the child's actual final comparison
and legacy preflight with the saved record, and invokes the standalone CLI
with its existing self-tests. Review copies and output go to scratch.
The log captures both exit codes for each shared witness. Pending review
matches exit 2 and emit no gate success marker.

## Rehearsal of the accepted state

`accepted_rehearsal.log`, 2027-01-01. The witnesses above cannot show the
state after acceptance: the definitive record was built before the checkers
changed, so a normal run refuses it. A throwaway clone of `b2a6cfcbe` therefore
set the one word `pending` to `accepted` in its own scratch commit and ran the
commands of the certification form, with a fresh build and without `--accept`.
Both commands exited 0 with their success markers, with no difference from the
target. The reference blob was unchanged. After acceptance `--review-pending`
refuses. This is a rehearsal of the mechanism. It is neither the maintainer's
acceptance nor one of the two certification clones.

## Acceptance

The maintainer accepted the record on 2027-01-02 ([decision](https://github.com/blechturm/ledgr/blob/28c535986/dev/release/v0.3.0/maintainer_decisions_2027-01-02.md)) after the
independent Type 1 review `PASS` ([review](https://github.com/blechturm/ledgr/blob/28c535986/dev/release/v0.3.0/ldg3463_review.md)). The transition record now says
`accepted`. The witnesses and `witness.log` describe the pending state at `34027d357`;
run `witness.R` from that commit. The constructor needs the full Git history and
refuses in a shallow checkout. The final two-clone certification and G9 stay separate.

## Earlier sources

- The LDG-3462 [diagnostic](../diagnostic/) on `f305e6fc`.
- The Cut 64 identity rehearsal, `dev/release/v0.3.0/identity_rehearsal_cut64.md`
  on `plan/release-v0.3.0`.
