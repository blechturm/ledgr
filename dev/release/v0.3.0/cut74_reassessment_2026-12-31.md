# Cut 74 reassessment: automation, playbook and rehearsal

Role: decision paper for the maintainer. Drafted by the release lead (Claude)
on 2026-12-31 from the accepted proposal, the rehearsal plan, the certification
amendment and the code at `tooling/ws13-workflows` (`dbbebad11`). Checked by an
independent reviewer: SOUND AFTER CORRECTIONS, ten findings, nine applied and
one solved differently; confirmed after five text corrections, applied here.
Binds nothing. Implementation of the publisher and the rehearsal is held until
the maintainer decides.

## Answer

**The rehearsal can shrink from up to 20 dispatches and 18 approvals to
6 dispatches, 3 approvals and 1 rejection.** Three things make that possible:

1. The publisher's checks move into one script. The workflow runs it twice:
   in a read-only job before GitHub asks for your approval, and again after
   approval, immediately before the first write. The same script can be run on
   saved records, so refusals need no approval.
2. Publication becomes two protected jobs in one workflow: the release (main,
   tag, GitHub Release), then the website. GitHub's own re-run then finishes an
   interrupted website deployment. No planted fault and no separate recovery
   workflow are needed.
3. Everything that needs judgement or order moves to the playbook.

**One finding changes the accepted design whatever you decide.** The publisher
must stop unless it reads the complete ruleset, including who may bypass it.
GitHub returns the bypass list only to someone with write access to the
ruleset, and a workflow token cannot be given that permission. As accepted,
publication would always stop at this check. The accepted fallback, a
read-only credential, would fail for the same reason. This rests on GitHub's
documentation. The reviewer also read another project's public ruleset without
write access: the bypass list was missing from the reply.

## 1. Implemented, remaining, eliminated

| Part | State today | Remaining | Eliminate |
| --- | --- | --- | --- |
| Certification workflow (LDG-3471) | Built. Started four times on GitHub; three ran. In the last, eight jobs passed: build, plan, both Ubuntu debug modes, the R floor, Windows, minimal dependencies and coverage | Refuse a mispaired evidence SHA on manual start; nightly floor from a manual start and from the verified archive; one green run. Lint, floor, vignettes and terminal evidence block it and are owned elsewhere | Nothing. It works |
| Completeness check, `finalize.R` (80 lines) | Built. It refused all three runs, as it should | One saved-record check per kind of omission | Nothing; the accepted design needs it |
| Terminal evidence check (130 lines) | Built up to the part that needs LDG-3463 | Connect LDG-3463's constructor; name the registered records | Nothing |
| Publisher (131 lines) | Verifies and previews; writes nothing | Writes, read-back, Pages package check, website job | Preview step; matching of arbitrary Pages patterns (require the exact dispatch ref instead) |
| Rehearsal entry points | Not built | None | Fault injection, seven ways to smuggle a changed input past earlier checks, a Pages-only recovery entry |
| Playbook (LDG-3474) | Drafted, unreviewed | The sections in part 2 | None |

The publisher will have roughly 200 lines in the workflow, the check script
and its saved-record test, against 131 today without any write. The saving is
in what is no longer built and reviewed on top.

## 2. What moves into the playbook

| Responsibility | In the playbook | Stays automated |
| --- | --- | --- |
| Order of the release, start and monitoring of certification | Commands and stop conditions | Completeness of the run |
| Failure classes and the one permitted retry | Checklist; already accepted | Same archive on both attempts |
| Preparing your decision | One page: run, archive, site, evidence, exceptions, open points | The read-only check must be green before GitHub asks you |
| Complete ruleset, with bypass list | Read under your login just before approval and recorded | Every part the workflow token can see, compared again after approval |
| Interrupted publication | Read back what exists, bring it to you, finish only what is missing | Tag must be absent; writes are never forced |
| Checks after publication | Refs, files, website, clean install, README example; first nightly run | Read-back inside the workflow |
| Right target | Before each group of the coordinator's own writes, confirm the repository's numeric ID | The workflow token cannot write to another repository |

**If the release job breaks before the tag exists,** a new start completes it.
If it breaks after the tag, a new start refuses. The coordinator never creates
the tag. They bring you the state and, after your decision, complete the
missing Release from the certified files with documented commands. The website job is still waiting for your approval in the
same run. Before it deploys it checks that `main`, the tag and the Release
match the certified identities, so it cannot run ahead of the repair. If the
website job itself fails in such a run, re-run that single job, not all failed
jobs. Neither
the accepted plan nor this one rehearses this path live; saved records cover
the website job's checks.

## 3. Every rehearsal obligation

**Saved record** means the production check script runs on genuine records of
the green rehearsal run with exactly one thing changed. The unchanged records
must pass, so each refusal has one cause.
**Hosted** means GitHub runs it. **Live** means real writes or settings in the
disposable repository.

