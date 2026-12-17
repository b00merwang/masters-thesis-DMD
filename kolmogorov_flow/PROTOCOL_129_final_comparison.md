# Code 129 protocol: sealed final comparison on runs 8 and 9

Status: **APPROVED** by Brandon (2026-12-17). Frozen code: `kolmogorov_flow_129_final_comparison.m` at commit
**e9315e5**. Runs 8 and 9 had not been read by any code when this was committed (PROTOCOL_128).

## Data

- Training: runs 1, 2, 10, 11 (first 250 saves of each discarded). Selection hold-out: the last 1000 saves of run 2,
  as in every earlier code; final fits use all training data.
- POD basis: the Code 71 rank-200 basis (runs 1-2 without the hold-out), unchanged, so the basis is not refitted.
- Test: runs 8 and 9, first 250 saves discarded, origins every 20 saves with at least 80 saves left, H = 80
  (16 time units). Scored once.

## Models (every one fitted on the same training data)

| # | Model | Fixed settings | Chosen on the hold-out |
|---|---|---|---|
| 1 | Persistence | - | - |
| 2 | Climatology (training mean) | - | - |
| 3 | Global DMD, rank 200 | ridge 1e-6 x mean diagonal | - |
| 4 | Analog forecaster | forecast = mean future of the k nearest training states (energy-weighted distance) | k in {1, 5, 20} |
| 5 | Snapshot NN (Code 103 design) | 5 lags, 256 tanh, 20-step loss, 5 seeds, same epochs | retrained |
| 6 | EDMD with NN (Code 98 design) | 4 x 200 GELU, 20-step loss, 5 seeds | retrained; K^h (Code 123 showed reprojection hurts it) |
| 7 | Random-feature EDMD, thesis version | standardized inputs, N = 5000, K^h | - |
| 8 | Random-feature EDMD, final version | energy-weighted inputs, N = 10000 | ridge in {1e-7, 1e-6, 1e-5} x mean diagonal; forecast rule in {K^h, clipped reprojection, relaxed beta = 0.1}: the one with the lowest hold-out Q40 is the **final model** |

Fairness: every retrainable model gets the same extra data (runs 10, 11); each gets the same hold-out selection
budget (at most 3 settings), except the neural networks, which are retrained with their earlier chosen settings
(their earlier searches: Codes 77, 90, 98). Tuning rounds per family over the whole thesis are reported.

## Scores and decisions

Per-origin Q40 (pooled h = 1..40, with truncation), Q20, the error curve to h = 80, useful horizon (pooled error
reaching climatology), runaways (error > 2 at any h). Runs 8 and 9 pooled; 95% block bootstrap (blocks of 5,
10,000 resamples, rng(1)).

- **C1 (main):** the final model vs each of models 1-7 on Q40: "better" if lower by more than 1% with the interval
  below 0. Reported for all seven; Q20 likewise.
- **C2:** final model vs model 7 (thesis version): how much the thesis model improved, with interval.
- **C3:** the three forecast rules of model 8 against each other on Q40 (description; the final model was chosen
  on the hold-out, so these are not new decisions).
- **C4 (not a bad model):** the final model passes if (a) it beats persistence and climatology at every h <= 80;
  (b) its forecast kinetic-energy spectrum at h = 20 and 40 is reported against the truth, with the ratio of
  forecast to true energy in the highest 25% of resolved wavenumbers; (c) a free run of 5000 steps (1000 time
  units) from a training state keeps mean kinetic energy within 10% of the training mean (a linear K^h forecast is
  expected to fail this and is reported as such).
- **C5:** gap to the twin-experiment bound: error at t = 1, 2, 4, 8 vs T200 (Code 122, run 3; reference only).

## Cost (PROTOCOL_128 addendum)

Training wall-clock time for every model as fitted here (including the neural networks), forecast time per 20 steps,
parameters, peak memory, asymptotic cost; measured with no other job running.

## Implementation details fixed with the approval

- Selection budget for model 8 is sequential: ridge chosen with K^h (3 settings), then the forecast rule at that
  ridge (3 settings). Analog: 3 settings of k. Hold-out score: Q40 in POD coordinates, origins every 20 saves.
- Normalization (mean, standard deviation, energy weights, clip ranges) from the training data of each stage
  (selection: without the hold-out; final: all of runs 1, 2, 10, 11).
- All forecasts are batched over origins (same arithmetic, faster). Ensembles: mean of 5 seeds' state forecasts.
- C4b uses 20 evenly spaced origins of run 8; C4c uses seed 1 of the final model from training state run 1 save 1001.
- **Dry run first:** with environment variable C129_DRY=1 the same script runs with tiny models (N = 300, one
  epoch, 2 seeds) on development runs 6 and 7 instead of 8 and 9, into `long_129_dry`. It exists only to catch
  crashes; its numbers are not results. The real run starts only if the dry run finishes.
