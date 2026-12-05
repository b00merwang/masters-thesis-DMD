# Code 74 protocol: untouched test on long run 4

Written and committed before any run-4 value other than count, size and
finiteness is read. Run once; no training, refitting or selection.

## Methods (frozen before the test)

1. **Primary:** the Code 72 model (rank 200, linear residual ridge,
   lambda = 1e4), loaded from `long_72_model.mat` unchanged.
2. **Second named method:** the Code 73 NN (rank 200, width 256, 50
   iterations, five-seed ensemble), loaded from `long_73_model.mat`
   unchanged.

Both forecast the next snapshot; Ã_{k+1}, …, Ã_{k+20} are the exact
rank-200 piDMD refits (w = 50) on the window with the predicted snapshots
appended, applied from the observed origin state. Basis and scaling are
those of Code 71/72/73 (runs 1–2 only).

## Data and scoring

Run 4 saves after the Code 71 discard (4,749), projected onto the Code 71
rank-200 basis. Origins every 20 saves from save 51, horizons 1, 5, 10, 20,
standard_Q pooled over steps 1..h, exactly as in Codes 72–73. References:
persistence, repeat-last + refit, frozen DMD, measured future operators,
projection floor.

## Pass rule (per method)

Confirmed if both hold:
- 20-step standard_Q below persistence, and
- the method beats persistence at more than half of the run-4 origins
  (20-step per-origin error).

The primary decides the headline; the NN result is reported alongside
whether it passes or fails. Results are reported as they come out.

## Outcome (recorded after the single run, 2026-12-05)

234 run-4 origins (`long_74/console.txt`).

| method | Q at 1 | Q at 5 | Q at 10 | Q at 20 | origins beating persistence |
|---|---|---|---|---|---|
| Linear snapshot model + refit (primary) | 0.1154 | 0.2863 | 0.4184 | 0.5489 | 176 / 234 |
| NN snapshot model + refit (second) | **0.1082** | **0.2745** | **0.4053** | **0.5275** | **200 / 234** |
| Repeat last + refit (untrained) | 0.1170 | 0.2931 | 0.4290 | 0.5695 | 117 / 234 |
| Frozen DMD | 0.1332 | 0.4503 | 0.8554 | 5.0898 | 0 / 234 |
| Measured future operators | 0.0914 | 0.1679 | 0.2295 | 0.2935 | 234 / 234 |
| Persistence | 0.1161 | 0.2984 | 0.4299 | 0.5712 | – |
| Projection floor | 0.0668 | 0.0669 | 0.0669 | 0.0668 | – |

**Primary confirmed** (0.549 < 0.571; 176/234 origins). **NN confirmed**
(0.527 < 0.571; 200/234 origins, 85%). The NN is below persistence at every
horizon (7.7% at 20 steps, 6.8% at one step) and below the linear model at
every horizon, as on validation.