| Obligation | Proposed evidence | Guarantee |
| --- | --- | --- |
| Nightly floor entry | Hosted, 1 dispatch | Unchanged |
| Evidence and candidate paired; one run per push | Seen in trial run 2; confirmed by the rehearsal's certification push | Unchanged |
| Evidence missing | Hosted trial push in the ledgr repository, already allowed; stops within minutes | Unchanged, other place |
| Evidence mispaired | Hosted in the disposable repository, 1 dispatch | Unchanged |
| Refuse a scratch run | Saved record | Replaced |
| Refuse an unsuccessful run | Saved record, and the genuine records of the failed trial runs | Replaced |
| Refuse a foreign run | Saved record. In real use the lookup is confined to this repository | Replaced |
| Refuse a changed publisher workflow | Hosted, 1 dispatch, stops before approval | Unchanged; no approval needed |
| Refuse a changed helper | The workflow file, itself bound to the candidate, verifies the commit and a clean checkout before it calls the script; tested with one edited file | Replaced |
| Refuse a changed archive | Saved record, one byte changed | Replaced |
| Refuse a changed site | Saved record: file changed, added, removed, renamed | Replaced |
| Refuse a dropped dotfile in the Pages package | Saved record on the real package; live read-back of a dotfile | Replaced, plus live proof |
| Refuse a wrong evidence parent | Saved record | Replaced |
| Refuse a missing terminal binding, in certification and in publication | Saved record against both checks | Replaced |
| Live ruleset read by the workflow token | Hosted, part of a dispatch above | Unchanged as evidence; see amendment 3 |
| Refuse a changed ruleset, and an incomplete read of the visible part | Saved record | Replaced |
| Bypass list unchanged at the moment of writing | The publisher compares each ruleset's time of last change with your read. Live: you change the bypass list once and restore it | **Weakened:** detects that something changed, not what. If the token cannot see that time, this check is lost |
| Refuse when `main` cannot fast-forward | Saved record: a small local Git history | Replaced |
| Refuse when Pages does not admit the ref | Live: the policy is changed while the approval is waiting; the approved job must refuse and write nothing | Stronger: proves the check after approval |
| Refuse an existing tag | Hosted after publication, 1 dispatch, stops before approval | Unchanged; no approval needed |
| Publisher found on the default branch; right version runs; old Pages trigger gone | Hosted, in the same dispatches | Unchanged |
| Job waits for approval before its first step | Live | Unchanged |
| Claude Code and Codex ask before approving, tagging and releasing; removing the rule is detected | At your machine while an approval waits | Unchanged |
| Six ruleset outcomes | Live: two by publication, four refused pushes by the coordinator | Unchanged |
| Ordered writes | Live | Unchanged |
| Interruption after the Release and before the website | Live: you reject the website approval once | Replaced: a real stop before the website job in place of a planted fault. A failure during deployment is exercised in neither plan |
| Record of completed and outstanding writes | Live: the release job's always-run step lists `main`, tag and Release as done and the website as outstanding; read after the rejection | Unchanged |
| Controlled recovery, completed writes not repeated | Live: GitHub re-runs only the website job, after your approval | Replaced: no separate recovery workflow |
| Read-back, clean install, README example | Live | Unchanged |
| Evidence still usable without GitHub's logs | Read back from the Release | Unchanged |
| Diagnostics from a failing gate | Genuine trial runs 2 to 4, recorded | Unchanged, already obtained |
| Production unchanged; required measurements | Inventory before and after; times from the run records | Unchanged |

**What is lost or weakened.** The bypass list is no longer compared itself,
only its time of change. And the replaced refusals are proven once per version
of the script, not each inside a protected run. The one refusal after approval
shows that the protected job runs the same script and stops before writing.

**Certification checks in the same spirit.** The accepted cut also asks for
separate failed, cancelled, skipped and missing jobs, four site changes and
about 25 terminal-evidence changes. The checks are functions over saved
records. One green hosted run, one hosted retry and saved records give the
same proof. The three incomplete runs took 55 to 72 minutes each; a green run
has not been timed.

## 4. Counts

| | Accepted plan | Proposed | Ceiling |
| --- | ---: | ---: | ---: |
| Manual dispatches | up to 20 | 6 | 9 |
| Approvals | up to 18 | 3, and 1 rejection | 5 |
| Native re-runs | not counted | 2 | 3 |
| Certification runs in the disposable repository | at least 4 | 1 | 2 |
| Your time | 163 to 215 min | about 80 to 115 min | |

- **Dispatches:** nightly floor; mispaired evidence; changed publisher;
  publication refused after approval; publication; existing tag.
- **Approvals:** refused publication; publication; website after the
  interruption. The rejection is the interruption.
- **Re-runs:** the website job in the disposable repository, and one
  certification retry in a scratch run of the ledgr repository.
- **Your time** assumes that the coordinator prepares the repository settings
  as documented commands and you confirm each. If you set them by hand, add
  about 30 minutes. About 20 minutes are the two client checks and 25 the
  review of public contents before and after.

## 5. Effort, recurring cost, maintenance

