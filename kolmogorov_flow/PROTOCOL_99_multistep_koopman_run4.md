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
