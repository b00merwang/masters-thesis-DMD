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

## Outcome (recorded after the run)

Run 2026-12-07 (`long_84/console.txt`). Holdout ratios (relative to
persistence) on identical origins:

| d | 1 step | 5 steps | 10 steps | 20 steps |
|---|---|---|---|---|
| 1 | 0.980 | 0.979 | 0.977 | 0.937 |
| 2 | 0.764 | 0.968 | 0.974 | 0.897 |
| 3 | 0.756 | 0.935 | 0.952 | 0.881 |
| **5** | 0.794 | 0.919 | 0.915 | **0.866** |
| 7 | 0.828 | 0.918 | 0.903 | 0.863 |
| 10 | 0.876 | 0.929 | 0.908 | 0.865 |

Lowest 20-step ratio 0.8626 (d = 7); d = 5 (0.8660) and d = 10 (0.8651) are
within 1%, so by the tie rule **d = 5 is chosen** (not at the grid edge).
Code 77's d = 5 networks were reused; run 3 reproduces Code 77 exactly
(NN alone 0.4405, 227/235; NN + refit 0.4626, 198/235).

Reading: the 20-step holdout ratio levels off from d = 5 to d = 10 (within
0.4%), while the one-step ratio worsens past d = 3. Five snapshots is the
choice; more history does not help.
