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

## Outcome (recorded after the run)

Run 2026-12-07 (`long_83/console.txt`).

| run 3, 235 origins | Q at 1 | Q at 5 | Q at 10 | Q at 20 | beats persistence |
|---|---|---|---|---|---|
| Feedback DMD (Oakley) | 0.1197 | 0.3887 | 0.7045 | 1.9845 | 0 |
| Frozen DMD | 0.1197 | 0.3894 | 0.7117 | 2.0151 | 0 |
| Persistence | 0.1049 | 0.2708 | 0.3882 | 0.5106 | – |

Feedback DMD below frozen DMD at 127 of 235 origins (20-step field Q).

| operator error | 1 step | 5 steps | 10 steps | 20 steps |
|---|---|---|---|---|
| Feedback DMD (Oakley) | 0.1352 | 0.3179 | 0.4640 | 0.6598 |
| Frozen DMD | 0.1867 | 0.4047 | 0.5400 | 0.6883 |
| Snapshot NN + refit, d = 5 (Code 81) | 0.0985 | 0.2750 | 0.4309 | 0.6152 |

Reading, as stated in advance: confirmed. On the field, feedback DMD is
indistinguishable from frozen DMD (1.98 vs 2.02 at 20 steps, a coin flip
across origins), as the identity predicts (e = 0), and far behind the
snapshot NN (0.44) and persistence. Its operator forecasts improve on frozen
DMD (dropping the oldest pair moves the window operator toward the future
one), but the learned snapshot gives the largest improvement at every
horizon.
