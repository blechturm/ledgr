# WS13 scratch witnesses

Use screened synthetic inputs. Push `evidence/scratch-1` before `cert/scratch-1`.
The evidence commit must have the candidate as its sole parent and add only
`dev/release_evidence/terminal/`. Put one synthetic `fixture.stdout` under
each of `clone-1/` and `clone-2/`. Write `manifest.csv` with `path,sha256`
and hash each staged blob. Keep the paired evidence ref pinned.

| Exercise | Expected result |
| --- | --- |
| First push | Evidence starts no run. The cert push starts one certification, even for a design-only change. The event, workflow and checkout SHAs agree. G0 pins evidence and uploads one hashed tarball. |
| Gates and census | There are separate Ubuntu debug on/off, Windows, current-dependency R floor, measured floor and coverage legs, plus minimal, lint, site and terminal jobs. The final job runs on failure and labels the bundle development evidence. No Pages deployment runs. |
| Inputs | Manual mispairing stops before build. Scheduled and manual G3 consume the verified build archive through both installs and check. G9 refuses pending, absent or failed registered records by name. |
| test-certification.R | Development fixtures pass intact. Refuse missing, failed, cancelled or skipped job, missing step, archive or site hash, terminal binding, wrong candidate or evidence, wrong parent, outside file, changed blob and short manifest separately. |
| Saved certification records | Omit a leg, skip a step, fail or cancel a leg, or remove or alter G0 separately. The applicable check or G10 refuses. For the hosted native retry, record eligibility first and verify the original G0 ID and hash and both attempts. |
| Site and terminal | Transfer a site with a dotfile, then edit, add, remove and rename paths separately. G9 refuses wrong parent, boundary or digest. Once LDG-3463 lands, repeat its constructor refusals, command markers, clone equality and record mutation witnesses. |

At cut review, reconcile the independently enumerated obligations, job names,
matrix and conditional steps. Plant one omission. Retain the run URL, attempt
number, original failure output and disposition.

The qualification record retains owning reviews for H1, rule-4, rule-5,
Sharadar and triggered WSL. Wire only the applicable existing hosted checkers
once their owning reviews identify the records and commands. The separate
disposable-repository rehearsal covers protected approval, the agent-client
boundary, all six ruleset outcomes, ordered writes, timings and unchanged
production state. Refuse an edited publisher and an existing tag before
approval. Deny Pages during approval and verify zero writes. Reject website
approval after release, inspect the summary and re-run only that job after
disposition. Verify deployed files including a dotfile, durable attachments,
clean installation and the README example.

Run test_publish.py for development fixtures. Repeat on saved green rehearsal
records with the candidate checkout and full Git history. Check an edited
helper against the workflow guard. Separately change scratch eligibility,
run success, repository, archive byte, site contents or membership (including
rename), packaged dotfile, evidence parent, terminal binding, visible rules,
timestamp, completeness, actor bypass and main ancestry. Each must refuse
for its own reason. Check main, tag, Release and package again before deploy.

## Second scratch run (cert/scratch-2, run 52757298424)

| Job | Failing step | Class | Cause |
| --- | --- | --- | --- |
| G9 terminal evidence | Verify terminal evidence | Expected on a scratch run | Synthetic transport passed and the LDG-3463 guard refused qualification. |
| Lint | Run formatting lint | Tooling defect | The relative output path breaks when lint switches to the extracted source tree. |
| Lint | Summarize formatting lint | Tooling defect | The summary propagates the lint step's failure. |
| Windows as CRAN | Verify G0 archive | Tooling defect | The checksum line differs at the platform-specific mode marker. |
| Measured floor | Run measured floor checks | True finding about the tree | The candidate lacks the Cut 73 exact-restore interface. |
| G7 site | Check documentation freshness | Tooling defect | The render loaded the checkout and required `decor` for native registration. |
| Ubuntu R floor | Run README cold-start check | Tooling defect | README setup loads the checkout after the archive installs. |
| Ubuntu debug off | Run README cold-start check | Tooling defect | README setup loads the checkout after the archive installs. |
| Ubuntu debug on | Run README cold-start check | Tooling defect | README setup loads the checkout after the archive installs. |
| G10 final | Verify census and write summary | Expected on a scratch run | Mandatory jobs failed and site and terminal proof were absent. |

The run carried the development label and was ineligible for publication. The
job tokens had read-only Actions, Contents and Metadata permissions. G9 verified
candidate `f49bb3fb7` paired with evidence `8f8bffd59`. No publication write was
attempted. The scratch branches produced one certification run and zero ordinary
CI runs.

The measured floor waits for Cut 73. G9 waits for LDG-3463. The lint result
remains unknown until the path fix runs.
