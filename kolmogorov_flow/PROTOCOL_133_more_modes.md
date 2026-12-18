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