- **Remaining agent work, a guess:** 4 to 6 hours for implementation and its
  review, and 3 to 5 for the independent census, the close review and running
  the rehearsal. Spread over two or three days by hosted runs and
  prerequisites. Basis: the present tooling, 720 lines with two reviews and
  three hosted corrections, took about three and a half hours on December 30.
  The accepted estimate was 30 to 44 agent hours plus 11.5 to 17.5 of review.
- **Each later release:** one hosted certification, a coordinator following
  the playbook, and 15 to 20 minutes of your time with two approvals, one for
  the release and one for the website.
- **Another live rehearsal** only when the publisher, the ruleset or the
  protected settings change materially. Otherwise the saved-record test runs
  in seconds.
- **Maintenance:** no new dependency, service, credential or framework.

## 6. Effect on the schedule

- **Freeze:** no loss if you decide on January 1, because the publisher work
  was next in line anyway. The rehearsal needs a green certification, hence
  lint, floor, vignettes and LDG-3463. Realistic start: January 5 or 6.
- **Rehearsal:** one day in place of two to three.
- **Publication:** the forecast stays January 15 to 17. The change removes one
  to two days of tooling risk; the campaign nights become the limiting item.
- **Risk retired early:** the ruleset finding would otherwise have stopped the
  first live rehearsal.

## 7. Amendments that need your approval

"Item" means the certification amendment of 2026-12-30.

1. **Job structure.** Changes item 10 ("workflow of plain steps"), Cut 74
   section 3 ("one protected publication job") and section 4 ("No ...
   publication script").
   New: one workflow with a read-only check job, a protected release job and a
   protected website job, and one check script.
   - The release job fetches everything afresh and runs the script again after
     approval, before its first write. It uses no files from the check job.
   - Before its first write it also builds, checks and uploads the Pages
     package, with dotfiles and 30 days' retention.
   - The website job uploads nothing. Before deploying it checks that `main`,
     the tag, the Release and the package match the certified identities. It
     runs in the `github-pages` environment. It waits for approval once the
     release job's first write has happened, even if that job then failed.
   - Only the release job may write contents. Only the website job may write
     Pages.
2. **Refusal evidence.** Changes item 9, Cut 74 section 5
   (`disposable-preflight`, `scratch-site`), section 6 (the scratch-run
   refusal) and LDG-3473's acceptance ("The real publisher refuses every named
   preflight defect").
   New: refusals may be shown by the production check script on genuine saved
   records with one change each. Hosted or live proof stays where section 3
   says so.
3. **Ruleset.** Changes item 10, the synthesis's section 5 item 5, Cut 74
   section 7 item 1 and closing amendment 2.
   New: the coordinator reads and records the complete ruleset under your
   login just before approval. The publisher compares every part its token can
   read, including the time of last change, requires that its own token cannot
   bypass the rules, and stops on a difference or an incomplete read of those
   parts. The bypass list itself is not compared. No credential is added.
4. **Interruption and recovery.** Changes Cut 74 section 5
   (`disposable-publish-and-recover`), synthesis D10's list of commands that
   always ask, and synthesis D11 ("the only release path").
   New: the interruption is a rejected website approval. Recovery is GitHub's
   re-run of that job, after your disposition and with your approval. A re-run
   of a publication run joins the commands that always ask in both clients.
   After your decision the coordinator may create a missing Release from the
   certified files; never the tag.
5. **Website approval.** Changes Cut 74 section 7 items 2 and 3.
   New: you are also required reviewer of the `github-pages` environment. One
   more click per release protects recovery. The policy still admits only the
   exact dispatch ref.
6. **Certification evidence.** Changes Cut 74 section 5
   (`scratch-completeness`, `scratch-site`, `scratch-terminal`).
   New: saved records for the listed omissions and changes, with one green
   hosted run and one hosted retry.

Everything else stands, including your separate authorization of the
disposable repository, its public markings and tag, every setting, and
publication.

## 8. Recommendation

Approve all six. **Strongest alternative:** approve 3 only, which is needed in
any case, and keep the accepted rehearsal. That exercises every refusal inside
the protected workflow, at the price of about 15 more approvals and of building
entry points that exist only for the rehearsal.

## 9. Not verified

The rehearsal or first hosted check shows each of these except the third,
which stays unproven.

- That GitHub asks for a new approval when the rejected website job is re-run.
  Its documentation is silent. If it does not, the always-ask rule of
  amendment 4 is the only gate for that re-run.
- That the workflow token sees a ruleset's time of last change, and that a
  changed bypass list moves it.
- That the website job can stay open for approval when the release job broke
  after its first write, for example if the runner is lost before it reports
  the first write. If not, that recovery needs another route, which returns to
  you.
- That the workflow token may move `main` to a candidate whose workflow files
  changed. GitHub restricts this for some credentials. The rehearsal candidate
  must therefore differ from its `main` in at least one workflow file.
- That the check script behaves the same on saved and fetched records. The
  design saves every reply first and checks only saved files, so both uses run
  the same code. Review confirms this.
