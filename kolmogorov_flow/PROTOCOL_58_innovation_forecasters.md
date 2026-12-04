# Code 58 protocol: innovation-structured operator forecasts, Kolmogorov flow

Written and committed before Code 58 was run. Basis: `notes/operator_update_identity.md`.
The next window operator is affine in the next POD state, so an operator
forecast is built by predicting the next state and refitting the exact
piDMD window (Code 46 block fit) with it.

## Data status

Validation record only, as in Codes 42–57 (no untouched Kolmogorov
snapshots remain). Unlike Code 57, **no choice is made on the validation
origins**: every hyperparameter is chosen on a holdout inside the fitting
record, and the validation origins are scored once.

## Case

Code 56/57 case: exact piDMD, r = 50, w = 50, q = 246, POD states
`C.B(:,1:400)`. Fitting snapshots 1:320. Validation origins 320, 340, 360,
380, 20 steps.

## Next-state models (fitted on snapshots ≤ 320, states scaled by
fitting standard deviations)

1. **Linear delay model (ridge):** b_{n+1} = c₀ + Σ_{j<d} A_j b_{n−j}.
   d ∈ {1, 2, 3, 5}, λ ∈ {1e-6, 1e-4, 1e-2, 1e-1, 1, 10}.
2. **Quadratic model (operator inference):**
   b_{n+1} = c₀ + A b_n + H (b_n ⊗ b_n) (unique products),
   separate Tikhonov weights λ₁ on (c₀, A) and λ₂ on H,
   λ₁ ∈ {1e-4, 1e-2, 1}, λ₂ ∈ {1e-2, 1, 10, 100, 1e3}.
3. **NN state step (ensemble):** b_{n+1} = b_n + net(b_n, b_{n−1}),
   one tanh hidden layer of width 32, five seeds, L-BFGS, the iteration
   chosen on the holdout; the ensemble averages the five predictions.

**Selection (inside fitting data):** fit on snapshots ≤ 280, score the mean
10-step autonomous state error from holdout origins 280, 285, …, 310, choose
the setting with the lowest error, then refit on snapshots ≤ 320.

## Forecasts at each validation origin

For each model: roll the state forward 20 steps; at each step refit the
piDMD window (last 50 pairs, observed then predicted states) to get the
operator for that target. Report operator RMSE, spectral RMSE and the
standard field error obtained by advancing the state with these forecast
operators (as for every earlier method), plus the model's own state
forecast. Controls: frozen DMD, feedback DMD (innovation zero),
persistence, measured operators, Code 56 best (Hankel rank 2).

## Checks

The affine identity is verified numerically (refit at two predicted states
and their midpoint). No forecast may use data after its origin.

## Pre-stated reading

The quantity of interest is how much of the frozen→measured gap
(standard field error 0.541 → 0.354, spectral 0.0343 → 0) each model
closes. Beating persistence (0.399) would be noteworthy but cannot be
confirmed without new data.
