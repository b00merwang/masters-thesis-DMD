# Code 19 protocol: snapshot NN + exact refit on the irrational flow

Written and committed before Code 19 was run and before its test data was
generated. Any later change runs under a new code number.

## Question

The snapshot NN + refit beat persistence on the Kolmogorov untouched test
(Code 74). Does the same model work on the irrational flow, where the
state-input operator NN was confirmed (Code 18)?

## Model (fixed in advance, as Kolmogorov Code 73)

- Input [u_t; u_{t−1}], u = (b − m0)/bs with mean and std over fitting
  snapshots 1:last_fit_snapshot (4 numbers). Output u_{t+1} = u_t + NN.
- One tanh layer, width 256, zero-initialized output, one-step squared
  loss, l2 = 1e-6, exactly 50 L-BFGS (strong-Wolfe) iterations, seeds 1–5,
  ensemble average. Trained on fitting snapshots only. No validation-based
  selection and no tuning.
- Forecast: the NN is fed its own predictions; each predicted snapshot is
  appended to the w = 5 window and the 2×2 operator is refit by least
  squares (the Code 16–18 refit rule); the state is advanced by the refit
  operators. Field error over 59 steps as in Code 18.

## Data

- Integrity check: reproduce Code 18's metrics at t = 40–54.
- Fresh test: origins t = 60, 62, …, 74 (eight origins), 59 steps, 29
  context snapshots, generated as in Codes 16–18. First observed time 59.42,
  after Code 18's last time (55.18).
- t = 40–54 results for the snapshot NN are reported separately, labelled
  as previously examined data.

## Primary criterion

Confirmed only if, on t = 60–74, the snapshot NN's mean relative field
error is below field persistence's **and** it beats persistence at **at
least 6 of 8** origins.

## Also reported

All Code 18 rows on the fresh origins (state-input NN ensembles, history
NN, frozen DMD, fitting-mean operator, delay-5 refit reference, actual
operators), the per-origin table, and cumulative horizons 1, 5, 10, 20,
35, 59 for the snapshot NN.

The test is run once and every result is reported.

## Outcome (recorded after the run)

Run 2026-12-05 (`snapshot_19/console.txt`). Code 18 metrics reproduced
exactly (0 relative difference). Fresh data t = 59.42–75.18.

**Confirmed.** Mean relative field error over 59 steps, origins t = 60–74:

| method | field error | beats persistence |
|---|---|---|
| Snapshot NN + refit (Code 19) | **0.077** | **8 / 8** |
| State-input NN One-step ensemble (Code 17 models) | 0.227 | 8 / 8 |
| Operator-history NN Recursive-5 ensemble (Code 10) | 1.50 | 3 / 8 |
| Frozen DMD | 7.82 | 2 / 8 |
| Field persistence | 0.528 | – |
| Delay-5 refit reference / actual operators | 0.061 | 8 / 8 |

The snapshot NN is close to the floor set by the actual operators (0.061)
and about three times better than the state-input operator NN. On the
previously examined origins t = 40–54 (reported separately) it scores
0.022–0.116 against 0.089–0.291 for the state-input NN.
