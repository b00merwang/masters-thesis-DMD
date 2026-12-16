# Code 121 protocol: stochastic random-feature EDMD (residual-noise ensembles)

Written and committed before `kolmogorov_flow_121_stochastic_edmd.m` is run. A first test of a probabilistic
version of the best model, after the vorticity plots showed that every least-squares forecast smooths into the
mean state. Idea from data-driven stochastic closures (Chorin & Lu 2015; stochastic Koopman operators, Wanner &
Mezic 2022): keep the fitted dynamics and model what they miss as random forcing drawn from their own errors.

## Models (no network is trained; nothing is tuned)

Base: random-feature EDMD at rank 200 with energy-weighted inputs (the Code 119 model, 200B), seeds 1-5, fits on
all of runs 1-2. With u the standardized POD state and psi(u) = [u; g(u)]:
- **D (deterministic, thesis form)**: K^h psi(u_0), read the first 200 entries; ensemble mean over seeds.
  Must reproduce Code 119 (0.3878 / 0.4494).
- **R (deterministic, re-lifted)**: u_{k+1} = [K psi(u_k)]_{1:200}, re-lifting psi at every step; mean over seeds.
  Control: separates the effect of re-lifting from the effect of noise.
- **S (stochastic, re-lifted)**: u_{k+1} = [K psi(u_k)]_{1:200} + e_k, with e_k drawn at random (independently at
  each step and for each member) from the one-step training residuals of the same seed,
  E_q = U_{k+1} - [K_q psi(U_k)]_{1:200} over all training pairs. 20 members (member m uses seed 1 + mod(m-1, 5)).

## Scores (runs 3 and 4; fresh runs 6-7 reported)

Origins every 20 saves from save 51, horizon 20 steps.
1. **Energy score** (probabilistic accuracy, lower is better), at h = 20, in POD coordinates, per origin:
   ES = mean_m ||x_m - y|| - (1/2) mean_{m,m'} ||x_m - x_m'||; for a single (deterministic) forecast ES = ||x - y||.
   Pooled over origins and divided by the mean ||y - xbar_train||.
2. **Ensemble-mean field error** Q_h (standard, with truncation) of S, compared with D.
3. **Spread-skill ratio** at h = 20: ensemble spread / error of the ensemble mean (1 = calibrated).
4. **Realism**: distance from the training mean, ||x - xbar_train||, at h = 20: members of S and forecast D, as a
   ratio to the truth's (1 = as far from the mean as the real flow).

## Pre-registered decision (runs 3 and 4)

Per-origin ES of S vs D, 95% block bootstrap (blocks of 5, 10,000 resamples, rng(1)):
- "stochastic ensemble is the better probabilistic forecast": ES lower by more than 1% with the interval below 0
  on both runs; "worse": higher by more than 1% with the interval above 0 on both; otherwise "tie".
The ensemble-mean Q_20 of S vs D, and runs 6-7 pooled, are reported as description.

## Figure

Vorticity at the Code 112 start (run 3, t = 402), steps 1, 5, 10, 20, 40: actual flow, three members of S, the
ensemble mean of S, and D.

## Not done

No tuning of the noise (residuals used as they are), no temporal correlation in the noise, no networks.

## Outcome (recorded after the run, 2026-12-16)

Ran on the Mac in 47 minutes. Control: D reproduces Code 119 exactly (0.3878 / 0.4494). One-step residual rms
(standardized coordinates) 0.26.

| Run (origins) | Q20 D | Q20 R (re-lifted) | Q20 S (ens. mean) | ES/|y| D | ES/|y| S | spread/skill | distance from mean (truth = 1): S members, D |
|---|---|---|---|---|---|---|---|
| 3 (235) | 0.3878 | 0.3634 | 0.3643 | 0.560 | 0.414 | 0.67 | 1.01, 0.82 |
| 4 (234) | 0.4494 | 0.4268 | 0.4270 | 0.646 | 0.479 | 0.73 | 1.03, 0.77 |
| 6 (26) | 0.3515 | 0.3189 | 0.3213 | 0.543 | 0.384 | 0.69 | 1.04, 0.83 |
| 7 (11) | 0.4400 | 0.4013 | 0.4030 | 0.668 | 0.475 | 0.62 | 1.03, 0.83 |

Energy score S vs D: run 3 -26.2% [-27.4, -25.0], run 4 -25.8% [-27.6, -24.2]; fresh runs 6+7 pooled -29.2%
[-32.2, -26.9]. **Decision (pre-registered): "stochastic ensemble is the better probabilistic forecast".**

Reading:
- The members stay as far from the mean state as the real flow (1.01-1.04), where the deterministic forecast
  collapses towards it (0.77-0.83); the figure shows members keeping distinct vortices and red patches out to
  8 time units, at the 200-mode resolution.
- The ensemble is under-dispersed (spread/skill 0.62-0.73): the residual noise is too small or too uncorrelated.
- **Unplanned finding (description only, needs its own pre-registered test):** re-lifting the state at every step
  (R) instead of applying K^h lowers Q20 by 5-9% on all four runs (e.g. 0.3878 -> 0.3634, 0.4494 -> 0.4268,
  0.3515 -> 0.3189, 0.4400 -> 0.4013); the stochastic ensemble mean adds nothing beyond R.
