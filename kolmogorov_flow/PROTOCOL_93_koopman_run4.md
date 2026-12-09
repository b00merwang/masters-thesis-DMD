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

## Outcome (recorded after the single run, 2026-12-08)

| run 4, 234 origins | Q1 | Q5 | Q10 | Q20 | beats persistence | ACC5 | ACC20 | amplitude20 |
|---|---|---|---|---|---|---|---|---|
| **B: linear Koopman, ensemble** | 0.1198 | 0.2715 | 0.3856 | **0.4990** | 218 | 0.906 | 0.700 | 0.835 |
| B: seed 1 | 0.1262 | 0.2870 | 0.4048 | 0.5195 | 197 | 0.896 | 0.683 | 0.856 |
| A: projected EDMD-DL | 0.1198 | 0.2723 | 0.3932 | 0.5288 | 184 | 0.906 | 0.679 | 1.014 |
| Snapshot NN alone, d = 5 | 0.1080 | 0.2611 | 0.3818 | 0.4976 | 223 | 0.908 | 0.706 | 0.833 |
| Global DMD | 0.1253 | 0.2858 | 0.4043 | 0.5269 | 234 | 0.896 | 0.676 | 0.900 |
| Damped persistence | 0.1258 | 0.2934 | 0.4184 | 0.5472 | 231 | 0.889 | 0.639 | 0.869 |
| Persistence | 0.1161 | 0.2984 | 0.4299 | 0.5712 | – | 0.889 | 0.639 | 1.000 |

B below the snapshot NN at 122 of 234 origins. Snapshot NN, global DMD and
persistence reproduce Code 89 exactly.

**Readings.** (1) **Confirmed:** 0.499 < 0.571, 218/234. (2) **Ties the
snapshot NN** (0.4990 vs 0.4976, 0.3%). (3) **Tracks:** ACC20 0.700 vs NN
0.706 (within 0.01) and above damped persistence (0.639). (4) **Beats global
DMD** by 5.3%. Every run-3 finding of Codes 90 and 92 holds on run 4.
