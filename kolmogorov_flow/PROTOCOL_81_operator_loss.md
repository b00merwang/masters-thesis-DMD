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
