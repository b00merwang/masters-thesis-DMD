# Code 106: covering the bases for the Koopman Kalman filter result (pre-registered, committed before running
# and before run 6 exists)

Code 105 found the Koopman KF beats the static sensor-only estimate when readings are rare (6.4% at every 25 saves,
16 sensors), but the static estimate was held fixed between readings, so part of the gain could be relaxation toward
the mean. Run 4 has also been used six times. This test closes both gaps and checks robustness.

## Part 1 (runs 3 and 4; script kolmogorov_flow_106_da_robustness.m)
All models, filters and tuned settings exactly as Code 105 (alpha and inflation taken from long_105 results; no
retuning). New:
1. Decaying static baseline (strongest no-dynamics estimate): the held static estimate shrunk toward the training
   mean by a factor rho(tau) for each time tau since the last reading, rho fitted by least squares on run-3 saves
   251-2000, clipped to [0, 1]. One rho curve per configuration.
2. Configurations: (1) 4x4 grid, every 25 saves, 10% noise [primary]; (2) 8x8 grid, every 25; (3) 4x4, every 10;
   (4) 8x8, every 10; (5) 16 random points (rng(3)), every 25; (6) 4x4, every 25, 20% noise.
   Configurations 5 and 6 reuse the settings tuned for configuration 1.
3. NN EnKF with 200 members (configuration 1 only), to check the NN baseline is not limited by ensemble size.
Reported for each configuration on run 4 (saves 251-end): all filters; Koopman KF vs decaying static and vs NN EnKF
with block-bootstrap intervals (as Code 104). No decision rule in part 1; run 4 is not independent any more.

## Part 2 (run 6; script kolmogorov_flow_106b_da_run6.m, run once by run_pipeline_106.sh)
Run 6: new independent run, generated after this commit, exactly as run 5 (Code 100) but from Code 62 step 160000
(diff_ext_run/diablo.saved.0160000, between the run-4 and run-5 starts, unused by runs 1-5); stopped at 5,251 saves;
first 250 saves discarded; filter spin-up 250 saves as before. Nothing is read from run 6 before part 2.
All settings fixed: Code 105 tuning, part-1 rho curves.

Claims, decided on run 6, configuration 1 (4x4 grid, every 5 time units, 10% noise):
- Claim 1: the Koopman KF beats the decaying static estimate: gain > 1% and 95% interval above 0.
- Claim 2: the Koopman KF beats the NN EnKF (N = 100): gain > 1% and 95% interval above 0.
A claim that fails is reported as failed. All other configurations on run 6 are reported without rules.

## Part 1 outcome (2026-12-10, runs 3-4; run 6 still being generated, unread)
Run 4, E_all; gains of the Koopman KF with 95% block-bootstrap intervals:
| Configuration | Koopman KF | NN EnKF | Static held | Static decaying | vs decaying static | vs NN EnKF |
|---|---|---|---|---|---|---|
| 4x4, every 25 (primary) | 0.635 | 0.657 | 0.678 | 0.659 | 3.6% [2.7, 4.6] | 3.4% [2.3, 4.4] |
| 8x8, every 25 | 0.587 | 0.599 | 0.667 | 0.628 | 6.5% [5.4, 7.7] | 2.0% [1.0, 2.9] |
| 4x4, every 10 | 0.539 | 0.628 | 0.544 | 0.539 | 0.1% [-0.4, 0.8] | 14.2% [12.4, 16.0] |
| 8x8, every 10 | 0.426 | 0.487 | 0.450 | 0.440 | 3.0% [2.4, 3.6] | 12.4% [11.3, 13.4] |
| 16 random, every 25 | 0.633 | 0.657 | 0.675 | 0.661 | 4.1% [3.1, 5.0] | 3.6% [2.6, 4.8] |
| 4x4, every 25, 20% noise | 0.637 | 0.659 | 0.678 | 0.661 | 3.6% [2.7, 4.6] | 3.3% [2.4, 4.2] |
NN EnKF with 200 members (primary configuration): 0.648 (vs 0.657 with 100), still behind the Koopman KF (0.635).
Reading: the decaying baseline removes about 40% of the Code 105 gain over the static estimate (6.4% -> 3.6% in the
primary configuration), but a gain remains in 5 of 6 configurations; the exception is 16 sensors read every
2 time units (tie). The ordering is unchanged by sensor layout, noise level and ensemble size.

## Part 2 status
Superseded by Code 107 before run 6 was read; Code 107 was then stopped by choice (see PROTOCOL_107). Run 6 was never read.
