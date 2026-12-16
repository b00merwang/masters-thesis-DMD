# Code 120 protocol: many more POD modes (rank 1000 and 2000), energy-weighted random features

Written and committed before `kolmogorov_flow_120_many_modes.m` is run. Requested after the v3 vorticity plots,
which showed that even a perfect forecast on 200 POD modes loses the thin filaments of the flow.

## Bases and model

- Fourier/POD bases of rank 1000 and 2000, built exactly as Codes 71/117 (covariance per z-wavenumber from run 1
  and run 2 without its last 1000 saves; rank allocation by energy). The captured-energy curve is reported.
- Random-feature EDMD with energy-weighted inputs (the Code 119 model): fourier, N = 5000, scale 0.25 (W scaled by
  1/sqrt(r)), ridge 1e-6, seeds 1-5, fits on all of runs 1-2. Reference: rank 200 energy-weighted (200B,
  0.3878 / 0.4494 on runs 3 / 4; reproduced in this code).

## Scores and decision (runs 3 and 4)

Standard Q_h (pooled h = 1..20, with truncation) and Floor_h; per-origin 20-step errors vs 200B, 95% block
bootstrap (blocks of 5, 10,000 resamples, rng(1)). For each rank: "more modes help" if better by more than 1% with
the interval below 0 on both runs; "hurt" if worse by more than 1% with the interval above 0 on both; else "tie".
No hold-out selection (both ranks are reported; nothing is chosen).

## Figure

Vorticity grid at the Code 112 start (run 3, t = 402) and horizons 1, 5, 10, 20, 40 steps: actual flow; the actual
flow on 2000 modes (perfect forecast); the rank-2000, rank-1000 and rank-200 energy-weighted forecasts.

## Not done

No retuning per rank, no networks retrained.
