# Kolmogorov experiments

Numbered MATLAB scripts continue through Code 50. Run earlier stages first
when their saved inputs are missing. The BIN data and generated MAT files
are supplied separately.

Codes 30–41 prepare higher-rank POD and Fourier/POD models, compare ordinary
DMD with shift-constrained piDMD, and evaluate operator forecasts. Code 32
checks spatial mean momentum. Shift commutation is a structural assumption
and does not by itself establish momentum conservation.

## Codes 42–50

| Code | Purpose | Main saved output |
| --- | --- | --- |
| 42 | Prepare fixed rank-50 piDMD coefficient histories and block layouts | `coupling_prepared.mat` |
| 43 | Independent and within-block ridge controls | `linear_43/linear_controls.mat` |
| 44 | Shared, independent, and within-block coupled NNs | `nn_44/neural_comparison.mat` |
| 45 | Diagnose observed-history and autonomous feedback using saved NNs | `nn_44/diagnostic_45/feedback_diagnostics.mat` |
| 46 | Audit target windows 10, 20, 50, 100, 200 with a fixed spatial basis | `window_audit_46/window_audit.mat` |
| 47 | Independent ridge controls for windows 20, 50, 200 | `window_audit_46/linear_47/linear_window_controls.mat` |
| 48 | Shared one-step NN at windows 20 and 50, with the saved 200-pair control | `window_audit_46/nn_48/short_window_NN_comparison.mat` |
| 49 | Matched one-step-reset versus Recursive-5 training at windows 20 and 50 | `window_audit_46/nn_49/recursive_window_comparison.mat` |
| 50 | Consolidate saved tables and create summary MATLAB figures | `summary_50/consolidated_results.mat` |

These paths are relative to
`kolmogorov_high_rank_results/pidmd_shift/rank_sweep_36/selected_windows_37/coupling_42`.
The scripts default to MATLAB Drive and provide file-selection dialogs for
missing inputs. Keep the result directories together. Training uses
Deep Learning Toolbox's `lbfgsupdate` and `lbfgsState`.

`kolmogorov_flow_44_replot.m` exports figures from saved Code 44 results
without retraining. Codes 45, 46 and 50 do not train NNs.

Code 50 writes CSV tables, a LaTeX table, five native MATLAB figures in FIG,
PDF and PNG formats, and `overleaf_plots_50.zip` containing the five PDFs.
Its fixed-setting display uses lambda `1e-4` and NN budget 80. It also saves
every final penalty and imports the original validation selections.

## Reading the comparisons

- Rolling forecasts receive observed histories and states before each target.
- Autonomous forecasts receive only the starting history and state.
- Budget zero is frozen DMD, not a trained NN.
- Measured future operators are diagnostics, not available forecast inputs.
- Each window has its own fitted operator and spectral targets. Compare
  spectral improvement against that window's own baseline.
- Code 49 refits a matched reset control because overlapping target counts
  and initial-sequence noise differ from Code 48.
- Codes 42–50 use the explored fitting/validation record. They add no fresh
  test evidence. NN averages are means of five seed errors, not ensembles.

MATLAB code was generated and revised with ChatGPT Edu. Independent local
checks support implementation review. They do not replace MATLAB execution
on the saved experiment data.
