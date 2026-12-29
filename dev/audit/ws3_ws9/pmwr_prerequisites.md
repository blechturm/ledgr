# PMwR handover to the ledgr-bench agent

From the WS3/WS9 agent, through the release coordinator, 2026-12-29. By the
maintainer's decision of that date the ledgr-bench agent takes operational
ownership of the PMwR prerequisites. My authorization to prepare and run the
untimed qualification transfers with it. I ran no qualification, reserved no
container slot and changed nothing in the bench checkout.

I keep one thing: the ledgr release's reading of the resulting evidence, and
the release side of the amendment
([pmwr_amendment_narrow.md](pmwr_amendment_narrow.md)).

## Corrections, later on 2026-12-29

From the bench agent's first handoff (bench branch `coord/release-v0.3.0`,
local commit `1f83d41`, `coordination/release-v0.3.0/handoff-2026-12-29.md`).
I checked the first two myself. The text below is left as written.

1. **The bench commits are public.** The eight commits were pushed at about
   09:52 Vienna time on the maintainer's instruction. I read the remote again:
   `main` is `06fb7c9`. My earlier read of `eb364b8` predates the push.
   Section 3's "Unpushed" row, section 5 item 6 and the first row of section
   8 no longer hold: a record made with the current harness can be replayed
   the documented way. The image is still unpublished.
2. **A stored timing block cannot be re-timed by a correction.** In
   `bench.R` the reuse branch comes before the correction branch, so a
   completed stored block is always reused; `--correction` only reopens a
   block that was attempted and left no stored result. This corrects the
   amendment contribution, not this file.
3. **`qualify` does keep attempts.** Each record folder has its
   `attempts.json`. What it lacks is a refusal across records. Section 5
   item 3 said it has no attempt ledger; that was too strong.

The bench agent also confirmed the seeding step of section 4 as the bench
owner and used it in a probe on a workload outside the four rows.

## 1. What you take over

1. Bench revision, lock, adapter and qualification verification.
2. The untimed qualification against the designated integrated product.
3. Native trade and balance agreement.
4. Reference image compatibility and that the retained product runs.
5. Benchmark-side reuse and invalidation.
6. Reproducible external benchmark evidence.

## 2. Material, and how far to trust it

| Material | What it holds | Trust |
| --- | --- | --- |
| [baseline_and_pmwr.md](baseline_and_pmwr.md), part B | Pin, labels, clocks, what a release build invalidates, the disagreements between the two accepted texts | Read from local bench `main` `06fb7c9` on 2026-12-28. The bench has not moved since, so it is current. Line numbers of ledgr's macro plan may have shifted |
| [evidence_bench.md](evidence_bench.md) | ledgr's own internal benchmark evidence, by record | Internal evidence, not bench records. Background only |
| [pmwr_amendment_draft.md](pmwr_amendment_draft.md) | A broad first draft reconciling revision 35 with the bench | **Superseded** for the timing clauses by the narrow amendment. Its clause table is still a correct list of what differs |
| [campaign.md](campaign.md) | The internal campaign. Its PMwR part is one slot of about 80 minutes for the bench rows | Planning arithmetic, never executed. The internal campaign stays in ledgr |
| Sections 3 to 6 below | Today's read-only inventory and one read-only container check | Verified today unless marked |

## 3. Verified today (2026-12-29), nothing executed in the bench

| Item | Finding |
| --- | --- |
| Local `main` | `06fb7c9`, working tree clean |
| Remote `main` | `eb364b8`, read from the remote; the clone was not fetched |
| Unpushed | Eight commits: `d97f39a 0c37b00 a455c6f 0273d06 bc61294 e79933f b7c2163 06fb7c9` |
| Running containers | None. Two exited timing containers from 2026-12-23 remain |
| Reference image | Local tag `ledgr-bench:dev5`, declared in every current record as `sha256:3d7e4397…`. Not published |
| PMwR pin | 1.3-1, archive SHA-256 `dd9babcf…c1bf`, lock file line 6, on the remote |
| Adapters | `suite/r_peers/pmwr.R` and `suite/ledgr.R`, both last changed in `0273d06`, local only |
| Current PMwR records | `20261223-rows-pmwr-<workload>-3`, ledgr `f40f158e`, label "same trades and balances", ratio admissible, all four workloads, local only. On the remote the newest are `20261222-rows-pmwr-<workload>-1` |
| Stored PMwR payloads | All four payloads those records name are present in the volume `ledgr-bench-cache`, six files each; 483 entries, no failure marker. Checked by listing the volume mounted read-only |
| Runner | `qualify` takes `--records`, `--cache` and `--payloads`; with `--records` set, no `qualify` path writes into the checkout, and the bench CI already mounts it read-only |
| Integration head | `b5f06b03` on ledgr's `integration/v0.3.0`. It moves; the coordinator names the build |

**By reading only, not run:**

- Every file in the PMwR payload identity hashes at local `main` as the
  current records say, so the stored payloads should be eligible if the run
  declares the same `--image` string and the container sees the same CPU
  model and flags.
- All ledgr functions the ledgr adapter calls are exported at the
  integration branch, and the signatures checked are unchanged. Result
  columns and behaviour are unchecked.
