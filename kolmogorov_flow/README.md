# Kolmogorov experiments

Numbered MATLAB scripts continue through Code 55. Run earlier stages first
when their saved inputs are missing. The BIN data and generated MAT files
are supplied separately.

Codes 30–41 prepare higher-rank POD and Fourier/POD models, compare ordinary
DMD with shift-constrained piDMD, and evaluate operator forecasts. Code 32
checks spatial mean momentum. Shift commutation is a structural assumption
and does not by itself establish momentum conservation.

## Codes 42–55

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
| 55 | Consolidate saved Codes 50–54, preserve selection labels, and export tables and PDFs | `summary_55/consolidated_results_55.mat` |

These paths are relative to
`kolmogorov_high_rank_results/pidmd_shift/rank_sweep_36/selected_windows_37/coupling_42`.
The scripts default to MATLAB Drive. On desktop MATLAB, point them at the
synced copy with `setenv('THESIS_DRIVE_ROOT','/Users/<you>/MATLAB-Drive')`
before running; `thesis_drive_root.m` in this folder returns that location,
or `/MATLAB Drive` when the variable is unset. Saved source stamps record
file sizes and dates, so a sync that changes file dates can trigger the
scripts' cache checks. Most earlier scripts provide file-selection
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
- Codes 42–55 use the explored fitting/validation record. They add no fresh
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

All ten training runs and saved-result recovery have now completed in MATLAB.
Both loss arms selected budget zero, retaining frozen exact piDMD. At budget
80, mean standard field errors were 0.42815 (operator only) and 0.42857
(operator plus flow), against 0.41387 for frozen exact piDMD and 0.39856 for
field persistence. The joint loss lowered its fitting flow loss without
improving autonomous validation field error. Neither arm met the stated goal.
These are five-seed means on the explored validation record.

Nine checkpoints required temporary local copies before loading. The saved
records were readable and marked finished. The cause of the direct-read
failure remains unknown. The repaired Code 54 preserves the workspace,
defaults to `allow_training=false`, validates run identities, caches completed
records, and verifies new Version-7 writes and backup copies.
`kolmogorov_flow_54_check_saved.m` checks files without training.
`kolmogorov_flow_54_finish_from_saved.m` creates a separate finishing script
with temporary-copy reads and blocked optimizer entry points. The user ran
that finishing script successfully and exported all four PDFs and the ZIP.
Legacy status `active` at 80 updates does not mean a fit is still running.

## Code 55 consolidation

Code 55 reads the four summary MAT files from Codes 50, 51, 52 and 54 through
temporary local copies. It imports the existing policies and keeps final
budget-80 results separate from selected policies. It preserves each window's
own spectral reference and labels the selection criterion. No training,
operator fitting, forecasts, new selection or test scoring occurs.

The script checks shared baselines, archives the original source tables as
CSV, and writes a verified Version-7 summary, comparison CSVs and two LaTeX
table fragments to `summary_55`. It writes five custom vector PDFs and the
two table fragments to `/MATLAB Drive/Code55_Overleaf_Figures`, with ZIP
`overleaf_plots_55.zip`. It opens no MATLAB graphics objects and makes no PNG
or FIG files. Numeric summaries are saved before PDF export.

The original 10% field-improvement target with three origin wins was not met
by this improvement battery. Code 52's selected soft-shift fit gave a smaller
pooled validation field error (0.39177), but only about 1.7% below persistence
and one origin win. No new grid is added. Code 55 has independent source,
indexing and PDF-layout checks. It has since run against the user's saved
MATLAB tables: `summary_55` holds its consolidated MAT file, CSV tables and
verification table (maximum saved-value error 2.5e-17 to 1.9e-14 across
Codes 50–54).

## Code 56 operator-history methods

`kolmogorov_flow_56_operator_history_methods.m` carries the irrational-flow
Codes 12-15 to Kolmogorov flow on the Code 46 case with exact piDMD, rank 50
and a 50-pair window. That is the only saved case where the measured future
operators reach the 10% field goal (0.354 < 0.359) while frozen DMD stays
finite (0.541), and its 246 coefficients per operator suit history models.
Everything else matches Codes 47-49: fitting targets 206:320, five-operator
histories, origins 320, 340, 360 and 380 with 20 steps, rolling targets
321:400, the Code 47 scoring functions, and selection by 20-step autonomous
spectral RMSE with frozen DMD eligible.

