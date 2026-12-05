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
