# Code 133 protocol: more POD modes without losing forecast accuracy

Written and committed before the run; queued behind Codes 129, 131, 132. Brandon wants the forecast to carry the
subtle small-scale structure (more POD modes) while staying accurate.

## Models (all at the doubled training data, runs 1, 2, 10, 11; Code 129's ridge and forecast rule; N = 10000,
energy-weighted inputs, 5 seeds)

1. **Rank 200** (Code 129 final model, re-fitted here).
2. **Rank 1000**: the same model on a rank-1000 basis (built as Code 120 from runs 1-2 without the hold-out; its
   first 200 modes are exactly the rank-200 basis).
3. **Rank 200 + slaved small scales (new)**: the rank-200 forecast is kept unchanged for the large scales; the
   coordinates of modes 201-1000 are predicted from the forecast large-scale state through a ridge map on the same
   lifted vector [u; cos(W u + b)] (an approximate-inertial-manifold closure: small scales as a learned function of
   large scales), fitted on the training data.

## Scores and decisions

Test: runs 8+9 pooled (read once before by Code 129) and runs 3+4 (development); origins every 20 saves; H = 40.
Per-origin Q5, Q20, Q40 against the full field (truncation charged), block bootstrap as Code 129.
- Decision 1: rank 1000 adopted if its Q20 is lower than rank 200's by more than 1% with the interval below 0 on
  runs 8+9.
- Decision 2: the slaved small scales "help" if model 3's Q20 is lower than rank 200's by more than 1% with the
  interval below 0 on runs 8+9.
- Description: skill of rank 1000 on modes 201-1000 against climatology and persistence at h = 1, 2, 5, 10, 20, 40
  saves, and how long it stays above 0.1 (how long the subtle changes are predictable).

## Amendment 1 (2026-12-17, before the run): dynamics capture first

Brandon's priority: capture the dynamics with more modes first, then worry about forecast accuracy. Added, as
description (no decision): for models 2 and 3, a free run of 2000 steps (400 time units) of seed 1 from training state
run 1 save 1001, with the mean energy of the large scales (modes 1-200) and of the small scales (modes 201-1000) over
its second half, divided by the training means. A ratio near 1 means the model keeps the right amount of energy at
each scale; near 0 means the small scales die out. Together with the small-scale skill curve this says whether the
extra modes carry real dynamics or only noise. Codes 131 and 132 were dropped from the queue at Brandon's request.

## Amendment 2 (2026-12-17, before the run): scale-by-scale scores

Brandon's point: the full-field error is dominated by the energetic large eddies, so it can rate a model well while it
misses the small-scale dynamics. Added, as description: for models 2 and 3, the skill on modes 201-1000 against
climatology and the relative error on modes 1-200, each at h = 1, 2, 5, 10, 20, 40 saves (runs 8+9). Model 3's small
scales are a function of its large scales by construction, so its small-scale skill measures how much of the
small-scale state the large scales determine; model 2's measures how much of the small-scale dynamics it forecasts.

## Amendment 3 (2026-12-18): crash fix, rerun queued after the Code 134 simulations

The first run (03:03-03:08) crashed in a consistency check after projecting the data and before any fit or score:
the load of the Code 71 basis file omitted the field `Bs`. Fixed by loading it; nothing else changed. Because the
Code 134 simulations started at 03:08 (one job at a time), the rerun is queued to start when they finish.
Update (2026-12-18 10:15): the rerun runs on the Windows PC (same script, `userpath` = Documents\MATLAB there), queued
by `queue_133.ps1` to start when the runs 12-16 solvers exit; log in `log_133_win.txt`.

## Amendment 4 (2026-12-18, before the rerun): platform fix for the basis

The Code 135 dry run on the Windows PC showed that the rebuilt rank-200 basis no longer reproduces Code 71's
coordinates: the eigenvectors come out with different signs/phases on a different platform (same subspaces). Code 133
has the same consistency check and would have stopped there. Fix (both scripts): within each wavenumber block the first
modes are Code 71's stored rank-200 vectors and the remaining modes are the rebuilt eigenvectors orthogonalized to them.
This makes "first 200 modes = the rank-200 basis" exact on any machine. No data beyond runs 1-2 was read.
Update (2026-12-18 10:47): the queue started Code 133 at 10:34 (it saw no solver running after the interruption in
PROTOCOL_134 amendment 2) with the script from before amendment 4; it was stopped by hand during data projection, before
any fit or score, because it would have failed the rank-200 check. Requeued (`queue_133_135.ps1`) behind runs 12-15.

## Outcome (rerun on the Windows PC, 2026-12-18 12:35-13:18, 2548 s)

**Decision 1: rank 200 stays.** Rank 1000 is worse on the full field: Q20 0.3698 vs 0.3529 (+4.9% [+4.5, +5.3] on runs
8+9; +4.1% [+3.7, +4.6] on runs 3+4); Q5 +10.0%, Q40 +2.6%. Its large scales are also worse (relative error on modes
1-200 at h = 5 saves 0.258 vs 0.234): fitting 800 extra coordinates costs accuracy on the energetic ones.

**Decision 2: the slaved small scales do not help** (Q20 -0.0%, Q5 -0.4%). Small-scale skill of the slaved closure is
at most 0.07: the large scales determine little of the small-scale state.

Small scales (modes 201-1000), rank 1000, runs 8+9: skill against climatology 0.672, 0.286, -0.006, 0.000, 0.005, 0.002
at h = 1, 2, 5, 10, 20, 40 saves, so above 0.1 for 2 saves (0.4 time units, about 1/8 of a Lyapunov time). Skill
against persistence 0.09-0.49 (the forecast relaxes to the mean, which beats persistence later).

Dynamics capture (free run, seed 1): large-scale energy ratio 0.992 (200 + slaved) and 0.949 (rank 1000); small-scale
energy ratio 0.034 and 0.012. In the model's own dynamics the small scales die out almost completely.

Reading: with this model and data the extra modes are forecast for about 0.4 time units and are not sustained as
dynamics. Code 135 (more data, scale-aware weighting, more features) tests whether that changes; its frozen dynamics
criteria (small-scale skill at h = 5 above 0, small-scale energy ratio 0.8-1.2) are demanding given these numbers.
