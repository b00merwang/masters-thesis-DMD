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

## Outcome (recorded after the run, 2026-12-17)

Ran on the Mac in 111 minutes (one earlier launch crashed on a variable-name clash before computing anything).

### Part 1

Hold-out Q40: clip 0.4237, cap 0.4237 (tie) -> **clip** chosen.

| Pooled error at h = 20 / 40 / 80 | Run 3 | Run 4 | Run 6 | Run 7 |
|---|---|---|---|---|
| K^h | 0.504 / 0.568 / 0.633 | 0.573 / 0.649 / 0.712 | 0.458 / 0.536 / 0.614 | 0.574 / 0.756 / 0.861 |
| R (re-lifted) | 0.506 / 0.619 / 927 | 0.585 / 3.36 / 5.6e5 | 0.432 / 0.538 / 0.612 | 0.540 / 0.784 / 0.952 |
| clip | 0.506 / 0.617 / 0.687 | 0.580 / 0.700 / 0.769 | 0.432 / 0.538 / 0.611 | 0.540 / 0.785 / 0.953 |

Blow-ups (error > 1 at any h <= 80), runs 3 / 4 / 6 / 7: K^h 5 / 13 / 0 / 2; R 19 / 38 / 1 / 3; clip 17 / 33 / 1 / 3.
Q20 (runs 3, 4): K^h 0.3888, 0.4470; R 0.3674, 0.4292; clip 0.3673, 0.4269.

**Decisions:** clip vs R, Q40: run 3 -0.1% [-0.2, -0.0], run 4 -14.5% [-19.8, -0.1] -> **tie**; runs 6+7 -0.0% ->
not confirmed. **Stable: no** (17 / 33 / 1 / 3 blow-ups). Guard: met. **Adopted stabilizer: none** (Part 2 used R).

Reading: clipping removes the runaway (pooled error at h = 80 falls from 927 and 5.6e5 to 0.69 and 0.77), but the
pre-registered "blow-up" test was badly chosen: a single-step error above 1 also happens to forecasts that have simply
lost the flow without running away, and even K^h has 5-13 such origins on runs 3-4, so no model could pass it. Beyond
about six time units K^h is more accurate than either re-lifted forecast (h = 40: 0.568 vs 0.617 on run 3; 0.649 vs
0.700 on run 4); re-lifting is the better forecast up to about four time units.

### Part 2 (re-lifted, no stabilizer, H = 20)

| Q20 | Run 3 | Run 4 | Run 6 | Run 7 |
|---|---|---|---|---|
| full (N = 5000) | 0.3634 | 0.4268 | 0.3189 | 0.4013 |
| half data | 0.3922 | 0.4638 | 0.3605 | 0.4319 |
| N = 2500 | 0.3784 | 0.4441 | 0.3346 | 0.4238 |
| **N = 10000** | **0.3501** | **0.4176** | **0.3060** | **0.3999** |

- Half data vs full: +8.1% [+7.0, +9.3], +9.2% [+7.8, +11.2]; runs 6+7 +12.0% [+9.5, +16.2] -> **data-limited**.
- N = 10000 vs full: -3.9% [-4.5, -3.2], -2.7% [-3.4, -2.1]; runs 6+7 -3.0% [-5.2, -1.9] -> **feature-limited**.
- N = 2500 vs full: +4.2%, +4.0%; runs 6+7 +5.9% (size curve).

Reading: both levers still pay at 4 time units, and data more strongly: halving the training data costs 8-12%, while
doubling the features gains 3-4%. The ridge was not re-tuned for these variants, so both effects are conservative in
the sense that each variant used a ridge chosen for N = 5000 on full data.
