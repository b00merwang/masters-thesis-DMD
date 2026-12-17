# Code 126 protocol: a stable re-lifted forecast, and are we limited by data or by features?

Written and committed before `kolmogorov_flow_126_stable_relift_and_scaling.m` is run. Goal (Brandon): forecast the
state accurately and for longer. Code 125 found that the re-lifted random-feature model (Code 123 best) blows up on a
few starts beyond 4-8 time units. Code 122 found that the exact equations started from the same 200 modes are about
three times more accurate already at one time unit.

## Part 1: stabilizing the re-lifted forecast (no training)

Model: random-feature EDMD, rank 200, N = 5000, energy-weighted inputs, seeds 1-5 (mean of the five), re-lifted at
every step. After each step the standardized POD state u is passed through one of:
- **R**: nothing (Code 123/125 reference);
- **clip**: each coordinate clipped to its training range [min u_i, max u_i];
- **cap**: if the energy norm ||pre .* u|| exceeds its training maximum, u is scaled back to that maximum.
K^h (no re-lifting) is reported as a second reference.

Selection on the run-2 hold-out (fits on runs 1-2 without its last 1000 saves; origins every 20 saves; H = 40): the
lower Q40 of clip and cap (ties within 1%: clip).

Test (final fits on all of runs 1-2), H = 80 saves (16 time units); origins every 40 saves on runs 3, 4, every 20 on
runs 6, 7. Per-origin Q40 (pooled h = 1..40, with truncation), Q20, the useful horizon h* (pooled error at h reaching
climatology), and **blow-ups**: origins whose relative error exceeds 1 at any h <= 80.
- Chosen stabilizer S vs R, per-origin Q40, 95% block bootstrap (blocks of 5, 10,000 resamples, rng(1)): "helps" if
  better by more than 1% with the interval below 0 on runs 3 and 4; "hurts" if worse by more than 1% with the interval
  above 0 on both; otherwise "tie". Runs 6+7 pooled: "confirmed" if the interval lies below 0.
- **Stable**: S has zero blow-ups on runs 3, 4, 6, 7.
- Guard: S may not lose the short-range gain: its Q20 within 1% of R's on runs 3 and 4.
S is adopted as the new best model if it is stable and passes the guard, whatever the Q40 verdict.

## Part 2: data or features? (no training beyond least squares)

The adopted model of Part 1 (S if adopted, otherwise R), forecast H = 20, origins every 20 saves (as Code 123):
- **half data**: fitted on the first half of run 1 and the first half of run 2 (normalization kept from the full data);
- **N = 2500** and **N = 10000** features, full data, same scale 0.25 and ridge 1e-6 x mean diagonal;
- **full**: N = 5000, full data (reference).
Per-origin Q20 against full, same bootstrap. Reading, fixed now:
- "data-limited" if half data is worse than full by more than 2% with the interval above 0 on runs 3 and 4 (halving the
  data costs accuracy, so more data would likely help);
- "feature-limited" if N = 10000 is better than full by more than 1% with the interval below 0 on runs 3 and 4;
- runs 6+7 pooled reported for both. N = 2500 is description only (the size curve).
Caveat fixed now: the ridge is not re-tuned for N = 10000 or half data.
