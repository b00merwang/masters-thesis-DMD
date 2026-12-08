# Code 86 protocol: DMD-selected subspace versus POD subspace of the same size

Written and committed before the run (queued behind Code 85). Validation only
(run 3); run 4 is not read.

## Question

Exact DMD compresses with POD and only rotates within the POD subspace (so
fixed DMD coordinates tie with POD, Code 80). Does a *smaller* subspace chosen
by DMD's dynamics forecast better than the POD subspace of the same size,
despite POD being energy-optimal?

## Subspaces (both of size about 100, inside the rank-200 Code 71 POD space)

- **POD-100:** the 100 rank-200 POD coordinates with the largest training
  variance; reconstruction keeps them and zeroes the rest.
- **DMD-100:** a real DMD basis W built as in Code 80 (eigenvectors of one
  global piDMD operator, complex pairs as real and imaginary columns), but
  fitted on runs 1–2 without the holdout so the holdout stays clean, coordinates
  z = W⁻¹ x̃. Units (a real mode, or a complex pair taken together) are ranked
  by persistent amplitude s = mean_train(z²) · |λ|^40 (energy remaining after
  20 steps) and added in that order while the total stays ≤ 100.
  Reconstruction x̃ ≈ W_S z_S (oblique projection).

Each subspace's own projection floor (field error of reconstruction alone) is
reported.

## Model

The Code 84 snapshot NN on each subspace's standardized coordinates: d = 5
input states, width 256, zero-initialized residual output, l2 = 1e-6, exactly
50 L-BFGS iterations, seeds 1–5, ensemble; NN-alone forecast mapped back to
the field. No tuning.

## Scoring

1. Holdout (train on runs 1–2 without the last 1,000 saves of run 2):
   free-run field error at 1, 5, 10, 20 steps, including each subspace's
   truncation, relative to persistence.
2. Run 3 (retrained on all of runs 1–2): standard_Q at 1, 5, 10, 20 steps on
   the 235 Code 73 origins, wins over persistence, per-origin comparison.
   Reference: rank-200 NN alone (Code 84, 0.4405).

## Reading (stated in advance)

If DMD-100 is more than 1% below POD-100 at 20 steps on the holdout, and also
below on run 3, DMD's dynamics pick a better forecasting subspace than energy
does. Otherwise POD is already the right compression.
