# Scalar-pulse rerun, 2026-12-03

Produced by `scalar_pulse/run_scalar_pulse_batch.m`, which ran Codes 1–7
unchanged, each in its own workspace, on desktop MATLAB R2026b Update 1
(macOS, Apple silicon) with Deep Learning Toolbox 26.2. See
`matlab_environment.csv` and `run_summary.csv`. All seven codes finished.

Each folder holds the console output (`console.txt`) and figure PDFs.
The full workspaces (`workspace.mat`) and FIG files were kept locally
and are not committed.

Notes for interpretation:

- The signal v(t) = sin(πt) + 2 is periodic. The sliding-window operator
  sequence repeats exactly every 100 steps (`period_error` ≈ 1e-15), so
  every test operator equals a training operator one period earlier. The
  80/20 test block was used in earlier runs. These results show the NN
  reproducing a periodic sequence it has already seen; they do not show
  generalization.
- Codes 2 and 3 and Code 6 rerun earlier codes internally, so figures
  from Code 1 reappear in their folders. Code 6 retrains Code 3's seeds.
- NN averages are means over five seed errors, not ensemble forecasts.
- "Actual future operators" use future observations: diagnostic only.
