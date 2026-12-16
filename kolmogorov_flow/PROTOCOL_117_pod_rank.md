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

## Outcome (recorded after the run, 2026-12-16)

Ran on the Mac in 30 minutes. Checks passed: rank-200 allocation equals Code 71's; bases nested (9 / 11 / 13
wavenumber blocks for ranks 200 / 300 / 400); new rank-200 projection of run 3 equals Code 71's (|correlation| 1
for every coordinate); rank-200 control reproduces Code 115 exactly (0.4145 / 0.4741).

Hold-out Q20: rank 200 0.3830, rank 300 0.3907, rank 400 0.3965 -> **rank 200 chosen**.

| Run 3 / run 4 | Q_1 | Q_20 | E200_20 (first 200 modes) | Floor_20 (truncation) |
|---|---|---|---|---|
| Rank 200 | 0.106 / 0.121 | **0.4145 / 0.4741** | 0.410 / 0.469 | 0.063 / 0.067 |
| Rank 300 | 0.104 / 0.118 | 0.4253 / 0.4826 | 0.421 / 0.478 | 0.045 / 0.048 |
| Rank 400 | 0.103 / 0.117 | 0.4315 / 0.4888 | 0.427 / 0.484 | 0.036 / 0.038 |
| Persistence | 0.105 / 0.116 | 0.5106 / 0.5712 | | |

Per-origin 20-step gain over rank 200: rank 300 +2.7% [+2.2, +3.1] (run 3), +1.9% [+1.4, +2.4] (run 4);
rank 400 +4.2% [+3.5, +4.8], +3.3% [+2.7, +4.0] (positive = worse).

**Decision (pre-registered rule): "no gain on the hold-out (rank 200 chosen)".** On the test runs more modes are
worse, by 2-4%.

Reading: more modes lower the truncation floor as expected (0.063 -> 0.036) and help at one step, but the error in
the first 200 modes grows (0.410 -> 0.427): the extra small-scale coordinates are harder to forecast and their
errors leak into the large scales through the shared dictionary, so there is no closure benefit for this model.
Caveats: random-feature scale and ridge were not retuned per rank; EDMD with NN and the snapshot NN were not
retrained at higher rank; run 4 has now been scored ten times.