Methods: Hankel-DMD on raw coefficient histories (ranks 2, 5, 10, 20, 50,
100); LANDO on standardized histories learning the next operator or its
scaled change, with the Code 13 kernel grid; and feedback DMD refitting the
shift-constrained block operator on the latest 50 observed or predicted state
pairs. Results go to `operator_history_56` beside the case file; the CSV
tables and PDFs are also committed in `kolmogorov_flow/operator_history_56`.

Run in desktop MATLAB R2026b Update 1 on 2026-12-03, with
`THESIS_DRIVE_ROOT` pointing at a local copy of `window_050.mat`. Checks:
frozen and measured-operator baselines reproduce Code 46 to 1.8e-16, the
previous-operator rolling control to 1.4e-17, future-input difference zero,
feedback step 1 equals frozen DMD (2.2e-15), Hankel independent solve 8e-13.

Findings, explored validation record only:

- No Hankel or LANDO candidate beats frozen DMD's 20-step spectral RMSE
  (0.0343), so all three families retain frozen DMD, as Codes 47-49 did.
- The best field errors among candidates (Hankel rank 2: 0.534; LANDO
  level, Gaussian sigma 11.5, nu 0.1: 0.539) are within 1.5% of frozen DMD
  (0.541) and of the budget-80 NNs (0.539-0.544), and all remain worse than
  persistence (0.399). LANDO on changes diverges for most settings.
- Feedback DMD: field error 0.557 and spectral RMSE 0.0383 (12% worse than
  frozen). Window conditioning stays at most 81, so unlike the irrational
  flow the refits are well determined.
- The operator-history Hankel matrix has sigma_2/sigma_1 = 0.10 and full
  numerical rank (115 for 115 fitting histories).

## Code 57: state-conditioned NN operator forecasts (`state_conditioned_57`)

Protocol `PROTOCOL_57_state_conditioned.md` (`1fd00fe`), committed before the
run. Validation record only: the BIN record has no untouched snapshots
(1:400 explored by Codes 42–56, 401:501 scored in Code 41), so nothing here
can confirm a result.

Same case as Code 56 (exact piDMD, r = 50, w = 50, q = 246). Two matched
dense NNs (width 8, residual output, One-step operator + flow loss, five
seeds) differ only in input: the current standardized coefficients plus the
six latest POD states (state arm), or plus four past scaled changes
(history arm). Each checkpoint was scored by mean 20-step standard field
error, with frozen DMD eligible.

Result: **every one of the ten fits kept frozen DMD**. Training loss fell
(about 3.85 to 2.9) while every validation checkpoint, from the first
iteration on, was worse than frozen DMD (0.545–0.625 at iteration 1, then
1.2–28). Both ensembles are therefore frozen DMD (standard_Q 0.541,
spectral RMSE 0.0343); persistence is 0.399 and measured operators 0.354.

The training run first stopped at the table-building step (a 9-column
preallocation for 10 columns), after all models were saved. The script
was corrected and rerun; it reloaded the saved models without retraining.
Both consoles are kept.

Reading: on 115 fitting examples, neither input lets a 246-output network
improve on the latest window operator. The horizon table also shows why the
field target is hard here: at one step every forecast in the rank-50 basis
is above the projection floor (0.184), while persistence, which keeps the
full field, is at 0.092.

## Code 58: innovation-structured operator forecasts (`innovation_58`)

Protocol `PROTOCOL_58_innovation_forecasters.md` (`75ba632`), committed
before the run; theory in `notes/operator_update_identity.md`. Validation
record only, but **every hyperparameter was chosen on a holdout inside the
fitting record** (fit ≤ 280, 10-step state error from origins 280–310);
the validation origins were scored once.

The next window operator is affine in the next POD state (verified to
1e-16; the window refit reproduces the saved operators to 2e-15). Each
model therefore predicts the next state, and the exact piDMD window is
refitted on observed plus predicted states.

