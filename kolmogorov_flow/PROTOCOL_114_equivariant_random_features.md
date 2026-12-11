# Code 114: shift-equivariant random-feature DMD (pre-registered, committed before the run)

**Motivation.** Code 110: untrained random features (N = 5000, ridge) gave the best forecasts, 2.5% better than the
learned 20-step Koopman model and the 20-step NN on runs 3 and 4. But those features ignore the flow's z-translation
symmetry, which piDMD uses for the window and global DMD operators; their K is a dense 5200 x 5200 matrix fitted
from a few hundred independent states (Code 70 diagnosis). Literature check: notes/literature_equivariant_dmd_2026-12-11.md.

**Method (all DMD, no network training).**
- Coordinates: the 200 POD coefficients in 9 z-wavenumber blocks k = 0..8 (k = 0 real, k >= 1 complex a_k);
  a z-shift by phi multiplies a_k by exp(-i k phi).
- Phase factor p = r / sqrt(|r|^2 + eps^2), r = leading k = 1 coefficient (scaled to unit rms); p has charge 1
  and is smooth (r is often small: |r| < 0.1 rms in 8% of training snapshots).
- Invariant input u: the k = 0 block and the aligned coefficients a_k conj(p)^k (k >= 1), standardised.
- Features: charge 0: sigma(W u + b) (real); charge k: p^k sigma(W_k u + b_k) (complex). sigma = tanh or random
  Fourier, as Code 110. Budget N real dimensions split by block size (lifted dimension 200 + N, as Code 110).
- K block-diagonal: one complex ridge least-squares fit per wavenumber, K_k = A_k (G_k + lam mean(diag G_k) I)^-1.
  This is piDMD's structure in lifted coordinates. Forecast by matrix powers per block, five-seed average.
- Smoke test (done, committed with this protocol): lifted coordinates equivariant to 1.4e-15, forecast of a shifted
  state equals the shifted forecast to 4.6e-15; one Gram at N = 20000 takes 13 s.

**Selection (as Code 110, plus eps).** For each N in {1000, 2000, 5000, 10000, 20000}: type {tanh, fourier} x scale
{0.1, 0.25, 0.5} x eps {0.1, 0.3} x ridge {1e-6, 1e-4, 1e-3, 1e-2}, seeds 1-2, fitted on runs 1-2 without the last
1000 saves of run 2, chosen on that holdout. Final models: five seeds on all of runs 1-2.

**Comparators.** Random features N = 5000 at Code 110's selected setting (fourier, 0.25, ridge 1e-6), refitted in
double precision; learned 20-step Koopman model (Code 98); 20-step snapshot NN (Code 103); persistence.
Ablation: the same equivariant features (N = 5000, selected setting) with one unconstrained real K.

**Scoring.** 20-step standard_Q against the actual field, origins every 20 saves, block bootstrap (blocks of 5), as
Code 110. Primary: runs 3 and 4. Fresh check: runs 6 and 7 (never read before; same binary and input file as run 5;
first 250 saves discarded; about 38 origins, pooled). Run 5 not used.

**Decision (primary: equivariant N = 5000 vs random N = 5000, runs 3 and 4).**
- "equivariant beats random": equivariant better by > 1% with interval below 0 on both runs
- "random beats equivariant": random better by > 1% with interval above 0 on both runs
- otherwise "tie".
Reported without rules: all sizes, comparisons with the learned Koopman model and NN, the ablation, runs 6+7,
operator size (parameters).

## Outcome (2026-12-11, run once)

Holdout selection (run-2 hold-out ratio; Code 110 for comparison: random N = 5000 0.8716, N = 8000 0.8675):
N = 1000 0.9071 (tanh, 0.5, eps 0.1, ridge 1e-2); 2000 0.9021 (same); 5000 0.8942 (fourier, 0.5, eps 0.3, 1e-4);
10000 0.8776 (tanh, 0.1, eps 0.3, 1e-6); 20000 0.8625 (fourier, 0.25, eps 0.3, 1e-6). All final models stable (max |eig| <= 0.999999).

