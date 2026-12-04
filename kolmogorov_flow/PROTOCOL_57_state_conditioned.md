# Code 57 protocol: state-conditioned NN operator forecasts for Kolmogorov flow

Written and committed before Code 57 was run.

## Status of the data

The Kolmogorov BIN record has no untouched snapshots: 1–400 are the
fitting/validation record used by Codes 42–56, and 401–501 were scored in
Code 41. Code 57 is therefore a **validation-record comparison**. It cannot
confirm anything; a positive result needs new Kolmogorov data to confirm.
Checkpoints are selected on the same four validation origins that are
reported, so the gains are optimistic.

## Case and question

The Code 56 case: exact piDMD, rank 50, 50-pair window, 246 coefficients,
fitting targets 206:320, validation origins 320, 340, 360, 380, 20 steps.
Irrational-flow Codes 17–18 showed that giving the network the POD state
lets it forecast operators that beat persistence. Code 57 asks whether
the same input change helps here.

## Two matched arms (only the input differs)

Both arms use a dense network with one tanh hidden layer of width 8 (the
Kolmogorov NN width), a zero-initialized output layer, and the residual
form z_{k+1} = z_k + δ ⊙ net(input) on the fitting-standardized
coefficients (Code 46 scales).

- **State arm:** input = z_k and the six most recent POD states
  b_{o−5}, …, b_o (the same number of lags as the operator-history
  models), each mode divided by its standard deviation over snapshots
  1:320.
- **History arm (control):** input = z_k and its four past scaled changes,
  as in Codes 8 and 44.

Training (both arms): One-step, operator + flow loss with the
coefficient weights of Code 46, the flow term balanced by the frozen-policy
ratio on fitting data (as in irrational Code 6), l2 = 1e-6, seeds 1–5,
input noise 0.01 (rng 100, clean/plus/minus copies), L-BFGS with
strong-Wolfe line search, at most 600 iterations, checkpoints every 10,
patience 100. Each checkpoint is scored by mean 20-step standard full-field
error over the validation origins; frozen DMD (iteration 0) is kept if no
checkpoint beats it. No other setting is searched.

## Reported

Primary: the five-seed ensemble of each arm (operator, spectral and
standard/preserved field errors at 1, 5, 10, 20 steps), against frozen DMD
(standard_Q 0.541), persistence (0.399), the Code 56 methods and the
measured future operators (0.354). Also seed means, per-origin errors and
rolling one-step scores on targets 321:400.

## Pre-stated reading

A state-arm ensemble below persistence at three or more of four origins
would justify requesting new Kolmogorov data for a confirmatory test. It
would not by itself be a result.
