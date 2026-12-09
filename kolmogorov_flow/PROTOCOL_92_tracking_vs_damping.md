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

## Outcome (appended after the run, 2026-12-08)

γ = 0.99302 (γ²⁰ = 0.869).

| run 3 | pooled Q20 | step error at 20 | ACC at 5 | ACC at 20 | amplitude at 20 |
|---|---|---|---|---|---|
| B: linear K, ensemble | 0.4404 | 0.549 | 0.927 | 0.779 | 0.865 |
| A: projected, ensemble | 0.4656 | 0.605 | 0.928 | 0.767 | 1.041 |
| Snapshot NN alone, d = 5 | 0.4405 | 0.546 | 0.929 | 0.783 | 0.870 |
| Damped persistence | 0.4898 | 0.615 | 0.910 | 0.721 | 0.870 |
| Climatology | 0.8655 | 0.866 | – | – | 0 |
| Persistence | 0.5106 | 0.651 | 0.910 | 0.721 | 1.001 |

Single-seed B, pooled Q20: 0.4585, 0.4581, 0.4583, 0.4600, 0.4574
(mean 0.4585).

Long run (steps 101–1000): B ensemble mean energy 4.60e4 and B seed 1
4.56e4, against 1.48e5 for the data and 4.04e4 for the mean state alone;
median variance ratio 0.0003.

**Readings.**
1. **Damping alone does not explain B:** damped persistence, with the same
   amplitude loss at 20 steps (0.870), scores 0.490, 11% worse than B.
2. **B tracks the flow:** its ACC at 20 steps (0.779) is within 0.01 of the
   snapshot NN's (0.783) and well above damped persistence (0.721). B and the
   NN damp by the same amount (amplitude 0.865 vs 0.870); the tie is in
   pattern skill, not in extra damping.
3. **Ensemble averaging contributes:** single-seed B averages 0.4585, 4%
   worse than the ensemble, so this reading fails. Single-seed B still beats
   global DMD (0.4692) and the same-input d = 1 NN ensemble (0.4719). The d = 5
   NN is also a five-seed ensemble, so ensemble-vs-ensemble is the like-for-like
   comparison.
4. **Long run: B relaxes to the mean state** (energy near ‖m̄‖², variance
   almost gone), like the snapshot NN. Only the projected model keeps the
   flow's amplitude (1.04 at 20 steps; 23% high in Code 90's long run), which
   is why its RMS is higher despite similar ACC.
