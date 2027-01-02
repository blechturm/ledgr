# Maintainer decisions, 2027-01-02

Continues [January 1](maintainer_decisions_2027-01-01.md).

# Sixty-eighth message to the release lead: LDG-3463 accepted, window for the private walk-forward (2027-01-02, about 00:41)

Asked:

> Do you (1) accept the LDG-3463 transition record with its 25 identity changes, so that I
> mark it accepted, merge its branch into the integration branch, push that, and close
> LDG-3463 and Cut 71; and (2) authorize one exclusive window of up to 40 minutes for a
> single run of the private walk-forward measurement, starting as soon as you answer and the
> final checks pass?

The maintainer answered: "yes".

**What was put to the maintainer before.** LDG-3463: independent Type 1 review `PASS`
([record](ldg3463_review.md)), the six groups of identity changes with their causes, the
three minor points, and that the final two-clone certification and G9 stay separate.
Window: estimate 16 minutes, the row is stopped after 32, one attempt, no automatic retry,
host checks and restoration as in windows A and B.

**What this does not cover.** A second attempt, any other measurement, the four memory
items, the freeze, and any later identity movement.

# Sixty-ninth message to the release lead: worker memory window approved in advance (2027-01-02, about 01:32)

Asked:

> Do you approve one exclusive window of up to 90 minutes this morning for a single run of
> the worker memory measurement, starting once those conditions are met, and dropping the
> earlier sampling check and its compatibility record?

The maintainer answered: "yes".

**The conditions as put to the maintainer.** The window starts only after the result
comparisons have finished, the tool has passed its independent review and a real trial, and
the release lead has checked both. One attempt, no retry.

**Effect.** Worker and parent memory on the synthetic and the Sharadar grid (M3) is measured
in its own window, the accepted fallback of campaign revision 4 (Q14). `sampler_neutrality`
and the 16-slot compatibility record (Q3) are no longer owed for v0.3.0: the timed grids ran
unsampled on 2027-01-01.

**What this does not cover.** A second attempt, a window later than this morning, H1, the
freeze. Still open with the maintainer: freezing without waiting for the memory
measurements, closing the reconstruction item as done, and the `ledgr_dsr()` message.

# Seventieth message to the release lead: comparison tool, NEWS, memory window, freeze order (2027-01-02, before 11:17)

> All four points approved.
>
> **1. Walk-forward comparison**
>
> Authorize the bounded correction to the comparison tool, followed by one focused independent review and one new comparison run.
>
> Preserve the original comparison record, all substantive economic checks and the existing attribution requirements. Any remaining unexplained difference returns to me.
>
> **2. NEWS**
>
> Have a short Codex session draft the NEWS text under the existing instructions in update 131. WS12 may subsequently review it through its normal documentation responsibilities. Do not delay the freeze waiting for WS12 to wake.
>
> **3. Worker memory measurement**
>
> Authorize one exclusive window of up to 90 minutes between 13:00 and midnight CET today, January 2.
>
> I approve the described measurement-file amendment and accept the documented residual limitation concerning worker identification.
>
> Proceed once the existing prerequisites, final dry run and coordinator checks are satisfied. Start at the earliest feasible time and notify me before the exclusive period begins.
>
> One attempt, no automatic retry. Preserve all host controls, restoration requirements, evidence requirements and private-data restrictions.
>
> **4. Product freeze**
>
> I approve separating the product freeze from completion of the worker memory and H1 measurements.
>
> Both measurements remain mandatory before publication, against the applicable frozen product. Neither is waived. Any result requiring a product correction returns to me for disposition, including reopening the freeze and repeating affected qualification where necessary.
>
> Bring me the product freeze request as soon as the remaining freeze prerequisites are satisfied. This is approval of the sequencing only. The freeze itself remains subject to my separate acceptance.
>
> Continue independent release preparation wherever dependencies and host availability permit.
>
> All other qualification requirements, governance, agent responsibilities and resource budgets remain unchanged.

**What was described to the maintainer.** The tool refused the two walk-forward tables
because it expected one candidate key across all folds; both builds make the key per fold.
The measurement file is `measure_private/common.R`: grid launch records now carry process ID
and creation time. The limitation: an unrelated R process that replaces a missing worker for
a whole cell would be counted as that worker; the job peak stays right.

**What this does not cover.** The freeze, the H1 worker change (`run_id` left out of two
digests), any H1 window, deletion of leftover store copies, closing the reconstruction item,
and the `ledgr_dsr()` message.
