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

## Outcome (appended after the run)

cond(W) = 8.96; W⁻¹A_gW block-diagonal to 4.6e-14; subspaces of exactly 50, 100, 150 modes.

Holdout ratio (1, 5, 10, 20 steps):

| configuration | 1 | 5 | 10 | 20 |
|---|---|---|---|---|
| DMD-50 plain | 2.927 | 1.020 | 0.939 | 0.8958 |
| DMD-50 backbone | 2.928 | 1.020 | 0.940 | 0.8958 |
| DMD-100 plain | 1.458 | 0.900 | 0.916 | 0.8917 |
| DMD-100 backbone | 1.460 | 0.898 | 0.913 | 0.8880 |
| DMD-150 plain | 1.015 | 0.918 | 0.933 | 0.8918 |
| DMD-150 backbone | 1.020 | 0.916 | 0.933 | 0.8923 |

All six lie within 1% of the best (0.8880), so the tie rule chose the smallest
and simplest: **DMD-50 plain**. The backbone changed no 20-step ratio by more
than 0.4%.

Run 3 (standard_Q; wins over persistence of 235):

| model | 1 | 5 | 10 | 20 | wins |
|---|---|---|---|---|---|
| DMD-50 plain (chosen) | 0.2545 | 0.2978 | 0.3667 | 0.4505 | 193 |
| DMD-100 plain | 0.1416 | 0.2358 | 0.3348 | 0.4328 | 212 |
| Persistence | 0.1049 | 0.2708 | 0.3882 | 0.5106 | — |

DMD-50 is below DMD-100 at only 52 of 235 origins and is worse than the
rank-200 NN alone (0.4405). DMD-100 plain reproduces Code 86 (0.4328).

**Reading.** The holdout cannot separate subspace sizes 50–150 (all within
1%), and the pre-registered tie-break picked a size that is worse on run 3,
mainly because 50 modes lose too much of the field at short horizons. The
global DMD backbone adds nothing inside the DMD subspace (consistent with
Code 87). The Code 86 result, DMD-100 plain, remains the best DMD-space model;
it was not selected by this search, so it is reported as the Code 86 finding,
not as a tuned optimum.
