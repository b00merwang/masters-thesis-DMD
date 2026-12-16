# Code 117 protocol: more POD modes (rank 200 vs 300 vs 400) for random-feature EDMD

Written and committed before `kolmogorov_flow_117_pod_rank.m` is run. Suggested by the advisor: keep more POD
modes so the model resolves more of the small scales.

What more modes can change, stated in advance:
1. **Truncation floor.** The rank-200 basis misses about 6% of the field at every step. Because the score adds
   errors in quadrature, removing truncation entirely could lower Q_20 of random features by only about 1%.
2. **Closure.** Small scales left out of the model still act on the large ones. A model that sees them might
   forecast the first 200 modes better. This is measured separately (E200 below).

## Bases and data

- Fourier/POD bases of rank 200, 300 and 400, built exactly as Code 71 (covariance per z-wavenumber from run 1
  and run 2 without its last 1000 saves; the same rank allocation by energy). All three from one new
  covariance, so they are nested within each block. Checks: the rank-200 block counts equal Code 71's; every
  rank-200 block count is <= the rank-300/400 counts (nesting); the new rank-200 projection of run 3 matches the
  stored Code 71 one up to the sign of each mode (|correlation| > 0.999999 per coordinate).
- Runs 1-4 projected on each basis; standardization per rank: mean and standard deviation over runs 1-2
  (Code 77 formula).

## Model (no network is trained)

Random-feature EDMD, Code 110 setting at every rank: fourier features, N = 5000, scale 0.25 (W scaled by
1/sqrt(r)), ridge 1e-6 of the mean Gram diagonal, seeds 1-5, ensemble mean, one-step pairs.

## Scores

- **Q_h** (primary): the standard pooled field error over h = 1..20, including the truncation of that rank.
- **E200_h**: error in the first 200 POD coordinates only (the rank-200 subspace, common to all three bases),
  sqrt(sum ||P200(x_hat - x)||^2 / sum ||field||^2): isolates the closure effect from the floor.
- **Floor_h**: Q_h of a perfect forecast of the kept modes (truncation only).

## Selection (runs 1-2 only)

Fit each rank on runs 1-2 without the last 1000 saves of run 2 (seeds 1-2); score Q_20 on that hold-out
(origins every 20 saves). Choose the rank with the lowest hold-out Q_20; ties within 1% go to the smaller rank.

## Test and decision (runs 3 and 4)

Final fits on all of runs 1-2 (seeds 1-5). Gain of the chosen rank over rank 200 on per-origin 20-step errors
(same per-origin definition as Codes 114-115), 95% block bootstrap (blocks of 5, 10,000 resamples, rng(1)).
- "more POD modes help": better by more than 1% with the interval below 0 on both runs;
- "more POD modes hurt": worse by more than 1% with the interval above 0 on both runs;
- otherwise "tie". If the hold-out chooses rank 200: "no gain on the hold-out"; all ranks still reported.
- Control: rank 200 must reproduce Code 115's random-feature score (0.4145 / 0.4741) within 1%.

## Not done

EDMD with NN and the snapshot NN are not retrained at higher rank (about 8 h and 1-2 h per rank); random-feature
settings are not retuned per rank. Recorded as limitations.
