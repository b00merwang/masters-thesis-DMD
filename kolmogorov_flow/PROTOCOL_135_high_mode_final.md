# Code 135 protocol: high-mode model on all training data, tested once on sealed run 16

DRAFT, awaiting Brandon's approval. Not run. Code is written, dry-run on runs 6-7 and frozen (commit hash recorded
here) before the real run, as in PROTOCOL_129.

Goal (Brandon): capture the small-scale nonlinear dynamics with many POD modes (1000+), then forecast them
accurately. So dynamics capture is scored first, accuracy second, cost third.

## Data (fixed now)

- Training: runs 1, 2, 10, 11, 12, 13, 14, 15 (first 250 saves of each discarded; last 1000 saves of run 2 kept out
  as in Code 71 for the basis only). About 4x the Code 129 training data.
- Hold-out (all choices below): runs 8+9 (already read by Codes 129 and 133).
- **Sealed test: run 16**, read once, by the frozen code, after every choice is fixed.
- Basis: the rank-1000 basis of Code 133 (first 200 modes = the rank-200 basis), not rebuilt.

## Model

Random-feature EDMD with energy-weighted inputs, as Code 129, on the basis chosen by Code 133's Decision 1 (rank 1000
if adopted; otherwise rank 1000 still fitted, as the dynamics-capture model, and reported beside rank 200).
Choices made on the hold-out only (Q20, runs 8+9, origins every 20 saves), at most 3 settings each:
1. Input weighting: energy-weighted (Code 129) vs scale-aware (each POD shell rescaled to equal energy, so small
   scales are not drowned by the large eddies).
2. Number of features N: 10000, 15000, 20000 (largest that fits in 30 GB with r = 1000).
3. Ridge: 3 settings around Code 129's value.
4. Forecast rule: K^h, clipped reprojection, relaxed beta = 0.1.
Five seeds; the forecast is the seed mean.

## Scores on run 16 (in this order)

1. **Dynamics capture (description):** free-run energy ratio by scale (modes 1-200 and 201-1000, second half of a
   2000-step free run, divided by training means), as PROTOCOL_133 amendment 1; small-scale skill vs climatology at
   h = 1, 2, 5, 10, 20, 40 saves and the time it stays above 0.1.
2. **Accuracy (decision):** per-origin Q20 and Q40 (full field, truncation charged), block bootstrap as Code 129.
   The high-mode model "wins" if its Q20 is lower than the Code 129 rank-200 final model (frozen, refitted on the same
   training runs) by more than 1% with the 95% interval below 0. Persistence and climatology reported as floors.
3. **Cost:** fit time and per-forecast time per seed, memory, as Code 130.

Not allowed: any change after run 16 is read, any second look at run 16, any tuning on run 16.
