# Kolmogorov experiments

Numbered MATLAB scripts continue through Code 54. Run earlier stages first
when their saved inputs are missing. The BIN data and generated MAT files
are supplied separately.

Codes 30–41 prepare higher-rank POD and Fourier/POD models, compare ordinary
DMD with shift-constrained piDMD, and evaluate operator forecasts. Code 32
checks spatial mean momentum. Shift commutation is a structural assumption
and does not by itself establish momentum conservation.

## Codes 42–54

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
| 51 | Regularize piDMD block fits at windows 20 and 50 | `window_audit_46/regularized_51/regularized_pidmd_comparison.mat` |
| 52 | Compare ordinary, soft-shift and exact piDMD at fixed rank 50 and window 200 | `window_audit_46/soft_shift_52/soft_shift_comparison.mat` |
| 53 | Prepare and verify a matched operator-only versus operator-plus-flow NN loss comparison | `flow_loss_53/flow_loss_prepared.mat` |
| 54 | Train the two matched Recursive-5 loss arms, five seeds each | `flow_loss_54/flow_loss_comparison.mat` |

These paths are relative to
`kolmogorov_high_rank_results/pidmd_shift/rank_sweep_36/selected_windows_37/coupling_42`.
The scripts default to MATLAB Drive. Most earlier scripts provide file-selection
dialogs for missing inputs. Codes 53 and 54 require the saved paths listed in their headers.
Keep the result directories together. Training uses
Deep Learning Toolbox's `lbfgsupdate` and `lbfgsState`.

`kolmogorov_flow_44_replot.m` exports figures from saved Code 44 results
without retraining. `kolmogorov_flow_52_replot.m` reads the saved Code 52 tables
and exports its figures without refitting or rerunning forecasts. Codes 45, 46,
50, 51, 52 and 53 do not train NNs.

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
- Codes 42–54 use the explored fitting/validation record. They add no fresh
  test evidence. NN averages are means of five seed errors, not ensembles.

MATLAB code was generated and revised with ChatGPT Edu. Independent local
checks support implementation review. They do not replace MATLAB execution
on the saved experiment data.

## Code 51 stopping targets

Code 51 selects a regularization strength per window by pooled 20-step
standard field error. Its practical field goal is at least 10% below the
better of unregularized frozen DMD and persistence, with improvement at
three of four validation origins. The current field target is about 0.359.
A separate spectral goal is a 10% reduction against fixed unregularized
Code 46 spectra. These are screening targets, not significance tests.

The penalty stabilizes the existing piDMD block fits. It adds no conservation
law. Unlike the earlier ridge predictors, it regularizes each DMD matrix
itself. All strengths, diagnostics and origin scores are retained. No NN
training or test scoring is performed. Confirm any improvement on untouched
data after choices are frozen. Cap this improvement battery at three planned
comparisons and consolidate the outcome if none clears the stated goals.

## Code 52 soft-shift comparison

