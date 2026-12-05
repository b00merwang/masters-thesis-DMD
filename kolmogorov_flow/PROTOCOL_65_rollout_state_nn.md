# Code 65 protocol: rollout-trained state NN, extended Kolmogorov record

Written and committed before `kolmogorov_flow_65_rollout_state_nn.m` was
run. Validation only; bin03601–bin04500 is not read. (The untouched test
becomes Code 66.)

## Motivation (fitting data only, `diag64.m`)

Operator NNs could not beat frozen DMD even one step ahead. The state-step
NN learned one step (holdout one-step error 0.048 vs 0.055 for repeating
the last state) but lost the gain in 20-step recursion. By the update
identity the next window operator is the exact refit after the next state
is appended, so a better multi-step state forecast is a better Ã forecast.

## Method

Same network as the Code 64 state-step NN: input [u_n; u_{n-1}] (POD states
scaled by fitting mean/std), one tanh hidden layer of width 32, residual
output, zero-initialized output layer (iteration 0 = repeat the last state).
Ã_{k+1}, … are the exact piDMD refits on the window with predicted states
appended; the field forecast applies those Ã's from the observed origin
state (Code 64 operator-driven forecast).

**Training loss:** the network is unrolled on its own predictions for K
steps from every training start n (all targets <= s = 1801); loss = mean
squared state error in unscaled POD coefficients over the K steps, plus
l2 = 1e-6. L-BFGS strong-Wolfe, at most 400 iterations, checkpoints every
10, patience 100; checkpoint = lowest pooled 20-step standard_Q on the
fitting holdout (origins 1801:20:1981), iteration 0 eligible. Seeds 1–5.

**Only choice searched:** K in {5, 10, 20}, by the mean holdout score of
the five selected seeds. The reported forecast is the five-seed ensemble
(seed outputs averaged at each step) at the chosen K.

## Reported (validation origins 2001:20:2581, scored once)

Pooled 20-step standard_Q, errors at 1/5/10/20 steps, operator and
spectral RMSE, gap closed, and wins over persistence at the 30 origins,
against frozen DMD 0.674, persistence 0.490, measured operators 0.383 and
the Code 64 rows.

## Pre-stated gate

The method goes to the untouched test (Code 66, protocol committed first)
only if its validation ensemble has pooled 20-step standard_Q below
persistence (0.490). Otherwise the extended-record result is reported as
negative and the test block is not spent.

## Outcome (recorded after the run)

Run 2026-12-04 (`extended_65/console.txt`). **Rollout training did not
help.** For every K and every seed, training lowered the K-step training
loss (by about 12–15% in 100 iterations) while the holdout score got worse
(0.39–0.43 against 0.370), so every seed kept iteration 0, the untrained
rule "repeat the last state and refit".

Validation: 0.48999 against persistence 0.49015 (16/30 origins), the same
numbers as the untrained Code 64 state-step row. The gate is met by
0.0002, but by an untrained rule, not a learned network, and by a margin
that is a tie. **The NN method failed its gate in substance; the test
block is not spent on it.**
