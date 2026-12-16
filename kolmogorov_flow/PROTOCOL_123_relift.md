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
