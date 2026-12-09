# Code 93 protocol: run-4 test of the linear Koopman forecast (EDMD-DL, unprojected)

Written and committed before the run. Run once (the script refuses to run
again). Run 4 was read in Codes 74 and 89; this is a third look, disclosed as
such. The Code 90 models are fixed (trained on runs 1–2, never tuned on run
3 or 4) and loaded unchanged; nothing is chosen on run 4.

## Forecasts (234 run-4 origins, as Codes 74/89)

1. **Primary: B**, linear Koopman forecast, five-seed ensemble:
   ψ₀ = Ψ(x̃_t), ψ_h = K^h ψ₀, x̃̂_{t+h} = P ψ_h.
2. B, seed 1 alone.
3. A, projected EDMD-DL, ensemble.
4. Snapshot NN alone, d = 5 (run 4: 0.4976 in Code 89).
5. Global DMD alone (run 4: 0.5269 in Code 89).
6. Damped persistence (γ from runs 1–2, as Code 92).
7. Persistence.

## Metrics

Pooled standard_Q at 1, 5, 10, 20 steps; wins over persistence per origin
(20-step); per-origin comparison B vs NN; ACC and amplitude ratio at 5 and 20
steps (as Code 92).

## Readings stated in advance

1. **B confirmed** if its 20-step Q is below persistence and it beats
   persistence at more than half of the origins.
2. **B ties the snapshot NN** if within 1% of the NN's 20-step Q; better or
   worse otherwise.
3. **B tracks** if its ACC at 20 steps is within 0.01 of the NN's and above
   damped persistence's.
4. B beats global DMD if more than 1% below it.
