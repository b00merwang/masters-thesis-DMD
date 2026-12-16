# Code 124 protocol: calibrating the stochastic ensemble

Written and committed before `kolmogorov_flow_124_stochastic_calibration.m` is run. Code 121's residual-noise
ensemble beat the deterministic forecast by 26-29% in energy score but was under-dispersed (spread/skill
0.62-0.73). This code tries larger and time-correlated noise.

## Model and candidates (no training)

Base as Code 121: random-feature EDMD, rank 200, energy-weighted inputs, seeds 1-5, re-lifted at every step,
20 members (member m uses seed 1 + mod(m-1, 5)), noise drawn from that seed's one-step training residuals.
Candidates:
- **iid x1** (Code 121 model), **iid x1.5**, **iid x2**: independent residual columns, scaled by 1, 1.5, 2;
- **block x1**, **block x1.5**: a consecutive run of residuals (random start, kept inside one training run), so the
  noise has the time correlation of the real model errors, scaled by 1 and 1.5.

## Selection (runs 1-2 only)

Fits and residual pools on runs 1-2 without the last 1000 saves of run 2; score the energy score at h = 20 on that
hold-out (origins every 20 saves). Lowest wins; ties within 1% go to the earlier candidate in the list above.

## Test and decision (runs 3 and 4; fresh runs 6-7)

Final fits on all of runs 1-2. Chosen candidate vs iid x1: per-origin energy score at h = 20, 95% block bootstrap
(blocks of 5, 10,000 resamples, rng(1)):
- "calibration helps": lower by more than 1% with the interval below 0 on both runs; "hurts": higher by more than
  1% with the interval above 0 on both; otherwise "tie"; if iid x1 is chosen, "no change chosen".
- Runs 6+7 pooled: "confirmed" if the interval lies entirely below 0.
Reported for both: spread/skill at h = 20 (1 = calibrated), ensemble-mean Q_20, distance from the mean state
(truth = 1).
