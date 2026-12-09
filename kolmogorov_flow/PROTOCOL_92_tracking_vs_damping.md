# Code 92 protocol: does the linear Koopman forecast track the flow, or damp toward the mean?

Written and committed before the run. Validation only (run 3); run 4 is not
read. No training: the Code 90 models (`long_90_models.mat`) and Code 77
networks are loaded unchanged.

## Question

In Code 90, B (lift once with the learned dictionary, then x̃_{t+h} = P K^h Ψ)
tied the d = 5 snapshot NN at 20 steps (0.4404 vs 0.4405). A pooled RMS error
rewards forecasts that relax toward the mean once the flow decorrelates, and
both B (eigenvalues inside the unit disc, five-seed average) and the snapshot
NN (long-run energy collapse) may gain from that. Code 92 separates tracking
from damping.

## Forecasts (run 3, the 235 Code 73 origins, 20 steps)

1. B, five-seed ensemble (as Code 90).
2. B, each seed alone (five forecasts; mean and range reported).
3. A, projected EDMD-DL, ensemble (reference).
4. Snapshot NN alone, d = 5 (reference).
5. **Damped persistence:** x̂_{t+h} = m̄ + γ^h (x̃_t − m̄), with m̄ the mean of
   runs 1–2 and γ the one-step least-squares factor on runs 1–2,
   γ = Σ⟨x̃_{t+1} − m̄, x̃_t − m̄⟩ / Σ‖x̃_t − m̄‖².
6. **Climatology:** x̂ = m̄ at every horizon.
7. Persistence.

## Metrics

- standard_Q at 1, 5, 10, 20 steps (pooled, as before) and the **per-step**
  error at each h = 1…20 (error at step h alone).
- **Anomaly correlation (ACC)** at each h, pooled over origins:
  ⟨x̂ − m̄, x̃ − m̄⟩ / (‖x̂ − m̄‖ ‖x̃ − m̄‖), in the POD space. ACC ignores
  amplitude, so damping cannot raise it.
- **Amplitude ratio** at each h: ‖x̂ − m̄‖ / ‖x̃ − m̄‖ (pooled RMS). Below 1
  means the forecast has damped.
- **Long run for B** (ensemble and seed 1), same 10 origins and steps
  101–1000 as Code 90: mean POD energy, its standard deviation, median
  variance ratio.

## Readings stated in advance

1. **Damping alone explains it** if damped persistence comes within 1% of B's
   20-step pooled Q (≤ 1.01 × B).
2. **B tracks the flow** if its ACC at 20 steps is at least the snapshot NN's
   minus 0.01 and above damped persistence's.
3. **Ensemble averaging is not the source** if the mean single-seed B is
   within 1% of the ensemble B at 20 steps.
4. Long run: report whether B relaxes toward the mean (energy well below the
   data's, variance ratio near 0).
