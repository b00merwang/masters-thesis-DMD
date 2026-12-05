# Code 72 protocol: snapshot-model Ã forecasts, validated on run 3

Written and committed before any long-run save was read. Runs
automatically after Code 71. Validation only; run 4 is not read.

## Model (chosen by the Code 71 rule, no other choice)

Among all Code 71 learning-curve rows at the largest training span, the
row with the lowest 20-step holdout ratio fixes the rank, the model
(linear lambda, or NN width and iteration count). That model is refitted
on all saves of runs 1 and 2 (after the discard), with the Code 71 scaling
recomputed on them: linear by ridge; NN as five seeds trained for exactly
the chosen iteration count, ensemble averaged at each step.

## Ã forecasts and scoring

Ã_k = exact piDMD fit (Code 63 block structure, the chosen rank) on the 50
snapshot pairs ending at k. A forecast appends the model's predicted
snapshots to the window and refits, giving Ã_{o+1}, …, Ã_{o+20}; the field
forecast applies those operators from the observed origin state (Code 64).

Run 3 origins every 20 saves (o >= 51), horizons 1, 5, 10, 20 steps,
standard_Q pooled over steps 1..h (resolved error plus projection energy,
over field energy; full fields read from run 3).

References: frozen DMD, measured future operators, persistence, projection
floor, and the untrained rule "repeat the last snapshot and refit".

## Gate for the untouched test (Code 73, run 4)

The forecast goes to the test only if its 20-step standard_Q on run 3 is
below both persistence and the untrained repeat-and-refit rule. The test
protocol is written and committed by hand before run 4 is read.

## Outcome (recorded after the run)

Run 2026-12-05 by the pipeline (`long_72/console.txt`). Model chosen by the
Code 71 rule: rank 200, linear residual ridge, lambda = 1e4, refitted on runs
1–2. 235 run-3 origins.

| method | Q at 1 | Q at 5 | Q at 10 | Q at 20 | origins beating persistence (20 steps) |
|---|---|---|---|---|---|
| Snapshot model + refit (chosen) | 0.1043 | 0.2564 | 0.3745 | **0.4866** | **186 / 235** |
| Repeat last + refit (untrained) | 0.1058 | 0.2631 | 0.3852 | 0.5061 | 128 / 235 |
| Frozen DMD | 0.1197 | 0.3894 | 0.7117 | 2.0151 | 0 / 235 |
| Measured future operators | 0.0847 | 0.1562 | 0.2158 | 0.2792 | 235 / 235 |
| Persistence | 0.1049 | 0.2708 | 0.3881 | 0.5106 | – |
| Projection floor | 0.0634 | 0.0633 | 0.0630 | 0.0630 | – |

**Gate passed**: 0.4866 is below persistence (0.5106) and below the
untrained repeat-and-refit rule (0.5061). The forecast is 4.7% below
persistence at 20 steps, better at 5 and 10 steps, level at 1 step, and
wins at 79% of origins. The chosen model is linear (heavily regularized),
not an NN. The untouched test (Code 73, run 4) needs its own protocol,
committed before run 4 is read.
