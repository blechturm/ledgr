# Workstream 77 close review (Cut 47, LDG-3359)

Role: record. Independent workstream close review.
Status: under review
Authority: provisional under inst/design/rfc_cycle.md, Briefs.
Mode: Type 1. Brief drafted by Codex for the maintainer; provisional until
the maintainer rereads brief and response together (rfc_cycle.md, Briefs).
Reviewer: Claude CLI (Opus 5.5), clean context, read-only. Date: 2026-12-20.
Reviewed range: a1c6f253..fb7752d1, plus evidence commit 7becfde2 for
LDG-3359 (tickets.yml:20648-20753) and the review folder
ledgr-cut47-a1c6f253/review.
Verdict: CHANGES_REQUIRED. One blocking finding (F1, a single table cell)
and three non-blocking findings. No NEEDS_TYPE_2.

**Review question.** Does the implementation and evidence satisfy accepted
Cut 47 revision 2, and are its inputs right? Independently check the tree,
scope and evidence.

Claude had read-only file and search tools. It inspected the supplied
diff, source files, probe scripts and raw logs without rerunning commands.

## Verified

- Scope and branches: seven files, matching decision (3) and acceptance 1
  (candidate.diff; scope.log:1-14; history.txt:1-6).
- Version: DESCRIPTION, archive, installed package and the first numbered
  NEWS section all say 0.3.0. The Sharadar sentence in NEWS.md:363-366 is
  the contracts.md:3720 text word for word. The test's selection and
  expectations are unchanged; only the comment at line 12 changed.
  Published notes are byte-identical to the base.
- Version stamps and identity: probe.log:29-39 shows 0.3.0 on the run, the
  stored strategy, its dependency record and the saved sweep. Session IDs:
  default = repeat = explicit 0.3.0 (15b5b0db...), distinct from 0.2.2
  (6b64b15a...). No code compares stored versions in a way that could refuse.
- Verification: suite 8,741 / 0 / 0 / 0 with debug on and off; debug
  comparison identical (12 workloads, 57 outputs); lint 0 findings (230
  files); R CMD check OK on Windows (R 4.6.1) and Ubuntu (R 4.6.0) on the
  same archive. Ubuntu first failed four expectations because the system
  had no en_US.UTF-8 locale; the CI workflow provisions it, and after
  provisioning the same archive passed. No test was weakened.
- Governance: 1,641 base findings -> 1,638, none introduced, three resolved
  (gov.log:8-10).
- Routing: the rewrites to sweep-architecture, benchmark-methodology,
  persisted-data-execution-placement, oms-order-lifecycle and
  release-candidate-ci-evidence agree with revision 32 and the roadmap.

## Findings

### F1 (medium, blocking): execution-policy is relabelled as non-binding

`inst/design/rfc/README.md:108` changes the state from **Due** to
**Parked**. README.md:19-20 defines Parked as "the trigger has not fired;
this is non-binding routing, not a roadmap promise". This route is a
binding promise:

- ledgr_roadmap.md:185-188 defers scaling and partial fills "to the
  execution-policy RFC before changing defaults or making a first CRAN
  release";
- macro_plan.md:752-755 says "The RFC remains due before a default change
  or first CRAN release";
- the row's own sources are accepted Section 14 obligations (Cost API and
  OMS syntheses).

The trigger has not fired, so Due no longer applies either. The matching
state is **Obligations open** (README.md:21-22). Rows with unfired triggers
from the same syntheses already use it (README.md:99, 116). Cut 47 decision
(2) required the change to "preserve the later policy triggers". Calling
the route non-binding weakens it.

The governance report cannot catch this because it checks Trigger and Route
only on Obligations-open rows (tools/governance-report.R:913-922). A zero
"introduced" count therefore does not show that state changes are right.

Action: set the cell to `**Obligations open**`. The row already names both
**Trigger:** and **Route:**, so the governance report stays clean. Rerun
the governance comparison, or confirm by diff.

### F2 (low, non-blocking): the identity record omits derived identities and a contract gap

The cut's identity impact (tickets.yml:9786-9792) and the LDG-3359 evidence
say only that walk-forward hashes the version into `session_id`. Two more
identities follow from it:

- fold test run IDs (`wf_<session_id[1:12]>_fold_...`,
  R/walk-forward.R:717, 1143-1144);
- a walk-forward candidate's reproduction key, whose source sweep is the
  `session_id` (contracts.md:820-821).

WS3's comparison with v0.2.2 (macro_plan.md:376-379) will therefore see
different walk-forward run IDs and reproduction keys between builds. These
are version effects, not economic differences.

Separately, contracts.md:789-792 lists the inputs to `session_id` without
`ledgr_version` (or `walk_forward_schema_version`). The code includes both
(R/walk-forward-identity.R:235-236). This gap predates Cut 47, and contract
edits are out of its scope. The version bump makes it visible.

Action: add one sentence to the Cut 47 identity record or close record
naming the derived identities. Route the wording gap in contracts.md:789-792
to a named owner. Not NEEDS_TYPE_2: Cut 47 decides nothing about whether
the version belongs in session identity. Reconsidering that would be a
separate Type 2 question.

### F3 (low, non-blocking): the pkgdown failure has no durable owner

The full site build fails at `_pkgdown.yml:157` (LEDGR_LAST_BAR_NO_FILL is
no longer a topic; site.log:20-22, 82-84). `ledgr_backtest` at line 160 is
also stale. The failure predates Cut 47: the file is identical to the base
(scope.log:22-24). The evidence (tickets.yml:20748-20753) records this
honestly and routes it to WS12.

However:

- revision 32 starts release-check repair in stage B
  (macro_plan.md:291, 2509);
- WS13 binds pkgdown to certification (macro_plan.md:1016-1019);
- WS12 has no reference-index item;
- the route exists only in a ticket's evidence text, where the owning cut
  will not read it.

The release-gates contract asks for a local pkgdown build "where practical"
for documentation changes (contracts.md:3740-3741), so the site remains
unverified.

Action: the maintainer names the owner (WS13's early release check fits
revision 32; WS12 is the alternative) and records the route in the Cut 47
close record and in that owner's entry.

### F4 (low, non-blocking, routing only): an article still calls v0.2.2 current

`vignettes/research-to-production.qmd:124-126`, under "What The Current
Research Layer Delivers", says "The v0.2.2 release line is a
correctness-first research layer". The installed 0.3.0 package ships this
article. Stage A does not cover articles (macro_plan.md:290), so this is
not a defect of Cut 47. The cut's inventory (tickets.yml:9744-9756) did not
look for user-facing current-tense version text.

README.md:60 and vignettes/sweeps.qmd:592 cite attributed v0.2.2 records
and are correctly kept.

Action: route to the WS12/stage E editorial pass. No change in Cut 47.

## Observations (no action required)

- `spot-crypto-readiness` (rfc/README.md:101) is now **Obligations open**.
  Its listed sources are a spike closeout and a horizon entry, not an
  accepted synthesis (README.md:21-26). The roadmap carries the commitment
  (ledgr_roadmap.md:242-247), so the state is defensible. The maintainer
  may prefer to name the roadmap as the source.
- Windows ran 8,741 expectations and Ubuntu 8,740, both with zero skips.
  The ticket states both counts without explaining the difference. One
  line would close that.

## Counts

One independent Type 1 close-review invocation for workstream 77, round 1.
