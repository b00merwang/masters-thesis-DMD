# Code 104: tracking Kolmogorov flow from sparse sensors — exact Koopman Kalman filter vs NN ensemble filter
(pre-registered, committed before the run)

Question: Somasekharan, Cao & Pan (2026, "Deep Koopman Sensing", arXiv:2609.15762) found that linear (Koopman)
latent models give lower data-assimilation error than nonlinear ones on Burgers, cylinder, dambreak and sphere
flows, although the nonlinear models forecast as well or better. Does this hold for turbulent Kolmogorov flow,
(i) with an exact Kalman filter (our dictionary contains the state, so sensors are exactly linear in psi) and
(ii) against a nonlinear NN that matches the Koopman model at forecasting (Code 103)?

## Truth and sensors
- Truth: the rank-200 POD state x_t of runs 3 and 4 (Code 71 basis), every save (dt = 0.2).
- Sensors: S point probes on a regular grid measuring both velocity components from the raw field files
  (so POD truncation acts as extra sensor error). S = 16 (4 x 4, primary) and S = 64 (8 x 8).
  Grid indices 32:64:256 (S = 16) and 16:32:256 (S = 64) in both directions.
- Sensor noise: Gaussian, sigma = 0.1 x rms velocity (from 500 training snapshots of runs 1-2), one fixed
  noise realisation per run and S (rng(7)), shared by all filters.
- Observations every 5 saves (1 time unit). Between observations the filters forecast.
- Observation operator in x: C = POD basis evaluated at the sensor points (linear). Observation-error covariance
  R = sigma^2 I + diag(truncation variance at each sensor), the latter from the same 500 training snapshots.

## Filters (all models fixed; no retraining)
1. Koopman KF (main): exact Kalman filter in psi = [enc(x); g(x)] (400), one filter per Code 98 seed, estimates
   averaged over the 5 seeds. Predict psi = K psi, P = K P K' + alpha Q_psi. Q_psi = covariance of one-step
   lifted residuals Psi_Y - K Psi_X on runs 1-2. Initial state: training mean of psi, P0 = training covariance.
2. NN EnKF (main baseline): stochastic (perturbed-observation) EnKF, N = 100 members, with the Code 103
   multi-step NN (5-net average, d = 5 lags; augmented state of 5 snapshots); model noise N(0, alpha Q_u),
   Q_u = covariance of one-step NN residuals on runs 1-2; multiplicative inflation tuned (below); initial members =
   random 5-snapshot windows from runs 1-2.
3. Koopman EnKF (ablation, exact vs ensemble filter): same EnKF settings, Koopman model, per seed, averaged.
4. Global DMD KF (linear, no learning): exact KF in x with Code 87 global DMD, Q from its residuals.
5. Static estimate (no dynamics): best linear estimate of x from the current sensors alone using the training
   mean and covariance, held fixed between observations.

## Tuning (development, run 3 only)
Per filter and S: model-noise scale alpha in {0.5, 1, 2, 4}; for the two EnKFs also inflation in {1.0, 1.05, 1.1}
(all 12 pairs). Chosen by the error on run-3 saves 251-2000.
Run 3 saves 2001-end are reported as a development check. Run 5 is not used.

## Score
E = sqrt( sum_t ||xhat_t - x_t||^2 / sum_t ||x_t - xbar||^2 ) over all evaluated saves (both at and between
observations); xbar = training mean, so the climatological mean scores 1. Also reported at observation times
and between them.

## Decision (run 4, saves 251-end, S = 16; run 4 never used for any assimilation choice)
g = (E_NN-EnKF - E_Koopman-KF) / E_NN-EnKF, 95% block bootstrap over time (blocks of 100 saves, 10,000, rng(1)).
- "Linear advantage holds on turbulence": g > 1% and interval above 0.
- "NN EnKF better": g < -1% and interval below 0.
- otherwise "tie".
Reported without separate rules: S = 64; Koopman EnKF vs Koopman KF; global DMD KF; static estimate.

## Disclosure (before the run)
A smoke test (first 300 saves of runs 3 and 4, alpha = 1, N = 50, inflation 1.02, no tuning) was run to check
the code. It touched the first 300 saves of run 4, of which the first 250 are spin-up and excluded from scoring.
After it, and before this commit, the EnKF ensemble was raised from 50 to 100 members and inflation added to the
tuning grid, because with N = 50 and fixed inflation the Koopman EnKF was clearly worse than the exact Koopman KF
on run 3 (ensemble sampling error), which would make the NN EnKF baseline unfairly weak.
