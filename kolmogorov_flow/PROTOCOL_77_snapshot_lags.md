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

## Outcome (recorded after the run)

Run 2026-12-07 (`long_77/console.txt`). Holdout ratios at 20 steps:
d = 1 0.958, d = 2 0.908, d = 3 0.883, **d = 5 0.869 (chosen)**.
The d = 2 run-3 row reproduces Code 73 exactly (0.46936).

| run 3, 235 origins | Q at 1 | Q at 5 | Q at 10 | Q at 20 | beats persistence |
|---|---|---|---|---|---|
| NN + refit, d = 1 | 0.1039 | 0.2555 | 0.3739 | 0.4841 | 184 |
| NN + refit, d = 2 (Code 73) | 0.0974 | 0.2444 | 0.3626 | 0.4694 | 195 |
| NN + refit, d = 3 | 0.0974 | 0.2418 | 0.3588 | 0.4646 | 194 |
| NN + refit, d = 5 | 0.0984 | 0.2423 | 0.3583 | 0.4626 | 198 |
| NN alone, d = 1 | 0.1120 | 0.2550 | 0.3652 | 0.4719 | 202 |
| NN alone, d = 2 | 0.0949 | 0.2378 | 0.3513 | 0.4560 | 217 |
| NN alone, d = 3 | 0.0944 | 0.2318 | 0.3429 | 0.4449 | 222 |
| **NN alone, d = 5** | 0.0970 | 0.2319 | 0.3401 | **0.4405** | **227** |
| Persistence | 0.1049 | 0.2708 | 0.3882 | 0.5106 | – |

Refit below NN alone (per origin, 20-step Q): d = 1 82/235, d = 2 72/235,
d = 3 47/235, d = 5 39/235.

Reading, as stated in advance:
1. More input snapshots help, in both loops; the holdout choice d = 5 is
   also best on run 3 (NN + refit 0.4626 vs 0.4694 for d = 2).
2. The refit does not improve the field forecast: NN alone is lower at 20
   steps for every d, and at most origins (d = 5: 196 of 235). The refit's
   role is to produce the operator sequence, not to improve the field.