| 20-step standard_Q | Run 3 | Run 4 | Run 6 | Run 7 |
|---|---|---|---|---|
| Learned dictionary, 20-step loss (Code 98) | 0.4250 | 0.4866 | 0.3926 | 0.4848 |
| Snapshot NN, 20-step loss (Code 103) | 0.4246 | 0.4846 | 0.3921 | 0.4903 |
| Random features N = 5000 (Code 110 setting, double) | **0.4145** | **0.4741** | **0.3813** | 0.4855 |
| Equivariant features N = 5000, unconstrained K (ablation) | 0.4359 | 0.4937 | 0.4033 | 0.4991 |
| Equivariant, block-diagonal K, N = 1000 | 0.4571 | 0.5117 | 0.4252 | 0.5238 |
| N = 2000 | 0.4519 | 0.5058 | 0.4218 | 0.5195 |
| N = 5000 | 0.4523 | 0.5058 | 0.4197 | 0.5196 |
| N = 10000 | 0.4570 | 0.5023 | 0.4291 | 0.5202 |
| N = 20000 | 0.4518 | 0.4917 | 0.4234 | 0.5149 |
| Persistence | 0.5106 | 0.5712 | 0.4755 | 0.5886 |

Equivariant N = 5000 vs random N = 5000: +9.0% [+7.7, +10.2] (run 3), +6.9% [+5.7, +8.2] (run 4);
runs 6+7 pooled (37 origins) +9.9% [+7.3, +13.6]. Vs learned Koopman +6.4% / +4.1%; vs NN +6.2% / +4.2%.
Block-diagonal vs unconstrained K (same features): +3.6% [+2.5, +4.6] (run 3), +2.3% [+0.8, +3.8] (run 4).
Operator size at N = 5000: 1.9 million real parameters (block-diagonal) vs 27 million (unconstrained).

**Decision (pre-registered, runs 3 and 4): "random features (N = 5000) beat equivariant features (N = 5000)".**
The idea failed: worse on every run, at every size, and both parts (the invariant features and the block constraint) hurt.

## Post-hoc diagnosis (not part of the rule)
The block constraint should cost nothing if the flow were z-shift symmetric; it cost 2-4% on four independent runs.
Reading the forcing (diablo_matlab/original_fortran/periodic.f, random-phase line used by diablo_randphase):
omega_22 <- omega_22 + alpha * rho, rho = exp(i theta), theta uniform on (-pi/50, pi/50). The kick points along an
almost fixed direction (near the real axis), so it pins the phase of the forced (2,2) mode. Measured over 150 saves per run:
phase mean -0.002 / 0.004 / 0.015 rad, std 0.142 / 0.136 / 0.162 rad, range within +-0.43 rad (runs 1, 3, 6); |omega_22|^2 = 2.500.
So the forcing sits at a fixed place, as in classic Kolmogorov flow: the flow is NOT symmetric under z-shifts (only under a
half-domain shift, and under diagonal x-z shifts that the POD-in-x basis cannot express). The design assumed a symmetry the
data do not have. Consequences: (1) Code 114's negative result is explained; (2) piDMD's shift-equivariance (window and global
DMD) is an approximation for this flow -- harmless for the linear fit (global piDMD 0.4692 vs unconstrained 0.4695, Codes 87, 90)
but harmful once nonlinear features can exploit the fixed forcing position.

## By-product: fresh confirmation of Code 110 on runs 6+7 (never read before; post hoc, descriptive)
Random features N = 5000 vs learned 20-step Koopman: -2.0% [-3.1, -0.3]; vs 20-step NN: -2.5% [-4.2, -0.5];
learned Koopman vs NN: -0.6% [-2.3, +0.9] (tie). Same direction and size as runs 3 and 4.
