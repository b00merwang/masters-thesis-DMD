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

## Outcome (recorded after the run, 2026-12-16)

Scoring finished in 36 minutes; the run then stopped at the figure (a vorticity helper missing from the script), so
long_120_results.mat was not saved. The numbers below are from the log; the figure is made by
kolmogorov_flow_120b_figure.m (same bases, fits and start, no scoring). The rank-200 control reproduces Code 119
exactly (0.3878 / 0.4494).

Training energy captured: rank 200 0.9960 (field missed, rms 6.4%), rank 1000 0.9997 (1.6%), rank 2000 0.9999 (0.8%).

| Runs 3 / 4 | Q_1 | Q_5 | Q_20 | Floor_20 |
|---|---|---|---|---|
| Rank 200, energy-weighted | 0.088 / 0.100 | 0.193 / 0.226 | **0.3878 / 0.4494** | 0.063 / 0.067 |
| Rank 1000, energy-weighted | 0.083 / 0.096 | 0.210 / 0.241 | 0.3994 / 0.4562 | 0.016 / 0.017 |
| Rank 2000, energy-weighted | 0.091 / 0.104 | 0.221 / 0.251 | 0.4073 / 0.4628 | 0.008 / 0.008 |

**Decisions (pre-registered rule): rank 1000 "more modes hurt"** (+3.1% [+2.5, +3.7], +1.9% [+1.3, +2.8]);
**rank 2000 "more modes hurt"** (+5.2% [+4.4, +6.0], +3.5% [+2.7, +4.6]).

Reading: the truncation floor falls almost to zero, and rank 1000 is better at one step, but from one time unit on
both larger ranks forecast worse; the very small scales cannot be forecast and their errors add up. Rank 200 with
energy-weighted inputs stays the best model.

Figure (Code 120b, vorticity_many_modes.png): on 2000 modes the actual flow keeps its thin filaments (error 0.01).
The rank-2000 and rank-1000 forecasts show those filaments at one step, keep some of them at one time unit, and
from two time units on smooth into the same large-vortex pattern as rank 200, with slightly larger errors at four
time units (0.50 / 0.48 vs 0.47 at this start).
