# WS13 development witnesses

Use reviewed synthetic inputs only. Push the paired `evidence/scratch-1` before
`cert/scratch-1`, with the candidate as its sole parent. The maintainer runs
hosted witnesses separately from this worktree session. Plant one change per
negative witness on a fresh scratch pair. No production settings or writes.

| What | Scratch exercise | Required observation or refusal |
| --- | --- | --- |
| Triggers and provenance | Push the pair, with a design-only candidate change in a repeat. Inspect the event SHAs, workflow SHA/ref and checkout. Dispatch on the scratch ref with exact SHAs, then with the wrong candidate. | Evidence push starts nothing, cert push starts one certification and no ordinary CI, no path filter, and all candidate SHAs agree. A wrong candidate fails before building. Dispatch availability depends on default-branch bootstrap. |
| Ref, pin and concurrency | Omit the paired branch, then move it between an initial run and a native retry. Queue three dispatches for one SHA and another for a different SHA. | Missing evidence refuses. Downstream reads the pinned evidence commit. A retry retaining a successful resolver keeps its evidence SHA. Active and queued same-SHA runs are retained if the host supports queueing; distinct SHAs use distinct groups. |
| One archive and README | Compare every consumer hash, including the README, against G0. Alter a downloaded byte, use a missing archive, and invoke README with a missing archive. | Every consumer reads the original bytes. Missing or altered archive fails before its check or install. README still reads the candidate README.Rmd. |
| Native retry | Plant one visibly transient scratch-only failure after artifact verification. Use re-run failed jobs once. Try a retry that would rerun G0. | The original artifact ID and hash are kept, prior results and failure evidence remain visible, and the final census uses effective results. G0 refuses any rebuild on retry. |
| Site | Include a synthetic hidden file, transfer, recompute identity, then edit, add, remove and rename paths in separate copies. | Both manifests agree before the mutations and differ after each mutation. Compare the deployable tree again during rehearsal. |
| Completeness | On separate pairs fail, cancel, skip or remove one mandatory leg. Skip one required step with an otherwise green job. Also observe the ordinary jobs excluded by the certify tier. | G10 fails on every mandatory omission or non-success and names the job or step. Only conditions independently evaluated as false allow a skip. Cancelling the entire run may interrupt G10, which cannot qualify the run. |
| Evidence durability | Plant a failing R check and a setup or runner failure. Inspect job API names and steps, attempt boundaries, uploaded session output, native diagnostics and job links. | G10 is diagnostic even on failure. Where a tool ran, the evidence preserves its original failure output. A missing required output or API read fails closed. Missing runner output is explained with its native job status/link. |
| Floor, checks and docs | Inspect all G0 subscriptions and run G2/G4 in both required modes/platforms, G11 with one stray Suggests package, the collation/parity probes, G6, and the freshness check. Exercise Cut 73's exact restore, wrong version and unavailable URL, then leave one floor install command pointed at the checkout. | A stray package, wrong version, unavailable source, parity or collation failure, stale docs, and a floor check using other bytes each block. Coverage collects once. G3 refuses until the restore and archive-only runner interfaces land. |
| G9 transport | Start with two synthetic clone directories and an exact manifest. Make separate evidence commits with the wrong parent, two parents, a modification, a deletion, an out-of-bound file, a nonregular entry, a malformed manifest, an unlisted file and a wrong digest. | Each invalid transport fails before hosted semantic checks. A valid transport reaches a named check that waits for LDG-3463. |
| G9 semantics | Once LDG-3463 lands, run its four constructor mutations, candidate/version and provenance mutations, differing payloads or reused paths, bad command exits/markers, and the record self-test mutations. | Each case refuses. The constructor takes its path set from the accepted transition record. G10 requires the hosted bindings. |
| Publication | In an authorized disposable repository, try unsuccessful/foreign/scratch runs, changed workflow/helper, wrong tar/site/evidence, divergent main, existing tag, incomplete or changed ruleset and a Pages ref excluded by policy. Then use an eligible run with and without dry_run. | Every pre-write mismatch refuses. Dry-run prints each intended command in order. With dry_run off the first mutation gate fails with `mutation not implemented`. Closeout records what ran and what is outstanding. |

The first hosted run exercises triggers, provenance, API census, artifact
transfer and G10's failure reporting. Use a valid synthetic transport to reach
`waits for LDG-3463`. Its summary starts with
`DEVELOPMENT RUN, NOT RELEASE EVIDENCE`. Save the run URL and attempt number
with the observations. Run the independent census and deliberate omission
exercise at cut review.

For the first run, put synthetic text at `clone-1/fixture.stdout` and
`clone-2/fixture.stdout` beneath `dev/release_evidence/terminal/`. Add those
files and write `manifest.csv` with columns `path,sha256` using paths relative
to that directory and the hashes of the staged blob bytes. Commit the additions
as the candidate's sole child on the paired evidence branch. The semantic
scaffold stops before it needs actual command receipts or clone records.

The provisional complete pack uses `commands.json` in each clone directory
with `fixture` and `checker` objects. Each has an `argv` array with the
script basename and normalized `<home>/` path tokens, and a numeric `exit`.
The native streams are `fixture.stdout`, `fixture.stderr`, `checker.stdout`
and `checker.stderr`. Match build and record path tokens across the pack.

The publication rehearsal records a SHA-256 of `effective-rules.json` as
emitted by the publisher's verification step and supplies the reviewed
qualification Markdown at dispatch. Set up the protected
`release-publication` environment and a settings-read credential only as
part of the separately authorized repository rehearsal.
