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
