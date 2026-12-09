# Code 99 protocol: run-4 test of the multi-step-trained linear Koopman model

Written and committed before the run. Run once (the script refuses to run
again). Run 4 was read in Codes 74, 89 and 93; this is a fourth look,
disclosed as such. The model was chosen on the held-out end of run 2 and
checked on run 3 (Code 98); it is loaded unchanged from
`long_98_models.mat`. Nothing is chosen on run 4.

## Forecasts (234 run-4 origins, as Codes 74/89/93)

1. **Primary: Koopman, multi-step loss** (Code 98 chosen model, five seeds,
   linear matrix-power forecast).
2. Koopman, one-step loss (Code 90 B; run 4 0.4990 in Code 93).
3. Snapshot NN alone, d = 5 (run 4 0.4976). 4. Global DMD (0.5269).
5. Persistence.

Metrics as Code 93: pooled standard_Q at 1, 5, 10, 20; wins over
persistence; per-origin comparison with the snapshot NN; ACC and amplitude at
20 steps.

## Readings stated in advance

1. **Confirmed** if the primary's 20-step Q is below persistence and it beats
   persistence at more than half of the origins.
2. **Beats the snapshot NN** if more than 1% below its 20-step Q on run 4;
   ties within 1%; worse otherwise.
3. Improvement over Code 90 B reported by the same 1% rule.

## Outcome (recorded after the single run, 2026-12-09)

| run 4, 234 origins | Q1 | Q5 | Q10 | Q20 | beats persistence | ACC20 | amplitude20 |
|---|---|---|---|---|---|---|---|
| **Koopman, multi-step loss** | 0.1208 | 0.2708 | 0.3802 | **0.4866** | 223 | 0.717 | 0.812 |
| Koopman, one-step loss (Code 90 B) | 0.1198 | 0.2715 | 0.3856 | 0.4990 | 218 | 0.700 | 0.835 |
| Snapshot NN alone, d = 5 | 0.1080 | 0.2611 | 0.3818 | 0.4976 | 223 | 0.706 | 0.833 |
| Global DMD | 0.1253 | 0.2858 | 0.4043 | 0.5269 | 234 | 0.676 | 0.900 |
| Persistence | 0.1161 | 0.2984 | 0.4299 | 0.5712 | – | 0.639 | 1.000 |

Primary below the snapshot NN at 154 of 234 origins and below Code 90 B at
173. References reproduce Code 93 exactly.

**Readings.** (1) **Confirmed:** 0.487 < 0.571, 223/234. (2) **Beats the
snapshot NN:** 2.2% below (0.4866 vs 0.4976), beyond the 1% rule, with higher
anomaly correlation (0.717 vs 0.706). (3) **Improves on Code 90 B** by 2.5%.
The run-3 finding of Code 98 holds on run 4, with a smaller margin (3.5% on
run 3). The model is worse at one step (0.121 vs NN 0.108) and better from
about 10 steps on.

## Post-hoc uncertainty (descriptive, not pre-registered; 2026-12-09)

Per-origin 20-step Q, snapshot NN minus multi-step Koopman, 234 run-4
origins: Koopman better at 154 (two-sided sign test p = 1.5e-6, assuming
independent origins). Mean improvement 0.0118 (2.4%); 95% moving-block
bootstrap interval (blocks of 5 origins, 10,000 resamples) [0.0075, 0.0161],
i.e. [1.5%, 3.4%].
