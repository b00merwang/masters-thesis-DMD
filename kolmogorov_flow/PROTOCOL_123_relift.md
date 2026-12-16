# Code 123 protocol: re-lifting at every step vs applying K^h

Written and committed before `kolmogorov_flow_123_relift.m` is run. Code 121 found, unplanned, that advancing the
state one step at a time and re-applying the dictionary, u_{k+1} = [K psi(u_k)]_{1:r}, lowered Q20 by 5-9%
compared with the thesis form [K^h psi(u_0)]_{1:r}. This code tests that finding as a pre-registered question.

## Models (no training, nothing tuned)

- **Random-feature EDMD, rank 200, energy-weighted inputs** (Code 119 model, seeds 1-5): K^h (D) vs re-lifted (R).
- **EDMD with NN** (the five saved Code 98 networks and their K): K^h (D) vs re-lifted (R), where re-lifting
  passes the predicted state through the network again at every step.
Both forms use the same fitted K; only the forecast rule differs. Ensemble mean over the five seeds of the state.

## Scores and decision

Standard Q_h (pooled h = 1..20, with truncation), runs 3, 4, 6 and 7 (origins every 20 saves from save 51).
Per model, per-origin 20-step errors of R vs D, 95% block bootstrap (blocks of 5, 10,000 resamples, rng(1)):
- on runs 3 and 4: "re-lifting helps" if better by more than 1% with the interval below 0 on both runs; "hurts" if
  worse by more than 1% with the interval above 0 on both; otherwise "tie";
- fresh runs 6+7 pooled: "confirmed" if the interval lies entirely below 0.
Controls: D must reproduce Code 119 (0.3878 / 0.4494) and Code 98/115 (0.4250 / 0.4866).
Run 4 has been scored many times before; runs 6-7 are the clean check.

## Outcome (recorded after the run, 2026-12-16)

Ran on the Mac in 17 minutes. Controls reproduce Code 119 (0.3878 / 0.4494) and Code 98 (0.4250 / 0.4866) exactly.

| Q20 | Run 3 | Run 4 | Run 6 | Run 7 |
|---|---|---|---|---|
| Random features 200B, K^h | 0.3878 | 0.4494 | 0.3515 | 0.4400 |
| **Random features 200B, re-lifted** | **0.3634** | **0.4268** | **0.3189** | **0.4013** |
| EDMD with NN, K^h | 0.4250 | 0.4866 | 0.3926 | 0.4848 |
| EDMD with NN, re-lifted | 0.4528 | 0.5149 | 0.4188 | 0.5135 |

**Decisions (pre-registered rule):**
- Random features: **"re-lifting helps"**: run 3 -6.5% [-7.7, -5.5], run 4 -6.5% [-8.0, -5.3]; runs 6+7 pooled
  -9.7% [-12.2, -7.5] -> **confirmed**.
- EDMD with NN: **"re-lifting hurts"**: run 3 +6.7% [+6.0, +7.4], run 4 +6.0% [+5.3, +6.6]; runs 6+7 +6.8%
  [+5.4, +8.4] (not confirmed as a gain; the harm repeats on the fresh runs).

Reading: the random features are a fixed function of the state, so re-applying them to the forecast state keeps the
lifted vector consistent with the state; K^h lets the 5,000 feature coordinates drift away from cos(W x + b). The
learned dictionary was trained with the 20-step loss for the K^h rollout (KDL_oo), so it is tuned to that rule and
re-lifting it moves the forecast off what it learned. New best deterministic model: random-feature EDMD, rank 200,
energy-weighted inputs, re-lifted: 0.363 / 0.427 / 0.319 / 0.401, 10-17% below the thesis model of Table kol-main
(0.415 / 0.474 / 0.381 / 0.486). Run 4 has now been scored sixteen times; runs 6-7 are the clean check.

Erratum: the Q_1 column of run*_table.csv is invalid (for h = 1, squeeze gives a column and the truncation term a
row, so MATLAB sums an origins-by-origins matrix). Q_5, Q_10, Q_20, the per-origin errors and the decisions use
full H-by-origins arrays and are unaffected. Not fixed in the script, which has already run.
