# WS11b investigation agents: common rules

Agent-drafted by Claude (the WS11b orchestrator) from the maintainer's brief
`E:/ledgr-tmp/ws11b/briefs/maintainer_brief.md`, which is operative and which
you must read in full first. Your own brief names the sections you own.

## Environment

- Worktree `<home>/ledgr-wt/ws11b`, branch `audit/ws11b-v0.3.0`, at
  baseline `4bbd890d` (= Cut 58 `e062efe0` product). Read
  `dev/audit/ws11b/baseline.md` and `environment.md`.
- Installed package: `E:/ledgr-tmp/ws11b/lib` (ledgr 0.3.0 from the baseline).
  In R scripts:
  `.libPaths(c("E:/ledgr-tmp/ws11b/lib", "<home>/AppData/Local/R/win-library/4.6"))`
  then `library(ledgr)`. Never `pkgload::load_all` the worktree (another agent
  may be reading it; and you test the installed package, not the source).
  Set `Sys.setenv(TMPDIR = "<your scratch>/tmp")` and keep every store and
  temporary file under your scratch folder `E:/ledgr-tmp/ws11b/<your area>/`.
- M1 branches are read only: inspect with `git -C <home>/Documents/GitHub/ledgr show <ref>:<path>`
  or `git -C ... log <ref>`. Never check them out or merge them. Do not touch
  the shared release worktree `<home>/Documents/GitHub/ledgr` except
  for read-only git commands (M1 is working there).

## What you may write

- Only under `<home>/ledgr-wt/ws11b/dev/audit/ws11b/<your area>/`
  (named in your brief) and your scratch folder on E:.
- Never production code (`R/`, `src/`), tests, vignettes, NEWS, contracts,
  NAMESPACE, man, macro plan, roadmap, horizon, RFC pipeline or tickets.yml.
- Do not commit or push; the orchestrator commits.
- No ticket, cut or workstream numbers. M1 reserves Cuts 59–65, WS120–127,
  LDG-3440–3451.

## Command shape (binding)

One plain command per call; no `cd`, no `VAR=` prefixes, no `$(...)`, no
`;` `&&` `||` or pipes, no loops, no heredocs (write files with the Write
tool), no `rm`, no `sleep`, no `Rscript -e`. Run R only as
`"C:/Program Files/R/R-4.6.1/bin/x64/Rscript.exe" <absolute script path> <args>`.
Use `git -C <path>` for git. Grep/Glob/Read tools for searching and reading.

## Evidence rules

- Probe the installed package first through public help and documented
  operations; read internals only after recording what the public surface
  allows (maintainer brief Section 6).
- Every material finding: researcher task, observed behaviour, consequence,
  evidence (script + output under your area), proposed remedy, receiving
  owner, and classification from the brief's Section 10 table. Tag each with
  its M1 status: `baseline` (current installed behaviour), `pending-M1`
  (accepted M1 behaviour not yet integrated), `new` (WS11b finding),
  `revalidate-after-M1`.
- Credit existing investigations (WS11, WS11a, Cut 58 audits, spikes); cite
  them by path rather than repeating them.
- Private data: Sharadar or other vendor data may be used locally where your
  brief says so; commit only aggregates and public-API call shapes. No vendor
  rows, prices, tickers beyond generic labels, credentials, private code or
  identifying local paths (no `C:/Users/...` user paths) in committed
  evidence; refer to private locations as `<private-research>`.
- Proportionate: reuse trusted fixtures and probes; no arbitrary counts or
  scores; no general refactoring ideas without a demonstrated research need.
- Escalate (stop and report) on: a previously unknown correctness or data-loss
  defect; a material conflict with M1's accepted design; an ordinary
  recommended workflow that silently produces misleading results; a private
  adapter dependency that makes a public boundary untenable.

## Output

Your area folder gets a `README.md` (findings table first, then evidence
index), the probe scripts and their recorded outputs. Keep it compact. End
by reporting a short summary: top findings with classification, escalations
(if any), and file list.