Code 52 holds rank 50, the existing Fourier/POD basis, the 200-pair window
and validation origins fixed. Five strengths (`0`, `0.01`, `1`, `100`, `Inf`)
require only 20 origin-window fits. Zero is ordinary DMD. Infinity is the
original exact piDMD class. Finite strengths penalize squared Frobenius
distance to that class. This implements a soft-constraint idea discussed in
section 5 of [Baddoo et al.](https://doi.org/10.1098/rspa.2022.0576).

The script checks its optimizer against an independent solve and its exact
endpoint against Code 46. Selection uses 20-step standard field error,
favoring the more constrained fit in a numerical tie. The existing 10%
field target and three-of-four-origin requirement remain fixed. Spectral
scores always use saved Code 46 piDMD targets, which describe fitted models
rather than a known governing evolution operator.

The 200-pair window provides enough pairs for the unrestricted 50-state
control. No window sweep, NN, rolling forecast, future-operator diagnostic
or test scoring is added. Finite penalties can violate exact shift
commutation. They establish no conservation law. All cases and origin scores
are retained. The current exporter writes three vector PDF charts directly
from MATLAB data using file I/O.

MATLAB Online graphics also stalled on a minimal visible-figure test. Code
52 therefore uses a small PDF writer with no graphics renderer, figure
objects or exportgraphics/print calls in its plotting path. These are PDF
charts generated by custom MATLAB code, not native FIG exports. This path
produces PDFs only, without PNG or FIG output. All numerical functions,
configuration, selection and cached fits are unchanged.

If results are already saved, run `kolmogorov_flow_52_replot.m`. It loads
only the saved tables. In MATLAB Online, PDFs, `plot_export_log.csv` and
`overleaf_plots_52.zip` are written to `/MATLAB Drive/Code52_Overleaf_Figures`.
The PDF writer and drawing algorithm were checked with independent PDF
parsing and rendering. The user then ran the rewrite successfully in MATLAB
R2026b Update 2: all three PDFs and the ZIP were saved, and the numerical
results were unchanged.

## Code 53 matched loss preparation

The final planned NN comparison keeps the existing rank-50 exact piDMD basis,
200-pair window, five-operator history and 57-parameter shared scalar network.
Both arms will feed back predicted operators and POD states for five fitting
steps. One loss uses operator error. The other gives equal weight to operator
and POD-state error after dividing each by its frozen-policy MSE on augmented
fitting sequences. The common L2 coefficient is `1e-4`.

Code 53 prepares 111 clean sequences and their existing clean/plus/minus
history augmentation. This gives 333 sequences and 1,665 target pairs over
115 unique fitting times, 206:320. States provide supervised training labels
and forecast initial conditions. They are not NN features. No time or physical
metadata are added to the predictor. The existing piDMD blocks remain fixed.

The script checks all 57 derivatives, whole-sequence chunking, the packed
matrix decoder, fitting-only normalization, target alignment, the frozen
forecast and future-label isolation. It uses no MATLAB graphics. Independent
Python finite-difference and complex-step checks passed, including the rank-50
block layout. The user then ran Code 53 successfully on the saved MATLAB data.
Gradient errors ranged from `7.30e-10` to `1.33e-9`. Chunking and baseline
checks passed to roundoff. No optimization or new validation policy is
executed in Code 53.

The later training stage is limited to two losses and five paired seeds,
with saved budgets through 80 updates and no new hyperparameter grid. Both
arms must be refitted because loss normalization differs from older runs.
One common budget per arm will be chosen by mean 20-step standard field error
over five seeds, keeping budget zero eligible. Preserve the original 10%
field target and origin-win requirement against persistence. Report Code 52's
soft-shift model as an additional control. The existing explored test block
cannot serve as a fresh confirmation set.

## Code 54 matched training

Run Code 54 after Code 53 passes. The script performs ten fits, reuses completed
runs, and saves budgets 0, 1, 10, 20, 40 and 80. An unfinished run restarts from
its original paired initialization. Both arms use the exact loss definitions,
decoder, gradients and forecast helper checked in Code 53. Only the supervised
loss mixture differs. This adds no physical constraint to the existing piDMD
class and supplies no new NN inputs.

Each arm selects one budget by mean 20-step standard full-field error across
all five seeds. Frozen and earlier budgets win numerical ties. Divergent
forecasts remain in the averages. Report selected and final-budget results,
each seed, each origin, horizons, rolling forecasts, optimizer status and all
candidate budgets. Seed means are not matrix ensembles. The origin-win count
compares mean seed errors with persistence at each origin. Both the original
pooled error target and the three-origin requirement must pass.

Numerical results and CSV tables are saved before PDF export. Four custom
vector charts and `overleaf_plots_54.zip` go to
`/MATLAB Drive/Code54_Overleaf_Figures`. The exporter reuses the working file-I/O
PDF writer and opens no graphics objects. It produces PDFs, not FIG or PNG
files. Independent implementation checks cover budget ties, seed and metric
indexing, rolling alignment, origin pooling, unchanged verified helpers and
short synthetic optimizer runs.

The user subsequently completed all ten training loops. The original script
then failed while reopening `loss_1_seed_1.mat` to assemble its summary.
The log does not establish whether that file is missing, inaccessible or
damaged. No complete summary was produced by that run.

The repaired Code 54 defaults to `allow_training=false`. It preserves the
current workspace, checks record identities and settings, tries existing
primary/checkpoint/partial files, and can load a temporary local copy if a
direct read fails. Completed records are retained in memory for aggregation.
New saves use Version 7, keep a second checkpoint copy and immediately verify
both by loading and comparing the entire record. It no longer relies on a
rename status as evidence of a readable checkpoint. The NN, losses, scoring,
selection rules and experiment configuration are unchanged.

Before rerunning after the reported failure, run
`kolmogorov_flow_54_check_saved.m` in the same workspace. This preserves the
last in-memory run and reports checkpoint names, sizes and readability.
It never trains or clears the workspace. Recovery of the user's saved files
remains unconfirmed until that check returns. Enable `allow_training` only
for an intentionally authorized new or unfinished fit. Independent fault
fixtures cover missing/corrupt/mismatched records and the no-refit guard.
These checks do not reproduce MATLAB Drive's actual file failure.

The user's file check subsequently loaded all ten checkpoints, each marked
finished. Nine required a temporary local copy. The last in-memory run was
also backed up and verified with Version 7. These observations establish
readability, not the underlying cause of the failed direct reads.

`kolmogorov_flow_54_finish_from_saved.m` completes the saved-run summary using
the existing Code 54 source. It creates a separate
`kolmogorov_flow_54_finish_saved.m`, routes MAT-file reads through temporary
copies, validates run identities, and replaces optimizer entry points with
an error. It then runs the existing summary and PDF code. It performs no
downloads and leaves the original script and training checkpoints intact.
The generator works with both the original and repaired Code 54 source.
The generated finishing script has not yet been run by the user.
