# Code 84 protocol: search for the number of input snapshots

Written and committed before the run (queued behind Code 82). Validation only
(run 3); run 4 is not read.

## Why

Code 77 searched d ∈ {1, 2, 3, 5} (the Code 58 delay grid) and chose d = 5,
the largest value tested, so the best d may lie beyond the grid. The flow
decorrelates over about 1–2 time units (5–10 snapshots), which bounds the
useful range.

## Search (runs 1–2 only; run 3 plays no part)

- Grid: d ∈ {1, 2, 3, 5, 7, 10}. All six are retrained and rescored on the
  same holdout origins, so the comparison is on identical data.
- Model: Code 77 snapshot NN (rank 200, width 256, zero-initialized residual
  output, l2 = 1e-6, exactly 50 L-BFGS iterations, seeds 1–5, ensemble),
  inputs [u_t; …; u_{t−d+1}].
- Training: runs 1–2 without the last 1,000 saves of run 2 (Code 71 set).
- Holdout: last 1,000 saves of run 2, origins 10, 35, 60, … (every 25, starting
  at the largest d so every d has its full input); free-run state error
  relative to persistence at 1, 5, 10, 20 steps (Code 71/77 `freeRun`).
- **Rule:** choose the d with the lowest 20-step holdout ratio; any d within
  1% of the lowest counts as tied, and ties go to the smallest d.
- **Edge rule:** if the chosen d is 10 (the largest tested), report that the
  optimum may lie beyond the grid; this code does not search further.

## Report on run 3 (once, for the chosen d)

- Train the chosen d on all of runs 1–2 (reuse Code 77's networks if d is
  1, 2, 3 or 5).
- On the 235 Code 73 origins: field standard_Q for NN alone and NN + refit,
  wins over persistence, and per-origin comparison with Code 77's d = 5.
- Only the chosen d is scored on run 3.
