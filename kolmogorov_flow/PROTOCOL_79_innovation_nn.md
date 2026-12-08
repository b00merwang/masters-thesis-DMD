# Code 79 protocol: innovation NN (DMD linear prediction + learned innovation)

Written and committed before the run. Validation only (run 3); run 4 is not
read. Option 1 of `notes/dmd_space_options.md`.

## Question

Codes 77–78: the NN alone beats NN + refit, and feeding the DMD-advanced
state to the NN is much worse. Does DMD help when it is inside the model, as
the linear part of each step, with the NN learning only the innovation
e = x_{k+1} − Ã_k x_k of the update identity?

## Model

- Same data, basis, scaling and NN as Code 77 with d = 5 (rank 200, inputs
  [u_t; …; u_{t−4}], one tanh layer of width 256, zero-initialized output,
  l2 = 1e-6, exactly 50 L-BFGS strong-Wolfe iterations, seeds 1–5, ensemble
  average). No selection and no tuning.
- Only the baseline of the residual changes:
  Code 77: û_{t+1} = u_t + NN(·);
  Code 79: û_{t+1} = ũ^DMD_{t+1} + NN(·), with ũ^DMD_{t+1} the scaled
  Ã_t x_t and Ã_t the exact rank-200 piDMD fit on the window ending at t
  (w = 50).
- Training targets: all t in runs 1–2 with a full window (t ≥ 51) and
  d = 5 inputs.

## Forecast (run 3, Code 73 origins)

Feedback DMD with a learned innovation. From origin k, for j = 1, …, 20:
x̂_{k+j} = Ã_{k+j−1} x̂_{k+j−1} + innovation (NN fed its own predictions);
append x̂_{k+j} to the window and refit Ã_{k+j}. The scored forecast is
x̂_{k+j}. Also reported: the refit-advanced state (Ã_{k+j} applied as in
Code 77) for comparison.

## Scoring

Code 73/77 standard_Q at 1, 5, 10, 20 steps on the 235 run-3 origins; wins
over persistence; per-origin comparison with Code 77's NN alone (d = 5).

## Reading (stated in advance)

- If 20-step Q is below Code 77's NN alone at d = 5 (0.4405), DMD inside
  the model adds predictive information: the innovation formulation is
  better than learning the plain change.
- If not, the linear DMD prediction adds nothing beyond the state, and the
  NN alone remains the best forecaster.
