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

## Outcome (recorded after the single run, 2026-12-09)

Run 5 generated 07:44–12:25 (5,251 saves; 5,001 kept). Code 100 ran once
(exit status 0). 247 origins.

| run 5 | Q1 | Q5 | Q10 | Q20 | beats persistence | ACC20 | amplitude20 |
|---|---|---|---|---|---|---|---|
| **Koopman, multi-step loss** | 0.1112 | 0.2454 | 0.3422 | **0.4335** | 240 | 0.778 | 0.829 |
| Koopman, one-step loss | 0.1100 | 0.2460 | 0.3475 | 0.4452 | 237 | 0.763 | 0.849 |
| Snapshot NN alone, d = 5 | 0.0988 | 0.2360 | 0.3452 | 0.4446 | 239 | 0.767 | 0.856 |
| Snapshot NN + refit, d = 5 | 0.1004 | 0.2449 | 0.3600 | 0.4651 | 218 | 0.749 | 0.879 |
| Global DMD | 0.1163 | 0.2607 | 0.3647 | 0.4714 | 247 | 0.737 | 0.909 |
| Feedback DMD (Oakley) | 0.1229 | 0.4031 | 0.7242 | 2.231 | 0 | 0.094 | 6.97 |
| Frozen DMD | 0.1229 | 0.4046 | 0.7331 | 2.203 | 0 | 0.093 | 6.81 |
| Measured future operators | 0.0853 | 0.1522 | 0.2097 | 0.2695 | 247 | 0.920 | 0.955 |
| Persistence | 0.1063 | 0.2720 | 0.3884 | 0.5136 | – | 0.701 | 0.999 |

Operator error (1 / 5 / 10 / 20 steps): snapshot NN + refit 0.100 / 0.277 /
0.438 / 0.627; Koopman (multi-step) + refit 0.120 / 0.287 / 0.442 / 0.659;
feedback DMD 0.138 / 0.323 / 0.470 / 0.669; frozen DMD 0.190 / 0.412 /
0.549 / 0.699.

**Claims.**
1. **Confirmed:** primary 0.434 < 0.514, 240/247 origins.
2. **Beats the snapshot NN:** 2.5% lower 20-step Q (0.4335 vs 0.4446), below
   the NN at 161 of 247 origins; moving-block bootstrap 95% interval of the
   per-origin gain 1.9%–3.5%.
3. **One-step Koopman ties the NN** (0.4452 vs 0.4446, −0.1%), replicating
   Code 93.
4. **Snapshot NN + refit has the lowest 20-step operator error** (0.627).
5. **Global DMD beats persistence** at 247/247 origins.

Every pre-registered claim holds on the new independent run.
