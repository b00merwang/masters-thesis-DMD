# Literature notes: Koopman / latent models for data assimilation (2026-12-10)

## Closest: Deep Koopman Sensing (Somasekharan, Cao, Pan; arXiv:2609.15762, Sept 2026)
- Task: reconstruct full flow fields from 16 sparse noisy point sensors, sequentially (state estimation).
- Model: conv autoencoder (latent r = 32) + parameter-conditioned linear latent generator
  A = Q - Q' - diag(d.^2), K = exp(A dt), so ||K|| <= 1 by construction. Baselines: MLP and xLSTM latent maps
  (same autoencoder), parametric DMD on POD.
- Training: one-step loss (multi-step T = 2, 4, 8 as ablation). Each model trained once; no seed variance.
- Filter: EKF through the nonlinear decoder (observation h = sampling o decoder); EnKF (20 members) as ablation.
  Covariances fixed for all models (q = 1e-4, P0 = I), not tuned per model. Assimilation at every step.
- Benchmarks: Burgers, 2D cylinder, 2D dambreak, 3D sphere (Re up to ~990); not characterised as turbulent/chaotic.
- Findings: MLP best open-loop on 3 of 4; Koopman lowest DA error on all 4 under EKF; under EnKF nonlinear models
  recover and xLSTM beats Koopman on the sphere. Argument: constant non-expansive Jacobian (||F|| = 1) vs MLP/xLSTM
  Jacobians up to 2-9.
- Their stated limits: confound of parameterisation vs linearity; no tuning; single runs; decoder error irreducible.
- Not covered: turbulence/chaos, measurements sparse in time, sensor-only baselines (linear stochastic estimation is
  mentioned in the introduction but not evaluated).

## Özalp, Nóvoa, Magri (arXiv:2508.08729, 2025): DA-CAE-ESN
- Conv autoencoder + echo state network + EnKF (50 members) on Kuramoto-Sivashinsky and Kolmogorov flow
  (48x48, quasi-periodic Re 30 and chaotic Re 34, 144 sensors every 1 time unit in the chaotic case).
- Only baseline: the same model without assimilation. No linear/Koopman model, no sensor-only baseline.
- Chaotic case initialised from a full noisy snapshot; inflation 1.05-1.1; not extensively tuned.

## Cleary, Wang, Zaki (arXiv:2512.15470, 2026): latent-space variational DA in 2D turbulence
- Kolmogorov flow Re 40, 100, 400; 8x8 coarse vorticity sensors; adjoint (4D-Var-type) optimisation of an initial
  latent vector, time marching with the full Navier-Stokes solver. No latent dynamics model, no Koopman, no Kalman.
- Large gains over interpolation and super-resolution initial guesses; synthetic data only.

## Falconer, Lloyd, Santitissadeekorn (arXiv:2405.02166, 2024): KAE-EnKF
- Koopman autoencoder + EnKF tracking latent state and time-varying eigenvalues; synthetic rotations and a pendulum
  video. No turbulent or chaotic flows.

## Others seen (not read in full)
- Koopman observer form + steady-state Kalman filter + sensor placement for airfoil wakes (arXiv:2303.12260).
- KODA (arXiv:2409.19518), CGKN (arXiv:2507.08749), LAE-EnKF (arXiv:2603.06752), LD-EnSF / LD-EnFF (Kolmogorov
  benchmark with latent ensemble score/flow filters), Frion et al. 2024 neural Koopman prior for DA (IEEE TSP).
- Shell-model EnKF and observation-interval effects in turbulence (Phys. Rev. E 113, 024208, 2026; arXiv:2507.15626).

## Where our Codes 104-107 sit
- Same question as Deep Koopman Sensing, on turbulent Kolmogorov flow.
- Differences that answer their stated limits: exact KF (state in dictionary, so no decoder linearisation);
  forecast-matched NN (Code 103); tuned covariances for every filter; EnKF and ETKF baselines incl. N = 200;
  one-step and 20-step models; sensor-only baselines (held and decaying); readings sparse in time; heavy-tailed
  noise; two fresh runs read once.
- New finding not in that paper: the linear advantage is about robustness when readings are frequent (sensors alone
  are as good as any filter) and about information when readings are rare (Codes 104-106).
