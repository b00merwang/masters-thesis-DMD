# Code 80 protocol: snapshot NN in fixed DMD coordinates

Written and committed before the run (queued behind Code 79). Validation
only (run 3); run 4 is not read. Option 2 of `notes/dmd_space_options.md`.

## Question

Does the snapshot NN forecast better when its states are amplitudes of fixed
DMD modes instead of POD coefficients?

## Coordinates

- One exact piDMD operator A (Code 71 rank-200 basis, block-diagonal) fitted
  by least squares on all consecutive pairs of runs 1–2.
- Eigendecomposition A = V Λ V⁻¹. Real basis W: for each complex pair, the
  real and imaginary parts of the eigenvector with positive imaginary
  eigenvalue part; for each real eigenvalue, its real eigenvector.
- DMD coordinates z = W⁻¹ x̃ ∈ R^200, standardized with the training mean
  and standard deviation. cond(W) and the eigenvalues are reported.

## Model and forecast

Code 77 NN with d = 5 (inputs [z_t; …; z_{t−4}], width 256, zero-initialized
residual output, l2 = 1e-6, exactly 50 L-BFGS iterations, seeds 1–5,
ensemble), trained on all of runs 1–2. Forecast: NN alone, fed its own
predictions, mapped back by x̃ = W z. No selection, no tuning.

## Scoring

Code 73/77 standard_Q at 1, 5, 10, 20 steps on the 235 run-3 origins; wins
over persistence; per-origin comparison with Code 77's NN alone at d = 5
(0.4405 at 20 steps), recomputed in the script.

## Reading (stated in advance)

- Below 0.4405 at 20 steps: DMD coordinates help the NN.
- Within about 1%: the change of basis does not matter (expected, since it
  is linear); the gain is the interpretable spectrum.
- Clearly above: the non-orthogonal DMD basis hurts (check cond(W)).
