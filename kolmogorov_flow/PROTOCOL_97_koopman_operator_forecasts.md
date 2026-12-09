# Code 97 protocol: window-operator forecasts from the linear Koopman model

Written and committed before the run. Validation only (run 3); run 4 is not
read. No training: Code 90 models and Code 77 networks loaded unchanged.

## Question

The thesis forecasts sliding-window DMD operators. The snapshot NN gives
them by refitting the w = 50 piDMD window on its forecast states (Code 81:
operator error 0.099 at 1 step, 0.615 at 20). Does the linear Koopman model
(KDL_oo, Code 90 B) give better operator forecasts by the same refit?

## Methods (run 3, the 235 Code 73 origins, 20 steps)

1. **Koopman B + refit (primary):** B's five-seed ensemble forecasts states;
   each forecast state is appended to the window and the rank-200 piDMD
   operator is refit (exact refit, as Codes 77/81/89). Field forecast by
   B directly and, separately, by advancing with the refit operators.
2. Snapshot NN + refit, d = 5 (Code 77 networks), same refit.
3. Feedback DMD (Oakley; Code 83). 4. Frozen DMD.

Operator error at each horizon: ‖p̂ − p_meas‖ pooled over origins divided by
‖p_meas‖ (as Codes 81/83/89), p_meas fitted on the true window. Field error:
standard_Q at 1, 5, 10, 20.

## Readings stated in advance

1. Koopman refit gives **better operator forecasts** if its 20-step operator
   error is more than 1% below the snapshot NN + refit's; tie within 1%;
   worse otherwise. Same rule at 1 step, reported separately.
2. Reported without rule: field error of Koopman states advanced by the refit
   operators against B's direct forecast (Code 90: 0.4404).

## Outcome (appended after the run, 2026-12-08)

| operator error (run 3) | 1 | 5 | 10 | 20 |
|---|---|---|---|---|
| Koopman B + refit | 0.1136 | 0.2807 | 0.4336 | 0.6389 |
| Snapshot NN + refit, d = 5 | 0.0985 | 0.2750 | 0.4309 | 0.6152 |
| Feedback DMD (Oakley) | 0.1352 | 0.3179 | 0.4640 | 0.6598 |
| Frozen DMD | 0.1867 | 0.4047 | 0.5400 | 0.6883 |

Field: Koopman B direct 0.4404; advanced by its refit operators 0.4664
(snapshot NN: 0.4405 direct, 0.4626 by refit operators).

**Readings.** (1) **Worse:** Koopman refit operator forecasts are 3.9% above
the snapshot NN's at 20 steps and 15% above at 1 step; both beat feedback DMD
and frozen DMD at every horizon. (2) As for the NN, advancing the state with
the refit operators is worse than using the forecast states directly.
The Koopman model matches the NN on states but not on window operators; the
snapshot NN + refit stays the best operator forecaster.
