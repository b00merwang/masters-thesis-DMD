# Code 77 protocol: number of input snapshots, and NN alone versus NN + refit

Written and committed before the run. Validation only: run 4 (the untouched
test, read once by Code 74) is not read.

## Questions

1. The snapshot NN takes the two latest POD states, a choice fixed in
   advance in Code 58 and never tuned on the long runs. Do d = 1, 3 or 5
   input snapshots do better?
2. Does the piDMD refit add anything over the NN's own snapshot forecast?

## Models

Snapshot NN exactly as Code 73 (rank-200 Code 71 basis, standardized states,
one tanh layer of width 256, zero-initialized residual output, one-step
squared loss, l2 = 1e-6, exactly 50 L-BFGS strong-Wolfe iterations, seeds
1–5, ensemble average), except the input is the d latest states
[u_t; u_{t−1}; …; u_{t−d+1}] with d ∈ {1, 2, 3, 5}.

## Selection (runs 1–2 only)

- Train each d on runs 1–2 without the last 1,000 saves of run 2 (the
  Code 71 training set).
- Score the Code 71 holdout (last 1,000 saves of run 2, origins every 25):
  free-run 20-step resolved-state error relative to persistence (Code 71
  `freeRun`, the rule that chose Code 73's model).
- Choose the d with the lowest 20-step holdout ratio. Ties within 1% go to
  the smaller d.

## Validation (run 3)

- Retrain every d on all of runs 1–2 (as Code 73). For d = 2 the saved
  Code 73 networks are reused, not retrained.
- On the 235 Code 73 run-3 origins, score with Code 73's standard_Q (1, 5,
  10, 20 steps; projection energy included; denominator the true field
  energy):
  - **NN + refit** for every d (the Code 73 loop);
  - **NN alone** for every d: the NN's own forecast x̂ advanced by the NN,
    mapped to the field with the same basis, no refit;
  - references: persistence, repeat-last + refit, frozen DMD, measured
    future operators (Code 73 values).
- Only the d chosen on the holdout counts as the Code 77 result; the
  other d are reported as context.

## Reading (stated in advance)

- Question 1: if the chosen d ≠ 2 and its NN + refit beats Code 73's 0.4694
  at 20 steps on run 3, more (or fewer) snapshots help. A run-4 test of it
  would need its own protocol and would be a second look at run 4.
- Question 2: if NN + refit is below NN alone at 20 steps (same d), the
  refit improves the forecast; if NN alone is equal or lower, the refit
  serves to produce the operator sequence, not to improve the field.
