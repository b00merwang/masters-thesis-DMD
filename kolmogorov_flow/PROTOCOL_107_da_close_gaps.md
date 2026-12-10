# Code 107: closing the remaining weaknesses of the data-assimilation result (pre-registered; committed before
# part A runs, before run 7 exists and before run 6 has been read)

Supersedes PROTOCOL_106 part 2 (run 6 is not read by Code 106b, which is now a stub). Part 1 of Code 106 stands.

Weaknesses addressed:
1. The filters used only the 20-step-trained models, but between readings they mostly need short forecasts.
   -> add the one-step Koopman model (Code 90) in an exact KF and the one-step snapshot NN (Code 77) in an EnKF.
2. Only one ensemble-filter type. -> add a deterministic ensemble transform Kalman filter (ETKF, symmetric square root)
   for both NNs. The 200-member NN EnKF (Code 106) is also kept.
3. Simulated Gaussian sensor noise only. -> add heavy-tailed noise (Student t, 3 degrees of freedom, same standard
   deviation) that the filters do not know about (they still assume Gaussian noise).
4. A single fresh test run. -> two new independent runs: run 6 (Code 106 pipeline, start step 160000) and run 7
   (start step 180000, Code 62 save, unused, before the old test block), both stopped at 5,251 saves, first 250
   discarded, filter spin-up 250; each read once, by part B only.
Not addressed (stated as limitations): other flows and Reynolds numbers; real sensors.

## Part A (runs 3 and 4; kolmogorov_flow_107_da_close_gaps.m)
Variants: Koopman KF (20-step model) | NN EnKF (20-step NN) | Koopman EnKF (20-step) | global DMD KF | static held |
static decaying | NN EnKF N = 200 (configuration 1 only) | Koopman KF (one-step model) | NN EnKF (one-step NN) |
NN ETKF (20-step NN) | NN ETKF (one-step NN).
Configurations 1-6 as Code 106, plus 7: 4x4 grid, every 25 saves, heavy-tailed noise (settings of configuration 1).
Tuning on run-3 saves 251-2000 for configurations 1-4 (alpha in {0.5, 1, 2, 4}; ensemble filters also inflation in
{1.0, 1.05, 1.1}); configurations 5-7 reuse configuration 1. Decay curves rho refitted on run 3 per configuration.
Pre-registered selection on run 3, configuration 1: the Koopman side is the better of {Koopman KF 20-step,
Koopman KF one-step}; the NN side is the best of {NN EnKF 20-step, NN EnKF N = 200, NN EnKF one-step, NN ETKF 20-step,
NN ETKF one-step}. Run 4 is reported for all configurations; no rule.

## Part B (runs 6 and 7; kolmogorov_flow_107b_da_final.m, run once by run_pipeline_107.sh after both runs exist)
Configuration 1 (4x4 grid, every 5 time units, 10% Gaussian noise), selected Koopman vs selected NN filter:
- Claim 1: Koopman filter beats the decaying static estimate (gain > 1%, 95% block-bootstrap interval above 0)
  on run 6 AND on run 7.
- Claim 2: Koopman filter beats the selected NN filter (same test) on run 6 AND on run 7.
A claim that fails on either run is reported as failed. All other configurations reported without rules.

## Stopped (2026-12-10 16:31, by choice)
Stopped by Brandon before any result: the thesis stays focused on forecasting and data assimilation becomes future work.
At the stop, part A had finished tuning configuration 1 on run 3 only (printed in log_107.txt; no run-4 scores, no
setup file written). Runs 6 and 7 were being generated (1,660 and 1,080 saves) and were never read. Code 107b never
ran. Nothing from runs 6 and 7 has been looked at, so both remain untouched for any future test.
