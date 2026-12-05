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
