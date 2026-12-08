# Code 88 protocol: DMD-selected subspace size, with and without the global DMD backbone

Written and committed before the run. Validation only (run 3); run 4 is not
read. Final experiment of the DMD-structure series (Codes 85–87).

## Question

Code 86: a 100-mode DMD-selected subspace beats the POD subspace of the same
size. Code 87: a global DMD backbone gave a small, non-qualifying gain. Which
subspace size is best, and does the backbone add anything inside the DMD
subspace?

## Configurations (six)

- Subspace: the Code 86 DMD selection (training-only global piDMD basis W,
  units ranked by persistent amplitude mean(z²)·|λ|^40, added while the total
  stays ≤ k), with k ∈ {50, 100, 150}.
- Step: **plain** u_{t+1} = u_t + NN(·), or **backbone** u_{t+1} =
  scaled(Λ_S z_t) + NN(·), where Λ_S is the global operator in DMD
  coordinates, W⁻¹ A_g W (real block diagonal), restricted to the selected
  modes.
- NN: Code 84 (d = 5, width 256, zero-initialized output, l2 = 1e-6, exactly
  50 L-BFGS iterations, seeds 1–5, ensemble). No other tuning.

## Selection (runs 1–2 only)

Train each configuration on runs 1–2 without the last 1,000 saves of run 2
(W, subspaces and scaling from that set); Code 86 holdout origins and metric
(free-run field error relative to persistence, including the subspace's
truncation). **Rule:** choose the lowest 20-step holdout ratio; configurations
within 1% count as tied, and ties go to the smaller k, then to plain over
backbone (the simpler model).

## Run 3

Retrain the chosen configuration on all of runs 1–2 (same W and subspace);
standard_Q at 1, 5, 10, 20 steps on the 235 Code 73 origins; wins over
persistence; per-origin comparison with Code 86's DMD-100 plain (retrained
here if not chosen) and reference to the rank-200 NN alone (0.4405).
