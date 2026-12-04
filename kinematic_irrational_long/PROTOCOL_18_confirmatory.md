# Code 18 protocol: confirmatory test of the state-conditioned One-step ensemble

Written and committed before Code 18 was run and before any of its test
data was generated. Any later change runs under a new code number and is
reported as a deviation.

## Why

In Code 17 the state-conditioned One-step ensemble was the only operator
forecaster to beat field persistence at all four fresh origins, but it was
a secondary row: the pre-declared primary (Recursive-5 ensemble) failed.
Code 18 tests the One-step ensemble as the primary on new data.

## Fixed in advance

- **Models:** the ten Code 17 checkpoints in
  `state_17/kinematic_irrational_long_17_state_models.mat`, unchanged. No
  training, refitting or selection.
- **Data:** the analytic flow, generated as in Codes 16–17. Origins
  t = 40, 42, …, 54 (eight origins), 59 steps each, 29 context snapshots.
  The first observed time is 39.42, after Code 17's last time (37.18).
- **Integrity check:** before scoring, reproduce Code 17's fresh-test
  metrics for every method at t = 30–36.

## Primary hypothesis and criterion

The state-conditioned One-step ensemble forecasts fields better than field
persistence over 59 steps. It is confirmed only if **both** hold:

1. its mean relative field error over the eight origins is below that of
   field persistence; and
2. it beats persistence at **at least 6 of the 8** origins.

## Also reported, not part of the criterion

All Code 17 rows (seed means, the Recursive-5 ensemble, the
operator-history NN, frozen DMD, fitting-mean operator, delay-5 state
refit reference, actual operators), operator and spectral errors, the
cumulative horizons 1, 5, 10, 20, 35, 59, and the per-origin table. The
same comparisons as in Code 17.

The test is run once and every result is reported.
