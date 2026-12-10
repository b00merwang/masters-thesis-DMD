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
