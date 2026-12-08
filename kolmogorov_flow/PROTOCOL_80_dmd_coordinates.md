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

## Outcome (recorded after the run)

Run 2026-12-07 (`long_80/console.txt`). Global piDMD eigenvalues have
|λ| between 0.845 and 0.9997 (all stable); cond(W) = 8.09.

| run 3, 235 origins | Q at 1 | Q at 5 | Q at 10 | Q at 20 | beats persistence |
|---|---|---|---|---|---|
| NN alone in fixed DMD coordinates, d = 5 | 0.1009 | 0.2371 | 0.3442 | 0.4442 | 224 |
| NN alone in POD coordinates, d = 5 (Code 77) | 0.0970 | 0.2319 | 0.3401 | 0.4405 | 227 |
| Persistence | 0.1049 | 0.2708 | 0.3882 | 0.5106 | – |

DMD coordinates below POD coordinates at 100 of 235 origins.

Reading, as stated in advance: within about 1% (0.8% higher at 20 steps),
so the change of basis does not matter; the gain is the interpretable
global spectrum (`long_80/long_80_basis.mat`). The DMD basis is well
conditioned, so it does not hurt either.
