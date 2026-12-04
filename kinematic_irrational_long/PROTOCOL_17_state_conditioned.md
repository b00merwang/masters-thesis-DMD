# Code 17 protocol: state-conditioned NN forecasts of the sliding-window operators

Written and committed before Code 17 was run and before any of its test
data was generated. Code 17 must follow it. Any later change runs under a
new code number and is reported as a deviation from this protocol.

## Question

Codes 8–16 forecast the next operator from the operator history,
Ã_{k+1} = f(Ã_k, …, Ã_{k−24}). On untouched data none of them beat
field persistence. Code 16's diagnostics showed that the operators are
determined by the POD state (measured operators give a field error of
0.061, and a delay-5 state forecast is exact). Code 17 asks whether the
operators can be forecast once the network sees the state that drives
them.

The forecast target stays the operator. The network outputs the next
standardized operator; the state is advanced only by the predicted
operators, and predicted states are fed back as inputs.

## Model: one change from Code 8

Everything is as in Code 8 except the network input.

- **Input.** The current standardized operator Z_k (4 values) and the
  POD states of the current window, b_{o−w}, …, b_o (w + 1 = 6 states,
  12 values). Each state coordinate is divided by its standard deviation
  over fitting snapshots 1:last_fit_snapshot. The window length is the
  Code 2 window; it is not tuned.
- **Output.** As in Code 8: Z_{k+1} = Z_k + δ ⊙ net(input).
- **Unchanged from Code 8.** Width 64, tanh, zero-initialized output
  layer, L-BFGS with strong-Wolfe line search, at most 600 iterations,
  operator + flow loss, l2 = 1e-6, seeds 1–5, One-step and Recursive-5
  training, the same 405 fitting sequences, fixed input-noise augmentation
  (rng 100, 0.01 on the standardized inputs), the Code 6 scales, the
  20-step autonomous validation score at the Code 2 validation origins,
  checkpoints every 10 iterations, patience 100, and the frozen operator
  kept (iteration 0) when no checkpoint beats it.
- Normalization and fitting use fitting data only. Validation is used
  only for checkpoint selection. No hyperparameter is searched.

## Fresh test

- The analytic flow of Code 1, generated exactly as in Code 16.
- Origins t = 30, 32, 34, 36, 59 steps each, with 29 context snapshots
  before each origin. The first observed time is 29.42, after Code 16's
  last time (27.18), so none of this data has been generated or examined.
- The primary result is the Recursive-5 ensemble, as in Code 10. All
  other rows are reported.

| Method | Role |
| --- | --- |
| State-conditioned NN, One-step and Recursive-5: seed means and ensembles | new forecasters |
| Operator-history NN, Recursive-5 ensemble (Code 10 checkpoints) | previous method |
| Frozen sliding-window DMD | baseline |
| Fitting-mean operator | baseline |
| Field persistence | baseline |
| Operators refitted from a delay-5 state forecast (Code 16 rule) | reference: forecasts states, not operators |
| Actual future operators | diagnostic, uses future data |

## Metrics and comparisons

As in Code 16: operator RMSE, matched-eigenvalue spectral RMSE and
relative field error over the full 59 steps, averaged over the four
origins; cumulative values at 1, 5, 10, 20, 35 and 59 steps; and per
origin, whether each method beats field persistence.

1. Field: each forecaster against persistence and frozen DMD.
2. Spectrum: each forecaster against frozen DMD.
3. Operator: each forecaster against the fitting-mean operator and frozen
   DMD.
4. State-conditioned against operator-history NN (the controlled
   comparison: only the input differs).

Code 16's origins (t = 20–26) have already been examined. Results there
are reported separately and labelled as previously explored data.

The test is run once and every result is reported.
