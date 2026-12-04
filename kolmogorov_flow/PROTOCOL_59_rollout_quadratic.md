# Code 59 protocol: rollout-trained quadratic model, Kolmogorov flow

Written and committed before Code 59 was run. Same case, data status,
pipeline and holdout rule as Code 58 (`PROTOCOL_58_innovation_forecasters.md`).

## Why

The stability-biased operator-inference regularizer (a Tikhonov penalty on
the quadratic operator H) is already Code 58's λ₂, selected at 1e3. Code 58's
remaining weakness: models were fitted for one step and lost to state
persistence over 10 holdout steps. Code 59 trains the same quadratic model
on multi-step rollouts.

## Model and training (one change from Code 58's quadratic model)

- Form and regularization unchanged: u_{n+1} = c₀ + A u_n + H(u_n ⊗ u_n),
  Tikhonov weights λ₁ = 1 on A and λ₂ = 1e3 on H (Code 58's selection),
  scaled states as in Code 58.
- Initialization: the one-step operator-inference solution.
- Loss: summed squared error of 10-step autonomous rollouts started at every
  fitting snapshot whose 10 targets lie in the training range, divided by
  10, plus the same Tikhonov terms. L-BFGS (strong-Wolfe), at most 300
  iterations.
- Iteration count chosen on the Code 58 holdout (fit ≤ 280, 10-step state
  error from origins 280–310), checked every 10 iterations; iteration 0
  (the Code 58 model) is eligible. Then retrain on snapshots ≤ 320 for that
  many iterations from the ≤ 320 operator-inference solution.

## Reported

The validation origins (320–380, 20 steps) are scored once, through the
Code 58 pipeline: operator, spectral and operator-driven field errors, the
state model's own field error, and the gap-closed percentages. Code 58 rows
are reproduced alongside. Validation record only; no confirmation possible.
