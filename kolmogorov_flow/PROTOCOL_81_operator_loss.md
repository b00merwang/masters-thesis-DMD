# Code 81 protocol: train the snapshot NN for operator accuracy (loss through the refit)

Written and committed before the run (queued behind Code 80). Validation only
(run 3); run 4 is not read. Option 3 of `notes/dmd_space_options.md`.

## Idea

By the update identity, appending x̂_{t+1} instead of x_{t+1} changes the
refit operator by (x̂_{t+1} − x_{t+1}) cᵀ, block by block, with
c_κ = M_κ⁻¹ x_{t,κ} and M_κ = X_κ X_κᴴ over the refit window's inputs
(x_{t−49}, …, x_t). Hence the operator error of one refit is

  ‖ΔÃ_{t+1}‖² = Σ_κ ‖Δx_κ‖² ‖c_κ‖²  (complex blocks: ½‖Δx_κ‖² ‖c_κ‖² in real rows),

so training through the refit is exact as a state loss weighted per block by
‖c_κ‖². Weights are computed once from the training windows and normalized
to mean 1.

## Model

Code 77 NN with d = 5 (rank 200, inputs [u_t; …; u_{t−4}], width 256,
zero-initialized residual output, l2 = 1e-6, exactly 50 L-BFGS iterations,
seeds 1–5, ensemble), trained on all of runs 1–2 with targets having a full
window (t ≥ 51). Only the loss changes: Σ_i w_{i,t} (σ_i Δu_i)², normalized.

## Scoring (run 3, 235 Code 73 origins)

For this model and for Code 77's d = 5 NN (recomputed):
- **Operator error** of the refit loop against the measured future operators:
  E_op(h) = ( Σ_{j≤h} ‖p̂_{k+j} − p_{k+j}‖² / Σ_{j≤h} ‖p_{k+j}‖² )^{1/2},
  pooled over origins (p = piDMD coefficient vector), at 1, 5, 10, 20 steps;
  frozen DMD's operator error as reference.
- Field standard_Q at 1, 5, 10, 20 steps for NN alone and NN + refit.

## Reading (stated in advance)

- Primary: operator error at 20 steps. If below Code 77's, the operator loss
  gives better operator forecasts (the thesis object), whatever the field.
- Field results are reported as secondary.

## Outcome (recorded after the run)

Run 2026-12-07 (`long_81/console.txt`). 19,410 training targets; normalized
weights ranged from 3.8e-5 to 489.

Operator error against the measured future operators (pooled, run 3, 235 origins):

| method | 1 step | 5 steps | 10 steps | 20 steps |
|---|---|---|---|---|
| Operator-loss NN + refit (Code 81) | 0.1165 | 0.2868 | 0.4438 | 0.6619 |
| **State-loss NN + refit (Code 77, d = 5)** | **0.0985** | **0.2750** | **0.4309** | **0.6152** |
| Frozen DMD | 0.1867 | 0.4047 | 0.5400 | 0.6883 |

Field standard_Q: operator-loss NN + refit 0.4694, alone 0.4577; state-loss
(Code 77) + refit 0.4626, alone 0.4405 (20 steps).

Script error: the per-origin count printed as "2820 of 235" is wrong (an
array-shape error in the per-origin line only); the pooled tables above are
computed separately and are correct.

Reading, as stated in advance: the operator loss does **not** give better
operator forecasts (0.662 vs 0.615 at 20 steps), and is worse on the field
too. The weights span seven orders of magnitude, so a few ill-conditioned
windows dominate the loss. The plain state loss already gives the best
operator forecasts: refit operators from the state-loss NN halve frozen DMD's
one-step operator error (0.099 vs 0.187) and stay below it at 20 steps.
