# Codes 131 and 132 protocol: follow-ups queued behind Code 129

Written and committed before either runs, while Code 129 is still in its selection stage (runs 8-9 not yet read).
Neither changes any Code 129 decision.

## Code 131: data-scaling curve

Model: Code 129's final random-feature model (energy-weighted inputs, N = 10000, 5 seeds), with the ridge and the
forecast rule that Code 129 chose on the hold-out (read from models_129.mat). Training data: the first 25%, 50%,
75% and 100% of each of runs 1, 2, 10, 11 (normalization fixed from the full training data, so only the amount of
data changes). Scores: per-origin Q20 and Q40 on runs 8+9 pooled (origins every 20 saves, as Code 129) and, as
development, runs 3+4. Bootstrap as Code 129. Reading fixed now: "still data-limited" if 75% is worse than 100% by
more than 1% with the interval above 0 on runs 8+9 (adding the last quarter of the data still helped); otherwise
"saturating".

## Code 132: twin bound on the test run

Solver twins as Code 122, from four states of run 8 (saves 1001, 2001, 3001, 4001 after the first 250): a reference
from the vorticity-consistent state and the T200 twin (start = projection on the 200 POD modes). Reported: T200
error at t = 1, 2, 4, 8, next to Code 129's final-model error on runs 8+9 at the same times (different origins;
description only).
