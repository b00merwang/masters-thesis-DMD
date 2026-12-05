# Code 69 protocol: basis and learnability on the fine record

Written and committed before `kolmogorov_flow_69_fine_learnability.m` was
run. Fitting saves only (j <= 6000, Code 68); validation and test saves are
not read.

1. Rank-200 Fourier/POD basis (dimension 2, Code 63 construction) from
   saves j <= 6000. Velocity [u; w] from the stored CU1, CU3 coefficients.
2. Learnability, forward in time: training targets j <= 5000, holdout
   targets j = 5001–6000. Each model predicts the next fine state from the
   current (and previous) state; reported as error / error of repeating
   the last state, on training and holdout targets, for free-running
   forecasts of 1, 10 (0.2 time units, one old snapshot), 50 (1 time unit)
   and 200 fine steps (4 time units).
   Models: linear residual ridge (u_{n+1} − u_n on [u_n] or [u_n; u_{n−1}],
   lambda in {1e-4, 1e-2, 1, 100}), and residual NNs of width 32 and 256
   (one tanh layer, L-BFGS, checkpoints at 50/200/1000 iterations).
   Diagnostic only: nothing is selected for later use from these numbers
   except which model families are worth a pre-registered NN code.

## Outcome (recorded after the run)

Rank 200 on the fine fitting saves: 10 blocks, discarded 0.056 of the
fitting field; mean change per fine step 0.0095. (First launch stopped on a
table-width typo after the basis was saved; the rerun reloaded the basis.)

Forward-in-time holdout ratios (forecast error / repeat-last error) at
1, 10, 50, 200 fine steps: every model is above 1 at every horizon.
Best: NN width 32 at 50 iterations, 1.22 / 1.22 / 1.24 / 1.28. Linear
models fit training at 0.03–0.29 and give 1.4–3.7 on the holdout; the
width-256 NN fits training at 0.065 and gives 1.9–5.6. Finer sampling did
not make the map learnable forward in time.

Follow-up on the coarse rank-200 record (interactive, same evening):
linear residual ridge trained on the last 20 / 40 / 80 / 160 / 320 time
units before the holdout gives one-step holdout ratios (lambda = 100)
1.08 / 1.11 / 1.23 / 1.44 / 1.56: more training history makes the
forecast worse. State autocorrelation at lags 1, 5, 10, 25 snapshots:
0.93, 0.43, 0.23, 0.09 (decorrelation about 1–2 time units).
