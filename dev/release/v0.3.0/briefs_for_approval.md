# Two Type 2 briefs for maintainer approval

Agent-drafted by the release lead (Claude, Opus 5.5), 2026-12-28. Under the
[brief rule](../../../inst/design/rfc_cycle.md#briefs) neither is operative
until the maintainer approves it. Neither was drafted by the author of the
design it challenges. The seed author is the WS3/WS9 agent (Claude,
Fable 5.2).

Rotation, per [role rotation](../../../inst/design/rfc_cycle.md#role-rotation):
- response: Codex, fresh session;
- seed v2: the seed author;
- synthesis: Codex;
- final review: a clean-context Claude.

## Brief 1 · Membership authority and evidence correspondence (response)

**Mode: Type 2.** Respond to
[seed v1](https://github.com/blechturm/ledgr/blob/8242680f/inst/design/rfc/rfc_membership_authority_evidence_correspondence_v0_3_0_seed.md)
on the installed release build. Read [investigation A](https://github.com/blechturm/ledgr/blob/8242680f/dev/audit/ws3_ws9/correctness_a_membership.md),
its probe, and the [note for WS126](https://github.com/blechturm/ledgr/blob/8242680f/dev/audit/ws3_ws9/ws126_format_note.md).

**Non-negotiables.**
- Committed evidence must correspond to the membership axis the strategy was
  given, and every later read (full, selective and point) must independently
  detect a wrong reconstruction.
- Commit-time verification plus a stored per-epoch commitment is the
  preferred direction (maintainer decision A4).
- Old records are rebuilt with no inference (A6).
- No stored holds, no second fold, no execution on read, and no migration or
  compatibility reader.

**Answer first: representation.** It sets Cut 64's format transition. What
is the smallest stored representation that delivers that proof, and is it
sound? Settle it concretely enough for WS126 to schedule:
- relation or columns;
- keys;
- digest definition, with its test vector;
- version constant;
- writer placement and recovery lifecycle.

**Then:**
- What do the proposed commitment and comparisons detect and miss? Cover
  equal-width substitution, reordering, collation and setting changes,
  resolver defects, copied stores and damaged rows.
- What do they cost at publication and per read, against the Cut 43 memory
  constraint?
- Is the order-independence authority rule right, including the case of a
  complete set tied with a partial set? Does it refuse any legitimate
  workflow?
- What does each remaining seed question (§9) need before a cut?

Execute your claims. Return a verdict (PROCEED / REVISE_SEED / REJECT) with
evidence.

## Brief 2 · Caller-supplied connections (focused review of investigation B §7a)

**Mode: Type 2, narrow.** Do not reopen C3 or the session-pin decision for
connections ledgr opens. Read [investigation B](https://github.com/blechturm/ledgr/blob/8242680f/dev/audit/ws3_ws9/correctness_b_shared_settings.md),
especially §7a and its probe `dev/spikes/shared_settings/caller.R`.

**Non-negotiables.**
- ledgr never modifies caller-owned settings; the Cut 42 Roaring safeguard
  is the only exception.
- Existing reconstruction and refusal semantics hold.

**Question.** On the six exported entries that take a caller's connection,
does running ledgr's work on a session-pinned connection derived from the
caller's (option C3) preserve legitimate workflows? If it does not, what is
the smallest reliable alternative, and what residual risk does it leave?
Verify by execution:
- snapshot creation, caller appends, then sealing;
- visibility of committed data;
- active and aborted caller transactions;
- temporary objects and catalogue isolation;
- connection ownership and cleanup;
- `ledgr_db_init()` and the ownership handover when a connection is
  returned to the caller;
- settings changed between statements.

Return a verdict with evidence, and the behavioural rules a cut would have
to state.
