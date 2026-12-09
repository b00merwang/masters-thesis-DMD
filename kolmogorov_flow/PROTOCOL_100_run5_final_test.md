# Code 100 protocol: run 5, a new independent Kolmogorov run for the final test

Written and committed **before run 5 is generated**. Run 5 is read once, by
Code 100, launched automatically when the simulation stops; nothing else
reads, plots or summarizes it before then.

## Generation (as Code 70)

Same compiled random-phase binary, `input.dat` and `input_per.dat` as runs
1–4, copied from `long_run_4`; save interval 100 steps (0.2 time units). Start
state: Code 62 save at step 170000 (`diff_ext_run/diablo.saved.0170000`,
bin03200), inside the Code 63 fitting period, unused by runs 1–4, and before
the old test block (bin03601 onwards). Stopped at 5,251 saves by
`run_pipeline_100.sh`. The first 250 saves (50 time units) are discarded,
as in Code 70.

## Models (all fixed before run 5 exists; no training or tuning on run 5)

1. **Primary: linear Koopman, multi-step loss** (Code 98, `long_98_models.mat`).
2. Linear Koopman, one-step loss (Code 90 B).
3. Snapshot NN alone, d = 5 (Code 77); also with window refit (operator forecasts).
4. Global DMD (Code 87), feedback DMD (Oakley), frozen DMD, persistence,
   measured future operators.

## Scoring (as Codes 89/93/99, rank-200 Code 71 basis)

Origins every 20 saves from the 51st kept save; standard_Q at 1, 5, 10, 20;
wins over persistence per origin; per-origin comparisons; ACC and amplitude
at 20 steps. Operator error against measured future operators (w = 50) at 1
and 20 steps for snapshot NN + refit, Koopman (multi-step) + refit, feedback
DMD and frozen DMD.

## Pre-registered claims

1. **Primary confirmed** if its 20-step Q is below persistence and it beats
   persistence at more than half of the origins.
2. **Primary vs snapshot NN:** beats if more than 1% below the NN's 20-step
   Q; ties within 1%; worse otherwise.
3. **One-step Koopman vs snapshot NN** (replication of the Code 93 tie): same
   1% rule.
4. **Operator forecasts:** snapshot NN + refit has the lowest 20-step operator
   error of the four operator forecasters.
5. Global DMD beats persistence at more than half of the origins.

All results are reported as they come out.
