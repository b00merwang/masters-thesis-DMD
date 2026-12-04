# Code 16 protocol: untouched test of the irrational-flow forecasters

Written and committed before any test data was generated or any test
forecast was made. Code 16 must follow it exactly. Any later change runs
under a new code number and is reported as a deviation from this protocol.

## Data

- The analytic flow of Code 1 (omega1 = pi, omega2 = sqrt(2)*pi, the saved
  amplitudes and spatial fields), sampled at dt = 0.02 and projected onto
  the fitting-only POD basis from Code 1. Sliding-window operators use the
  Code 2 window of five snapshot pairs.
- Forecast origins t = 20, 22, 24 and 26. Each forecast runs 59 steps
  (1.18 time units), so the four scored intervals do not overlap.
- Each origin receives observations from the 29 snapshots before it, which
  is what a 25-operator history needs. No observation after an origin
  enters a forecast.
- Every scored or observed time is later than t = 17.68, the last time
  generated for Code 10, so none of this data has been examined.

## Methods, all fixed before the test

| Method | Frozen artefact |
| --- | --- |
| Frozen sliding-window DMD | last observed window operator |
| Field persistence | last observed field |
| Fitting-mean operator | mean of fitting operators 1:434 |
| One-step NN, 5 seeds and ensemble | checkpoints in `kinematic_irrational_long_10_frozen_models.mat` |
| Recursive-5 NN, 5 seeds and ensemble | same file |
| Hankel-DMD, rank 2 | `hankel_12` selected model |
| LANDO, Gaussian sigma 2.88, nu 0.1 | `lando_13` selected model |
| LANDO on changes, Gaussian sigma 5.76, nu 0.1 | `lando_15` selected model |
| Feedback DMD | Code 14 algorithm (no parameters) |

NN ensembles average the seeds' next standardized operators at each step
and feed the average back, as in Codes 8–10. NN seed results are reported
as means over seeds, separately from ensembles.

Diagnostics, which are not forecasts:

- actual future operators (use future observations);
- operators recomputed from a delay-5 POD-state forecast fitted by the
  Code 11 rule on fitting snapshots 1:439 (forecasts states, not operators);
- that delay-5 state forecast itself, as a state-forecasting reference.

## Metrics

For each origin: operator RMSE against the reference window operators,
matched-eigenvalue spectral RMSE (both orderings of the 2-by-2 spectra),
and relative full-field error against the analytic field. Primary values
are means over the four origins for the full 59 steps. Cumulative values
are also reported at 1, 5, 10, 20, 35 and 59 steps.

## Pre-declared comparisons

1. Field: each forecaster against field persistence and frozen DMD, with
   the number of origins (of four) where it beats persistence.
2. Spectrum: each forecaster against frozen DMD.
3. Operator: each forecaster against the fitting-mean operator and frozen
   DMD.

No model is refitted, retrained or selected on the test data. The test is
run once and every result is reported.
