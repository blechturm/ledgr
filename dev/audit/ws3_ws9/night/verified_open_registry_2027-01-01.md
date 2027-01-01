# Verified-opening input registry: first real build, 2027-01-01

Role: finding for the release lead and the maintainer. Shared mode, untimed.
Aggregates only; no identifier, root or value of a private store appears here.

## Short answer

- The registry is composed: four fixtures in both formats, eight stores.
- The registered protocol's preflight refuses it:
  `Verified-open common content differs across arms: sharadar`.
- Cause: the content rule compares `fact_id` and `set_id`. The product
  generates both itself, by a different recipe in the old store format
  (schema 134) than in the current one (schema 137). For a store whose
  facts carry generated identifiers they can never be equal across the two
  formats.
- With those identifiers left out, all ten tables of the two private stores
  are equal row for row.
- The verified-opening pair cannot run on the registered protocol. A change
  of the content rule needs the maintainer.
- A preflight costs about 20 seconds (all eight digests; measured once).

## What was built

| Fixture | Old format (comparator `be7c1d87`) | Current format |
| --- | --- | --- |
| `tiny_bars`, `tiny_facts`, `large_facts` | built today with the comparator's install, 11 seconds | built today with the stand-in `5bec69a3`, 10 seconds |
| `sharadar` | the comparator's private store built 2026-12-31 | the private store of the Cut 43 gate registry |

Builder: `night/measure/verified-open-inputs.R`. Stores and registry are in a
local private folder outside the repository. The protocol binds a store by
its format, not by the commit that sealed it, and the integration tip is
still schema 137; whether the three public current-format fixtures are
rebuilt with the candidate (one minute) is an open point, not a blocker.

## The refusal

The preflight's own content function, per table, on the two private stores:

| Tables | Row counts | Content under the registered rule |
| --- | --- | --- |
| bars, instruments, fact families, sessions (and two empty tables) | equal | equal |
| lifetime, membership, membership sets, corporate actions | equal | different |

Per field in the four differing tables: every field is equal as a set of
values with equal null counts, except `fact_id` (lifetime, membership,
corporate actions) and `set_id` (membership, membership sets).

The same row-level comparison with `fact_id`, `set_id` and
`supersedes_fact_id` left out of the projection: all ten tables equal.

Where the identifiers come from: at the comparator,
`R/availability-facts.R` (`ledgr_fact_ids`, a digest of the row's canonical
JSON; set identifiers likewise); on the integration branch,
`R/snapshot-native.R` (a different hash). The row encoding changed with the
store format, so the generated identifiers changed with it.

Why it was not seen before: the content rule was added in this protocol
draft and was qualified on the public fixtures only. Their facts have no
generated identifier in the compared fields (`large_facts` supplies its
own; sessions have none). Today was its first run on a real pair.

## Options

| | Change | Cost | What the check then says |
| --- | --- | --- | --- |
| A, recommended | A second content rule that leaves out the product-generated identifiers (`fact_id`, `set_id`, `supersedes_fact_id`); everything else as it is | About 10 lines in the protocol's `workloads.R` (draft and registered copy), the rule text, the self-test; registration again; one confirmation. No clock, cell, pair count or limit changes | Equal content of all substantive fields, row for row. Identifiers join the values the rule already excludes as format-specific |
| B | Keep the rule; make the identifiers equal by supplying them from the adapter on both arms | Changes to two adapter generations and a rebuild of both private stores; the candidate arm would then use a store no other private row uses | As registered |
| C | Move the pair's private cells, or the pair, out of night 1 | None today | The default-thread private cell is a gate; it would stay open |

Option A does not weaken a gate or limit. It changes what "same content"
means for the inputs, so it is the maintainer's to decide. The evidence
above is what A would have to pass, and it passes.

## Records

Scripts (owner's scratch, print aggregates only): composition of the
registry, per-table and per-field comparison, comparison without
identifiers. The composed registry has no digests for the private rows yet,
because the preflight stopped; nothing was written into a record.
