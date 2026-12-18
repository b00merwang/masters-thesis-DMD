# Code 135 protocol: high-mode model on all training data, tested once on sealed run 16

Status: **APPROVED** by Brandon (2026-12-18 10:14). Code: `kolmogorov_flow_135_high_mode_final.m`. Dry run first
(C135_DRY=1: N = 300/450/600, 2 seeds, 600 saves per training run, runs 6-7 stand in for run 16, into `long_135_dry`;
only to catch crashes, its numbers are not results). The real run starts only if the dry run finishes, queued after
Code 133. Frozen commit recorded below before the real run.

Goal (Brandon): capture the small-scale nonlinear dynamics with many POD modes (1000+), then forecast them
accurately. So dynamics capture is decided first, accuracy second, cost third.

## Data (fixed now)

- Training: runs 1, 2, 10, 11, 12, 13, 14, 15 (first 250 saves of each discarded). About 4x the Code 129 data.
- Hold-out (all choices below): runs 8+9 (already read by Codes 129 and 133).
- **Sealed test: run 16**, read once, by the frozen code, after every choice is fixed.
- Basis: the rank-1000 basis built as in Code 133 (runs 1-2 without the hold-out; first 200 modes = the rank-200
  basis). Deterministic, so rebuilt identically.

## Models

1. **High-mode model (rank 1000, tuned).** Random-feature EDMD, 5 seeds, forecast = seed mean. Always rank 1000.
2. **Rank 1000, untuned:** Code 129's settings (energy-weighted inputs, N = 10000, ridge 1e-6, relaxed beta = 0.1).
   Separates the gain from more modes from the gain from tuning.
3. **Rank 200 final model (Code 129 settings),** refitted on the same 8 training runs.
4. Persistence and climatology (floors).

## Choices for model 1 (hold-out Q20, runs 8+9, origins every 20 saves)

Chosen one at a time in this fixed order, each step keeping the winners of the earlier steps (12 fits in total, no
grid):
1. Input weighting: energy-weighted (Code 129) vs scale-aware (the coordinates of each x-wavenumber block of the
   rank-1000 basis rescaled to equal total energy, relative weights kept within a block).
2. Number of features N: 10000, 15000, 20000.
3. Ridge: 1e-7, 1e-6, 1e-5.
4. Forecast rule: K^h, clipped reprojection, relaxed beta = 0.1.

## Decisions on run 16 (model 1 vs model 3)

1. **Dynamics capture.** Passes if both hold:
   (a) small-scale skill (modes 201-1000) against climatology at h = 5 saves is above 0, 95% block-bootstrap interval
   above 0 (run 16);
   (b) free-run energy ratio of the small scales (modes 201-1000, second half of a 2000-step free run of seed 1 from
   training state run 1 save 1001, divided by the training mean) is between 0.8 and 1.2. This check starts from a
   training state and does not use run 16.
2. **Accuracy.** Model 1 wins if its per-origin Q20 (full field, truncation charged) is lower than model 3's by more
   than 1% with the 95% interval below 0 (block bootstrap as Code 129). Q40 reported likewise.
3. **Cost (description):** fit time, per-forecast time per seed and peak memory, as Code 130.

Descriptions: small-scale skill at h = 1, 2, 5, 10, 20, 40 and the time it stays above 0.1; large-scale error at the
same h; free-run energy ratio of the large scales; all for models 1-3.

Limitation: one test run (about 245 origins, autocorrelated) gives wider intervals than runs 8+9 did.

Not allowed: any change after run 16 is read, any second look at run 16, any tuning on run 16.

## Amendment 1 (2026-12-18, before the real run): dry run caught a platform issue

The first dry run stopped at the check that the rank-200 coordinates equal Code 71's: eigenvector signs/phases differ
on the Windows PC. Fixed as PROTOCOL_133 amendment 4 (first modes of each block = Code 71's stored vectors, the rest
orthogonalized to them). Dry run repeated.
Second dry run passed (10:36-10:41, `long_135_dry`; numbers not results). **Frozen code: commit ad20f74.** The real run
is queued in `queue_133_135.ps1` to start when Code 133 exits.
