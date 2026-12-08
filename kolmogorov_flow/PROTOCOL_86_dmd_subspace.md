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

## Outcome (recorded after the run)

Run 2026-12-08 (`long_86/console.txt`). Training-only DMD basis cond(W) = 8.96;
both subspaces have 100 coordinates.

Holdout (ratio to persistence):

| subspace | 1 step | 5 steps | 10 steps | 20 steps |
|---|---|---|---|---|
| POD-100 | 1.164 | 0.887 | 0.929 | 0.906 |
| **DMD-100** | 1.458 | 0.900 | 0.916 | **0.892** |

DMD-100 is 1.6% below POD-100 at 20 steps: **passes the rule**.

Run 3 (235 origins):

| model | Q at 1 | Q at 5 | Q at 10 | Q at 20 | beats persistence |
|---|---|---|---|---|---|
| NN alone, POD-100 | 0.1251 | 0.2255 | 0.3327 | 0.4401 | 206 |
| **NN alone, DMD-100** | 0.1416 | 0.2358 | 0.3348 | **0.4328** | 212 |
| Projection floor, POD-100 | 0.1128 | 0.1129 | 0.1127 | 0.1125 | – |
| Projection floor, DMD-100 | 0.1286 | 0.1293 | 0.1292 | 0.1290 | – |
| Persistence | 0.1049 | 0.2708 | 0.3882 | 0.5106 | – |

DMD-100 below POD-100 at 147 of 235 origins (20 steps). Reference: rank-200
NN alone 0.4405.

Reading, as stated in advance: confirmed on both holdout and run 3. A subspace
chosen by DMD's dynamics (persistent amplitude) forecasts better at 20 steps
than the energy-optimal POD subspace of the same size, despite a higher
projection floor (0.129 vs 0.113) and worse short-horizon error. At 20 steps
the 100-mode DMD subspace is also below the full rank-200 POD model (0.4328 vs
0.4405). DMD's dynamics pick the modes that matter for long forecasts.