| Method | Operator RMSE | Spectral RMSE | Field (operator-driven) | Field gap closed | Spectral gap closed |
| --- | --- | --- | --- | --- | --- |
| Frozen DMD | 0.0252 | 0.0343 | 0.541 | 0% | 0% |
| Innovation zero (e = 0) | 0.0224 | 0.0385 | 0.560 | −10% | −12% |
| Linear delay (d = 1, λ = 10) | 0.0226 | 0.0328 | 0.477 | 34% | 4% |
| Quadratic OpInf (λ₁ = 1, λ₂ = 1e3) | 0.0231 | 0.0322 | 0.440 | 54% | 6% |
| NN state step (kept at persistence) | 0.0251 | 0.0405 | 0.435 | 57% | −18% |
| Measured future operators | 0 | 0 | 0.354 | 100% | 100% |
| Persistence | – | – | 0.399 | – | – |

- The quadratic (operator-inference) model is the first Kolmogorov method to
  improve on frozen DMD in both spectrum and field, and the best earlier
  result was 0.534 (Code 56). It does not beat persistence.
- All five NN seeds kept their zero-initialized output (POD-state
  persistence) because no checkpoint beat it on the holdout. Using state
  persistence as the predicted next state still closes 57% of the field gap
  but worsens the spectrum.
- On the fitting holdout every learned state model is worse than state
  persistence over 10 steps (0.43–0.47 against 0.30): the limiting step is
  forecasting the POD state itself.

## Codes 59–60: rollout-trained quadratic model (`rollout_quadratic_59`, `rollout_quadratic_60`)

Protocol `PROTOCOL_59_rollout_quadratic.md` (`aae75cc`). The stability-biased
operator-inference penalty (Tikhonov on H) is already Code 58's λ₂ = 1e3, so
the change tested is training the same model on 10-step rollouts.

- **Code 59 did not train.** Its first L-BFGS step used the raw gradient
  (norm about 1e4), the rollouts diverged and the line search failed, so it
  only reproduced Code 58. Console kept in `rollout_quadratic_59`.
- `diag59.m` (fitting data only) showed that `InitialInverseHessianFactor =
  1e-7` lets L-BFGS train. **Code 60** is Code 59 with that one change,
  reported as a deviation.
- Code 60: the 10-step training loss fell from 337 to 140, but the fitting
  holdout barely moved (0.433 to 0.4325, best at 200 iterations, then
  rising). On the validation origins (scored once) the operator-driven field
  error moved from 0.440 to 0.435 (57% of the gap closed against 54%) and
  the spectral gain from 6.0% to 5.4%. Still above persistence (0.399).
- In the final retraining log the printed "holdout" values are in-sample
  (the holdout lies inside the ≤ 320 fit range) and carry no information.

Reading: with about 300 fitting snapshots, better training of the quadratic
model gains little; the limit is the amount of data for a 50-mode state
model.

## Code 61: learning curve (`learning_curve_61`, fitting data only)

Linear and quadratic state models fitted on the 50–275 most recent
snapshots before 280, scored on the Code 58 holdout. Errors stay between
0.47 and 0.51 up to 200 snapshots; the quadratic model improves only at 275
(0.434). State persistence is 0.298 throughout. More data helps the
quadratic model a little, with no sign it would reach persistence soon.

## Code 63: preparation of the port-generated record (`port_record_63`)

Protocol `PROTOCOL_63_port_prepare.md`. Port files 101–2100 (analysis
snapshots 1–2000): fitting 1–1600, validation 1601–2000; files 2101–3000
untouched. Same construction as Codes 1, 30, 36, 37 and 46 (uncentered
velocity, Fourier/POD along dimension 2, real rank 50, exact piDMD on
50-pair windows). The case file is
`drive_mirror/port_record_63/window_050.mat` (C layout as Code 46).

The run saved all outputs, then stopped on a display line (transposing a
table); the line was fixed and the saved tables were read without rerunning.

