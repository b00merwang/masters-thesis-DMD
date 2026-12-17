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

## Outcome (recorded after the run, 2026-12-17)

Ran on the Mac in 79 minutes.

Hold-out (run 2, last 1000 saves), energy score / spread-skill: iid x1 126.0 / 0.71; iid x1.5 124.4 / 0.92;
iid x2 126.8 / 1.14; block x1 123.2 / 0.85; block x1.5 125.4 / 1.15. Lowest: block x1; iid x1.5 is within 1% and
earlier in the list, so **iid x1.5 chosen** (tie rule as pre-registered).

| Runs 3 / 4 / 6 / 7 | Energy score | Spread/skill | Ensemble-mean Q20 | Distance from mean (truth = 1) |
|---|---|---|---|---|
| iid x1 | 137.0 / 157.2 / 119.1 / 157.6 | 0.66 / 0.73 / 0.70 / 0.64 | 0.3642 / 0.4268 / 0.3183 / 0.4017 | 1.01 / 1.03 / 1.03 / 1.03 |
| **iid x1.5** | **134.1 / 153.7 / 116.6 / 152.9** | **0.86 / 0.88 / 0.95 / 0.82** | 0.3655 / 0.4273 / 0.3190 / 0.4020 | 1.03 / 1.05 / 1.06 / 1.06 |

**Decision (pre-registered): "calibration helps (iid x1.5)"**: energy score -2.1% [-2.5, -1.7] (run 3), -2.2%
[-2.6, -1.8] (run 4); runs 6+7 pooled -2.4% [-3.0, -1.4] -> **confirmed**.

Reading: scaling the residual noise by 1.5 brings spread/skill from 0.64-0.73 to 0.82-0.95 (close to calibrated) and
improves the energy score by about 2%. The ensemble-mean state is unchanged (Q20 within 0.2%): noise improves the
probabilistic forecast, not the accuracy of the forecast state. Time-correlated (block) noise is no better than
i.i.d. noise once the scale is chosen.
