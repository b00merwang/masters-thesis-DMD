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