- Rank 50 captures 95.3% of fitting energy and 94.8% on validation; five
  wavenumber blocks (k = 0–4 with 4, 7, 7, 6, 3 POD modes); window
  conditions at most 97; all structure checks at 1e-16.
- Validation baselines over 20 origins (1600, 1620, …, 1980), 20 steps:

| Steps | Frozen DMD | Measured operators | Persistence | Projection floor |
| --- | --- | --- | --- | --- |
| 1 | 0.244 | 0.238 | 0.119 | 0.230 |
| 5 | 0.389 | 0.289 | 0.332 | 0.230 |
| 10 | 0.657 | 0.350 | 0.507 | 0.230 |
| 20 | 1.477 | 0.419 | 0.726 | 0.229 |

Unlike the original record (measured operators 0.354 against persistence
0.399), the measured future operators here beat persistence by a wide
margin at 20 steps (0.419 against 0.726), so operator forecasting has
real room on this record.

## Code 64: operator forecasters on the port record (`port_forecasters_64`)

Protocol `PROTOCOL_64_port_forecasters.md`. Code 58's methods, re-selected
on a holdout inside the port fitting record (fit ≤ 1400, 20-step state
error from origins 1400–1580); validation origins 1600–1980 (20 origins,
20 steps) scored once. Identity and refit checks at 1e-16. The selection
table header says "10step" (inherited name); the holdout used 20 steps.

| Method (20 steps) | Spectral RMSE | Field, operator-driven | Gap closed | Beats persistence |
| --- | --- | --- | --- | --- |
| Frozen DMD | 0.0407 | 1.477 | 0% | 3 / 20 |
| Innovation zero | 0.0513 | 1.455 | 2% | 6 / 20 |
| Linear delay (d = 2, λ = 0.1) | 0.0366 | **0.605** | 82% | **18 / 20** |
| Quadratic (λ₁ = 1, λ₂ = 1e3) | 0.0388 | 0.655 | 78% | 15 / 20 |
| NN state step (kept at persistence) | 0.0578 | 0.656 | 78% | 17 / 20 |
| Measured future operators | 0 | 0.419 | 100% | 20 / 20 |
| Persistence | – | 0.726 | – | – |

- First Kolmogorov operator forecasts that beat persistence on average
  (validation). The linear delay model is best on field and spectrum.
- Several quadratic settings diverged on the holdout; the selected one did
  not.
- Forecasts driven by the refitted operators are better than the state
  models' own forecasts (0.605 against 0.662 for the linear model).

## Code 65: untouched test on the port record (`port_test_65`)

Protocol `PROTOCOL_65_port_test.md` (`d308d8c`), committed before any test
file was read. Code 64 fits unchanged; port files 2101–3000; 45 origins,
20 steps; run once. Projection reproduces Code 63 at the boundary to 6e-16;
no forecast uses data after its origin.

Pre-declared criterion for the linear delay model (both required): mean
field error below persistence **and** wins at ≥ 30 of 45 origins.
**Not confirmed:** 0.680 against 0.730 (mean below persistence) but only
27 of 45 wins.

| Method (20 steps) | Spectral RMSE | Field, operator-driven | Beats persistence |
| --- | --- | --- | --- |
| Linear delay (primary) | 0.0367 | 0.680 | 27 / 45 |
| Quadratic | 0.0395 | 0.730 | 19 / 45 |
| NN state step (kept at persistence) | 0.0552 | 0.674 | 32 / 45 |
| Innovation zero | 0.0491 | 1.102 | 11 / 45 |
| Frozen DMD | 0.0402 | 1.157 | 9 / 45 |
| Measured future operators | 0 | 0.459 | 44 / 45 |
| Persistence | – | 0.730 | – |

- The validation gain shrank on untouched data (linear: 0.605 → 0.680;
  persistence 0.726 → 0.730) but did not disappear: the mean stays below
  persistence, and the linear model keeps the best spectral error.
- The NN arm (which never moved from POD-state persistence as its next-state
  guess) met both thresholds, 0.674 and 32 of 45, but it was not the
  pre-declared primary, so this is a secondary observation.
- Measured future operators reach 0.459, so most of the possible gain
  (0.730 → 0.459) remains uncaptured.
