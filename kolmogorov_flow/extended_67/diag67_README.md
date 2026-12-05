# diag67: one-step learnability at rank 200 (fitting data only)

`diag67.m`. Ratio = one-step error / error of repeating the last state
(below 1 = better than repeating). Training targets s <= 1801, holdout
targets 1802–2001.

| model | train ratio | holdout ratio | 5-step holdout |
|---|---|---|---|
| linear d = 1 (best lambda) | 0.67 | 2.07 | 1.96 |
| linear d = 2 (best lambda) | 0.30 | 1.36 | 2.16 |
| NN width 32 (best checkpoint) | 0.93 | 1.12 | 1.14 |
| NN width 256, 1000 iterations | 0.37 | 1.94 | 2.19 |

Follow-up checks (run interactively the same evening, linear d = 1,
lambda = 0.01, same scaling):

- Random 200-target holdout drawn from the whole fitting record: train
  0.69, holdout 0.81. A random split looks learnable only because
  neighbouring snapshots of each held-out target are in the training set.
- Train on 300 consecutive snapshots of a 400-snapshot block, test on the
  next 20: train 0.045–0.064, next 20 snapshots 4.0–7.9 (five blocks).
  Fit on the last 50/100/200 snapshots, predict the next 10: median ratio
  3.9/3.9/3.5.
- Mean field energy in 200-snapshot blocks stays within ±8% of the
  fitting mean (except one block at −14%).

Reading: at 0.2 time units between snapshots, the one-step map in 200 POD
coordinates is not learnable forward in time from about 1,800 samples by
these models. They fit the training interval (larger models fit it
better) and lose to repeating the last state immediately after it. The
twin runs show the true map is nearly deterministic, so the limit is the
amount and spacing of data relative to the dimension of the state, not
the flow's predictability.
