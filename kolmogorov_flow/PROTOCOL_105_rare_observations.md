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
