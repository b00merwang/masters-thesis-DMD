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