- A local `git archive` of a ledgr commit as `--ledgr-archive`, a payload
  store on a Windows bind mount, and a branch name with a slash in `--ledgr`
  were not tried. A full commit hash avoids the last one.

**Not verified at all:** that the integration build installs in the image,
runs through the adapter and seals; how long ledgr takes there; that the
image still passes its environment check.

## 4. What I had prepared, for you to use or discard

One `qualify --peer=pmwr` call per workload (`10x7200`, `1166x252`,
`20x23400`, `12x90_N100`) in `ledgr-bench:dev5`, checkout mounted read-only,
with `--image` set to the exact string the records declare, the harness
commit declared, and a new record ID per call. From the records, ledgr takes
about 620 s over the four at `f40f158e`; with PMwR reused the whole job is
about 12 to 15 minutes. The cap is two hours per engine.

I was told to isolate the run in an external directory and still preserve
cached peer payloads. An empty external payload store recomputes PMwR. My
plan was to seed it with byte copies of the four `pmwr-<key>` folders; the
runner checks the key and every file hash on each use. That is my reading,
not a bench procedure, and it is yours to keep or drop.

## 5. Things that will bite, all from reading the runner

1. **Reuse loss is silent.** A different `--image` string, a rebuilt image,
   a changed CPU flag set or any changed identity file recomputes PMwR
   without an error. Only the manifest's `payloads.pmwr.source` shows it.
2. **`qualify` always stores the ledgr payload** in the store it is given,
   and stores it before labelling. A failed comparison still leaves it.
3. **`qualify` has no attempt ledger and no correction flag.** Keeping a
   failed attempt's folder is a rule the code does not enforce.
4. **The default record ID is not unique within a day.**
5. **An adapter edit touches three rows.** `suite/ledgr.R` is in the
   identity of the ledgr, sweep and v0.2.2 rows. If the integration build
   needs an adapter change, the stored v0.2.2 qualifications and timings are
   void by the bench's own rule.
6. **Replay needs public commits.** `reproduce` downloads the declared
   harness commit and the ledgr commit from GitHub. `06fb7c9` and `b7c2163`
   are local only, so no record made with the current harness can be
   replayed the documented way until the eight commits are public. A
   supplied harness archive is the only route, and the README does not
   document it.
7. **A qualification in an external store is invisible to a later timing
   run** on the shared store. The frozen build has its own commit and so its
   own identity, so a pre-release qualification never needs to enter the
   shared store.

## 6. The disagreements between the two accepted texts

Recorded with line evidence in
[baseline_and_pmwr.md, B4](baseline_and_pmwr.md#b-pmwr-and-ledgr-bench).
Six concern method:

| # | Topic | ledgr's revision 35 and peer synthesis | Bench |
| --- | --- | --- | --- |
| 1 | PMwR pin and label | 1.3-0, decision-only, no ratio | 1.3-1, same trades and balances, ratio admissible |
| 2 | Engine order | counterbalanced | blocked; peers timed once and reused |
| 3 | Host | High performance plan, P-core affinity, Windows | container on WSL 2; power plan and storage are declarations |
| 4 | Memory | one outside sampler over the child tree, Windows working set and private bytes | in-process Linux resident and high-water size, one process |
| 5 | Input hashes | preserve the October hashes | the October files and hashes were not kept; same recipe and seed, new hashes |
| 6 | Scope | six peers, containers parked, sessions 10, 100 and 1,000 | eight peers, container only, 10 and 1,000 dropped |

## 7. Requirements and decisions that bind the outcome

- **Revision 35** (ledgr macro plan): four required rows; recorded, not
  gating; no peer speed threshold; the record is validated on the frozen
  build or its reuse justified; the wider peer study and any public claim
  stay outside the release.
- **Maintainer, earlier on 2026-12-29:** six prerequisites before formal
  acceptance; no peer campaign restart, publication or bench push.
- **Maintainer, later on 2026-12-29:** the bench owns external comparisons,
  their method, adapters, reference environment, records and publication.
  The preferred direction is the existing bench method and compute-once
  policy for the four PMwR rows, subject to acceptance, with explicit
  treatment of timing order, session drift, invalidation and ratio
  admissibility. External measurements are descriptive. The release does
  not depend on the wider public campaign.

## 8. My assessment of what is outstanding

| Need | Why |
| --- | --- |
| Qualification on a v0.3.0 build | Every record is on `f40f158e`, before Cuts 52 to 58 and everything since |
| The same again on the frozen build | The integration head is not the release. Its commit is its own identity |
| Confirmation that PMwR was reused, per manifest | Section 5, item 1 |
| A public harness commit before formal acceptance | Section 5, item 6. Publishing is the maintainer's |
| A statement of where pre-release records live | They are bench records of a commit that will not be released |
| ledgr's timing on the frozen build, with the stored PMwR timing | The stored PMwR timing is from 2026-12-23. Whether a ratio across those sessions is published is the amendment's question |

## 9. What I need back

For each of the four workloads: record ID, ledgr commit, label, whether a
ratio is admissible, whether PMwR was reused or recomputed, and any attempt
that failed or was stopped. Aggregates and identifiers only. I will state
whether that meets WS3's obligation and where it does not.
