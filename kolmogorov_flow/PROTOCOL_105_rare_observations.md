# Code 105: rarer sensor readings — does the model add information? (pre-registered, committed before the run)

Why: in Code 104 (readings every 1 time unit) no filter beat the static estimate from the current sensors alone;
the Koopman KF tied it. With rarer readings the estimate between readings must come from the model, so the
dynamics can matter. This tests that directly.

Everything as in PROTOCOL_104 (sensors 16 and 64, noise 10% of rms velocity, same five filters, same models, same
tuning grid and tuning/development split on run 3, same score), except the reading interval:
every 10 saves (2 time units) and every 25 saves (5 time units). Tuning is redone for each interval.
The static estimate is held fixed between readings, as in Code 104.

Primary decision (run 4, saves 251-end, readings every 25 saves, S = 16):
g = 1 - E(Koopman KF) / E(static estimate), block bootstrap as in Code 104.
- "dynamics add information": g > 1% and 95% interval above 0
- "static estimate better": g < -1% and interval below 0
- otherwise "tie: no added information".
Reported without rules: the other interval and sensor count; Koopman KF vs NN EnKF; all filters; error versus
time since the last reading (figure).
Run 4 was used in Code 104; it is used again here (sixth look), with all choices fixed above. Run 5 is not used.

## Outcome (2026-12-10, run once)
Run 4, E_all (saves 251-end):
| Filter | every 10, S 16 | every 10, S 64 | every 25, S 16 | every 25, S 64 |
|---|---|---|---|---|
| Koopman KF | 0.539 | 0.427 | 0.635 | 0.587 |
| NN EnKF | 0.628 | 0.487 | 0.657 | 0.599 |
| Koopman EnKF | 0.563 | 0.457 | 0.647 | 0.603 |
| Global DMD KF | 0.629 | 0.446 | 0.729 | 0.617 |
| Static estimate (held) | 0.544 | 0.450 | 0.678 | 0.667 |

Koopman KF vs static: 0.9% [0.4, 1.6] / 5.2% [4.6, 5.8] / 6.4% [5.5, 7.1] / 11.9% [10.9, 12.8].
Koopman KF vs NN EnKF: 14.2% [12.4, 16.0] / 12.4% [11.3, 13.4] / 3.4% [2.3, 4.4] / 2.0% [1.0, 2.9].

**Primary decision (every 25 saves, S = 16): "dynamics add information" (6.4%).** The Koopman KF is the best
filter in all four settings, and its margin over the static estimate grows as readings get rarer and sensors more numerous.

Caveats (not part of the rule):
- Figure (error vs time since reading): right after a reading the Koopman KF equals the static estimate; it pulls
  ahead only after about 1.5 time units. The static estimate is held fixed, so part of the gain may be relaxation
  toward the mean rather than tracking. Against this: global DMD KF also relaxes toward the mean and is worse than
  the static estimate (0.729 vs 0.678). A static estimate that decays toward the mean (best decay chosen on run 3)
  would settle this; not pre-registered here.
- With rarer readings the NN EnKF no longer fails, and the Koopman lead over it shrinks to 2-3% at 5 time units.
