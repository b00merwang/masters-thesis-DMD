# Code 116 protocol: stride ("jump") fits for the two EDMD models

Written and committed before `kolmogorov_flow_116_stride.m` is run. Suggested by the advisor: fit the
linear map on snapshot pairs that are s saves apart, (x_k, x_{k+s}), instead of consecutive pairs, so that
each pair carries more change and the fitted spectrum (eigenvalues, frequencies) is better conditioned.

## Models (no network is trained)

- **Random-feature EDMD**: Code 110 setting exactly (fourier features, N = 5000, scale 0.25, ridge 1e-6 of the
  mean Gram diagonal, seeds 1-5, ensemble mean). For stride s the ridge fit uses the pairs (u_k, u_{k+s}) inside
  each run segment: K_s = Psi'_s Psi_s^* (Psi_s Psi_s^* + lambda I)^{-1}.
- **EDMD with NN**: the five saved Code 98 networks unchanged; only K is refitted, K_s = Psi'_s Psi_s^dagger
  (pinv, as Code 98's final refit), on the stride-s pairs of runs 1-2.
- A forecast of h steps applies K_s h/s times. Strides: s in {1, 2, 4, 5} (all divide 20). Delta t = 0.2.

## Primary score

Field error at exactly h = 20 (4 time units), pooled over origins and including POD truncation:
E_20 = sqrt( sum_o (||x_hat - x||^2 + truncation_o) / sum_o ||x_field||^2 ), with origins every 20 saves from save
51, as in all earlier codes. (The cumulative standard_Q pools h = 1..20, which strides > 1 do not produce.)
Also reported where defined: h = 4, 5, 10.

## Selection (runs 1-2 only)

For each model, fit every stride on runs 1-2 without the last 1000 saves of run 2 (random features: seeds 1-2),
and score the 20-step resolved-state error relative to persistence on that hold-out (origins every 20 saves).
Choose the stride with the lowest ratio; ties within 1% go to the smaller stride.
Caveat recorded in advance: the Code 98 networks were trained on all of runs 1-2, hold-out included, so for
EDMD with NN the hold-out is not clean; all strides share the same networks, so the comparison between strides
is still like for like.

## Test and decision (runs 3 and 4; per model)

Final fits on all of runs 1-2 (random features: seeds 1-5). Gain of the chosen stride over s = 1 on E_20:
100 (mean e_chosen - mean e_1) / mean e_1 over per-origin relative errors, 95% block bootstrap (blocks of 5,
10,000 resamples, rng(1)).
- "stride s helps": better by more than 1% with the interval below 0 on both runs;
- "stride s hurts": worse by more than 1% with the interval above 0 on both runs;
- otherwise "tie". If the hold-out chooses s = 1, the verdict is "no stride chosen" and all strides are still
  reported on runs 3 and 4 as description only.
- Control: s = 1 must reproduce the earlier models (random features: Code 110/115 within 1%; EDMD with NN:
  Code 98 refit within 1e-6 relative in K).

## Spectral description (no decision)

For each stride: continuous-time eigenvalues omega = log(lambda)/(s Delta t) of K_s (EDMD with NN: all five
seeds; random features: seed 1), the 20 eigenvalues of largest |lambda|, and the consistency gap
||K_s - K_1^s||_F / ||K_s||_F (equal to 0 for an exact Koopman approximation). Saved and plotted; not scored.

## Not done

No retraining of networks with stride pairs, no tuning of the random-feature scale or ridge per stride, no
snapshot NN (it would need retraining). These are recorded as limitations.
