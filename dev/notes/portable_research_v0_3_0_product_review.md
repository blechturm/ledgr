# ledgr pitch: adversarial product review

**Basis.** Reasoned from the concept description only: no user or market data, no competitor survey, so no uniqueness claims. Treat every judgement as a hypothesis.

## Verdict

Reject the pitch as worded; keep the product. On this pitch, few people would choose ledgr. The three claims lead with what is generic ("ordinary R code"), what is overstated ("reproducible") and what is riskiest ("share one file"). They bury the one capability that sounds like a reason to choose it: reopening a result months later and getting an answer to "why did it buy, sell or not trade here?" without rerunning anything.

On "switch": I expect no audience to port a working pipeline for reproducibility. One narrow audience has a reason to start its next project here: R users running daily long-only equity strategies who must justify results to someone else (a portfolio manager, client, committee or supervisor). Adoption is most plausible after an unexplainable result, or when whoever reviews the research asks for it.

## Who would choose it

| Audience | Pull | Blocker | Call |
|---|---|---|---|
| Small team running long-only money in R | Must explain results to a portfolio manager, client or committee; one data licence covers colleagues | Small population | Best fit |
| Instructor and students | Fixed data handed out; work reviewed without running student code | Needs redistributable data | Good first niche |
| Solo practitioner ("future me") | Explain an old result | Nice to have until burned | New projects only |
| Academic factor researcher | Replication | Long-only excludes long-short portfolios; licensed data cannot ship | Poor fit |

## Findings, ranked by effect on adoption and trust

**1. The differentiator is buried, and "reproducible" overpromises.**

*Scenario:* One reader files ledgr under "another reproducibility tool" and never learns it can explain a skipped trade. Another takes "reproducible" literally, reruns a colleague's experiment with a newer indicator package, gets different numbers and concludes the product lied.

*Recommend:* Lead with explanation from the record. Publish a short "what the file proves / what it does not" box (what ran, not whether the strategy is sound). A product whose value is credibility cannot afford one overclaim.

**2. "Share one file" headlines the feature the fewest people can use, and the release omits what would make it safe.**

Hypothesis, checked by test 1: most paid market data may not be redistributed.

*Scenario:* A researcher pushes a project to a public repository, or sends the file to a collaborator to show one strategy. It carries forty unrelated experiments, the source of every helper and a vendor's price history. A warning in the docs does not help at the moment of attaching a file. Separately, a recipient reads "no research code executed" as "safe", then reruns a stored strategy, which executes the sender's code.

*Recommend:* Keep "one file" as a property (local, no server, yours); demote "share" from headline verb to use case. Teach one file per shareable project from the first tutorial. Tell users what a file contains before it leaves, and make the step from reading to running someone else's code unmistakable. If none of that fits the release, do not market sharing yet.

**3. "Ordinary R code" and "reproducible" pull against each other.**

The more ordinary the code, the more it leans on things a file cannot hold: a CSV in the working directory, a global option, an installed package.

*Scenario:* A helper reads `universe.csv` from disk. It works for the author; the colleague gets an error or, worse, a silently different universe. Or the author fixes a bug in `helpers.R` and can no longer tell whether the file or the script on disk is the truth.

*Recommend:* The proposed path (source, bundle, preserve) is right: scripts are where researchers already are. Teach only that path in the main tutorial and give the personal-package workflow one "when you outgrow this" page. Market the gain, not the absent burden: outside ledgr nobody needs a package to call `source()`, so "no package required" is news only to existing users. "The helpers that ran are kept with the result" is news to everyone.

**4. The scope is a position, but the pitch hides it.**

*Scenario:* The first forum question is "can it short?" or "can I trade at today's close?" The answer is no, and the visitor feels misled by a tagline that never mentioned equities, daily bars or backtesting.

*Recommend:* State the scope in the second line and own it: daily, long-only, decide at the close, fill at the next open. Sell it as fewer ways to fool yourself.

**5. An archive is only as durable as its reader.**

"A compatible ledgr version" is the weakest phrase in the concept. The file is meant to be evidence years later; the reader is a young package whose format may still move.

*Scenario:* Eighteen months on, the file will not open in the current version and nobody remembers which version wrote it.

*Recommend:* Before marketing longevity, publish a plain compatibility promise and a plain-format export, so the evidence outlives the package. Tell users how to back the file up: it is a single point of failure.

**6. Frozen inputs collide with the most common chore.**

*Scenario:* Next month the researcher wants the same strategy on data through today. With cross-vintage re-evaluation out of scope, they have no supported way to tell whether a changed result comes from the new month or from revised history.

*Recommend:* Ship a documented "extend my data" recipe and say plainly what cannot yet be compared.

**7. Builder vocabulary.** "Refusal", "closed file", "trusted script" and "bundle" need user words: "why a trade did not happen", "your helper script".

**Release scope.** The exclusions are sound except one inconsistency: headlining sharing while deferring selective export. Add a contents-before-sharing summary, the compatibility promise and the extend-data recipe. Move the package tutorial off the main path. Judge the release on test 2.

## Marketing alternative

**Backtests you can still explain in a year.**

*Daily long-only equity research in R. Every decision, fill and skipped trade is recorded against the exact data and code that produced it.*

- **Ask why.** Any decision, trade or non-trade, answered from the record with no rerun.
- **One local file.** Frozen inputs and every experiment stay together, on your machine.
- **Your own functions.** Source your helper script; the version that ran is kept with the result.

Then, as a use case: "Hand the file to a colleague licensed for the same data."

Three strategy shifts. First, the value goes to the reader of a file and the cost to its author, so pitch to reviewers (team leads, instructors) as well as authors. Second, make the first experience reading, not writing: publish one demo file built on redistributable or synthetic data with a "three questions" walkthrough, so value arrives in five minutes with no porting. Third, the long-term list is mostly sharing infrastructure, which doubles down on the least-supported assumption; sequence it behind evidence.

## Test before scaling

Set thresholds before running. Samples will be small, so read results as directional.

1. **Problem interviews (5 to 8 R users who backtest, no pitch).** Ask for the last time they could not explain or recreate a result, and whether they could legally send their data outside their firm. If fewer than half recall a concrete incident, explanation is a nice-to-have. If most cannot share, sharing stays demoted.
2. **Cold handoff (5 people, demo file, one page of instructions).** Ask: why did it buy X on this date, why no trade on that date, what data was used? Pass if four answer all three unaided within 15 minutes. Failure means the differentiator is theoretical.
3. **Bring your own helpers (3 to 5 researchers, one real strategy each).** Watch silently. Count stalls at the bundling step and hidden dependencies on files, globals or packages. If most need help, "ordinary R code" fails as a claim.
4. **Say-back test.** Show the current pitch and the alternative for five seconds each; keep whichever more people can restate correctly, scope included.

**What would change my verdict:** interviewees raising sharing unprompted, academics saying long-only is enough, or authors porting real strategies without help.