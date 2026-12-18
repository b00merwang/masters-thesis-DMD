# Code 136 protocol: a 1,000-mode model built in two scales, with a stochastic small-scale closure

DRAFT, awaiting Brandon's approval. Not run. Written after Code 133 (rank 1000 in one model: large scales worse, small
scales forecastable for about 2 saves, small-scale energy dies out in a free run) and before Code 135's result.

Goal (Brandon): keep 1,000 POD modes; capture the small-scale dynamics, then forecast them.

## New sealed test run (generated now)

Run 17: Code 62 save at step 230000 (unused; neighbours used at 210000 and 240000), same binary as runs 12-16 on the
Windows PC, same input files, 5,251 saves, first 250 discarded. Started 2026-12-18 14:30. **Sealed** until the code
below is frozen and dry-run: only its save count and file sizes are looked at.

## Data

Training: runs 1, 2, 10-15 (as Code 135). Hold-out for every choice: runs 8+9. Test: run 17, read once.
Basis: the rank-1000 basis of Codes 133/135 (first 200 modes = Code 71's rank-200 basis).

## Model (new): two scales

u = modes 1-200 (large), s = modes 201-1000 (small), both standardized by training statistics.
1. **Large scales:** the Code 129 rank-200 final model (energy-weighted random-feature EDMD, N = 10000, ridge 1e-6,
   relaxed beta = 0.1, 5 seeds), refitted on the 8 training runs. Unchanged by the small scales.
2. **Small scales, deterministic part:** a ridge regression
   s_{k+1} = A_1 s_k + ... + A_d s_{k-d+1} + C phi(u_k) + c,
   with phi(u) = sqrt(2/N_s) cos(W u + b) random features of the large state (N_s = 2000, seed 1). During a forecast
   u_k is the large-scale forecast and s_k the small-scale forecast.
3. **Small scales, stochastic closure:** the training residuals of step 2 give a covariance Sigma (800 x 800). Each
   ensemble member adds xi_k ~ N(0, Sigma) to its small-scale step. 20 members, used for the model's own dynamics and
   the spread. The point forecast is the noise-free forecast (the exact ensemble mean for this linear small-scale step;
   a 20-member average would only add sampling noise).

Choices on the hold-out (Q5 of the small scales, i.e. small-scale error over h = 1..5 saves, runs 8+9), one at a time:
delays d in {1, 2, 3}; then ridge on the small-scale regression in {1e-6, 1e-4, 1e-2} (times mean diagonal).

## Baselines (all refitted on the same 8 runs)

Rank 200 final (large-scale part alone); rank 1000 in one model (Code 129 settings, as Code 133); 200 + slaved small
scales (Code 133 model 3); persistence; climatology.

## Decisions on run 17 (two-scale model)

1. **Dynamics capture**, passes if both hold:
   (a) small-scale skill at h = 2 saves (the predictable window found in Code 133 on runs 8+9) above 0 against both
   climatology and persistence, each with the 95% block-bootstrap interval above 0;
   (b) in a free run of one stochastic member (2000 steps from training state run 1 save 1001, second half), the
   small-scale energy divided by the training mean is between 0.8 and 1.2, **and** the mean lag-1 and lag-5
   autocorrelation of the small-scale coordinates are each within 0.1 of the training values. The energy match is
   helped by the noise by construction; the autocorrelations test that the timing of the small-scale dynamics is
   right, not only their size.
2. **Accuracy (non-inferiority):** full-field Q20 of the point forecast not worse than rank 200's by more than 1%
   (upper end of the 95% interval below +1%). Reported also: Q5, Q40 against rank 200 and rank 1000 in one model.
3. **Cost:** fit time, forecast time for the 20-member ensemble, memory.

Descriptions: small-scale skill at h = 1, 2, 5, 10, 20, 40; spread/skill ratio of the small scales; large-scale error
(identical to rank 200 by construction, checked); energy ratios by scale for every model.

Limitations: one test run (about 245 autocorrelated origins); runs 8+9 are used for choices a third time (Codes 129,
133, 135), so only two small settings are chosen there; run 17 was simulated entirely on the PC, the training runs
mostly on the Mac (same sources, statistically the same system).

Dry run first (runs 6-7 stand in for run 17, tiny settings), then frozen commit recorded here, then the real run, one
job at a time (after Code 135 and run 17 finish).

Not allowed: any change after run 17 is read, a second look, any tuning on run 17.
