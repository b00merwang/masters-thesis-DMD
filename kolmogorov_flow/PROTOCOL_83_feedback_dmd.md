# Code 83 protocol: Oakley's feedback DMD on the Kolmogorov long runs

Written and committed before the run. Validation only (run 3); run 4 is not
read. No training.

## Method (Oakley's feedback DMD in the thesis setup)

Rank-200 Code 71 POD states, exact piDMD with w = 50 (as Codes 73–81). From
origin k, for j = 1, …, 20:
1. x̂_{k+j} = Ã_{k+j−1} x̂_{k+j−1} (with x̂_k = x_k and Ã_k fitted on the last
   50 observed pairs); x̂_{k+j} is the forecast;
2. append x̂_{k+j} to the window, drop the oldest snapshot;
3. refit Ã_{k+j} by piDMD.

This differs from the repeat-last + refit baseline (which appends x_k) and
from frozen DMD (which never refits). By the update identity the innovation
is zero at every step (e = x̂_{k+j} − Ã_{k+j−1}x̂_{k+j−1} = 0), so each refit
only drops the oldest pair.

## Scoring (235 Code 73 run-3 origins)

- Field standard_Q at 1, 5, 10, 20 steps, wins over persistence, for feedback
  DMD and frozen DMD (recomputed here).
- Operator error against measured future operators (Code 81 definition) for
  feedback DMD and frozen DMD.
- References from committed results: snapshot NN alone d = 5 (Code 77,
  0.4405), NN + refit d = 5 (0.4626; operator error 0.6152 at 20 steps),
  persistence 0.5106.

## Reading (stated in advance)

Prediction from the identity: feedback DMD is close to frozen DMD (marginal
improvement at most, as Oakley reported) and far from the snapshot NN.
