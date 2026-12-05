# Code 67 protocol: NN forecasts of Ã_k at rank 200 (extended record)

Written and committed before `kolmogorov_flow_67_rank200_nn.m` was run.
Uses the Code 66 preparation (r = 200, exact piDMD, w = 50, q = 2424).
Validation only; bin03601–bin04500 is not read.

## Splits and normalization (as Codes 64–65)

Training targets s <= 1801; selection holdout origins 1801:20:1981 (inside
the fitting data); validation origins 2001:20:2581 (30), 20 steps, scored
once. Scales from fitting data (s <= 2001).

## Methods (settings as in Codes 64–65; width 32, seeds 1–5, five-seed
ensembles, checkpoint = lowest pooled 20-step standard_Q on the holdout,
iteration 0 eligible)

1. **State-input operator NN**: input Ã_k coefficients (standardized) and
   the six latest POD states; one-step operator + flow loss (flow term
   computed block by block instead of the Code 64 Jacobian, which is too
   large at q = 2424). At most 600 iterations, patience 100.
2. **State-step NN + refit** (one-step loss), at most 500 iterations.
3. **Rollout state NN + refit**: K in {5, 10, 20}, chosen by the mean
   holdout score of the selected seeds; at most 400 iterations.
4. **Linear delay ridge + refit** (Code 58 grid), refitted on s <= 2001.
5. References: frozen DMD, persistence, measured future operators,
   projection floor.

Dropped from Code 64: the history-input operator NN (12,120 inputs; the
phase-1 approach, which failed in every earlier code) and quadratic OpInf
(20,301 features at r = 200).

## Primary and gate (stated in advance)

The primary is whichever NN method (1, 2 or 3) has the lowest ensemble
holdout score, a choice made on fitting data only. It goes to the
untouched test (Code 68, protocol committed first) only if
- its validation 20-step standard_Q is below persistence (0.490), and
- it improves on its own iteration-0 forecast on the holdout (a trained
  network, not the untrained rule).
