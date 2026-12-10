# Master's Thesis: From Window Operators to Learned Koopman Coordinates

MATLAB experiments on Dynamic Mode Decomposition (DMD) and neural-network forecasting for scalar signals and velocity fields.

## Status

- **Irrational-frequency flow:** the state-input NN operator forecast beats persistence on untouched data at 8 of 8 origins (Codes 17–18).
- **Kolmogorov flow:** confirmed on untouched data. The flow is predictable from its full state (twin runs), rank 200 leaves room (measured operators 0.270 vs persistence 0.490), and learned models failed forward in time on the shorter records. With four long independent runs (Codes 70–74), the NN snapshot forecast with exact Ã refits beats persistence on an untouched run: 0.527 vs 0.571 at 4 time units, 200 of 234 origins. The operator-history NN, given the same rank and data, only reproduces frozen DMD (Code 75). See the [Kolmogorov index](kolmogorov_flow/README.md#codes-6275-fortran-generated-data-extended-record-fine-record-long-runs).
- **Koopman model (Codes 90–97):** DMD in learned coordinates (EDMD with dictionary learning; Li et al. 2017, Constante-Amores et al. 2024). The purely linear forecast x(t+h) = P K^h [x; g(x)] ties the snapshot NN on Kolmogorov flow: 0.440 on run 3 and 0.499 on run 4 (NN 0.441 / 0.498), tracks the flow rather than damping (Code 92), and beats a fixed quadratic dictionary (Code 96). Learned eigenvalues on fixed DMD modes fail (Code 91). Irrational-flow counterpart: Code 20. Multi-step training (Code 98) makes the linear Koopman model beat the one-step snapshot NN (run 5, Code 100: 0.434 vs 0.445, 95% interval of the gain 1.9–3.5%). But the gain comes from the loss: a snapshot NN trained with the same 20-step loss ties it on runs 3, 4 and 5 (Code 103: 0.425/0.485/0.432 vs 0.425/0.487/0.434). Headline: a linear model, one DMD matrix in learned coordinates, matches a nonlinear NN, and adds a spectrum, modes and cheaper forecasts.
- **Data assimilation (Codes 104–106, exploratory; future work):** inside a Kalman filter with 16 sparse velocity sensors, the Koopman model is no better than the sensors alone when readings come every time unit, but beats a decaying sensor-only estimate by about 4% and an NN ensemble filter by 2–3% when readings come every 5 time units (run 4). The confirmation on fresh runs (Code 107) was stopped by choice before any result; runs 6–7 are unread.
- **Key idea:** the [operator-update identity](notes/operator_update_identity.md): the next window operator is determined by the next snapshot.

## Use of AI tools

ChatGPT Edu was used to generate and revise MATLAB code, and to translate the Fortran solver into MATLAB (`diablo_matlab/`). Claude (Anthropic) was also used to write, run and document experiments, including the Fortran builds and the data-generation pipeline. Later experiments have their plans committed as `PROTOCOL_*.md` files before they run.

## Repository layout

| Folder | Experiments | MATLAB scripts | Saved MAT files |
| --- | --- | ---: | ---: |
| [scalar_pulse/](scalar_pulse/) | Scalar pulse: DMD, neural networks, seeds, windows, time steps, and signal forecasts | 7 | 0 |
| [pulsating_flow/](pulsating_flow/) | Pulsating velocity field: SVD, DMD, and neural-network forecasting | 6 | 1 |
| [kinematic_flow/](kinematic_flow/) | Kinematic flow with a rational frequency ratio: window comparisons, loss functions, diagnostics, and evaluation | 11 | 5 |
| [kinematic_irrational/](kinematic_irrational/) | Kinematic flow with an irrational frequency ratio: SVD, DMD, neural networks, and diagnostics | 5 | 5 |
| [kinematic_irrational_long/](kinematic_irrational_long/) | Longer-record irrational-frequency flow: training, validation, future tests, delay-DMD and LANDO baselines, state-input NN (Codes 17–18), snapshot NN (Code 19), Koopman model (Code 20) | 20 | 19 |
| [kolmogorov_flow/](kolmogorov_flow/) | Kolmogorov flow: POD, rank sweeps, ordinary and shift-constrained piDMD, neural-network forecasting, Fortran-generated records (Codes 62–75), long-run snapshot, DMD-structure and Koopman experiments (Codes 76–97), and diagnostics | 99 | 5 |

Each folder keeps its scripts and saved results together. Counts above cover numbered experiment scripts. The Kolmogorov folder also includes `readdens.m`, `export_new_kolmogorov_plots.m`, replot helpers for Codes 44 and 52, and saved-run check/recovery helpers for Code 54.

Kolmogorov Codes 30–41 cover the higher-rank and shift-constrained piDMD experiments. Codes 42–49 compare coefficient coupling, window length, linear controls, and recursive NN training. Code 50 consolidates the saved validation results without retraining. Code 51 audits regularization of the piDMD fits against fixed spectral references. Code 52 compares ordinary DMD with soft and exact shift constraints in one fixed basis and window. Code 53 prepares and checks a matched NN comparison of operator loss alone against operator plus flow loss. Code 54 trains those two arms with five paired seeds and selects budgets using validation field error. Code 55 consolidates saved choices, final-budget NN results and the improvement-battery controls without rerunning experiments. See the [Kolmogorov run order](kolmogorov_flow/README.md).

Irrational-flow Code 11 compares delay-coordinate DMD with the existing
validation field forecasts, using the same fitting cutoff and validation
origins. It supplies no analytical frequencies and scores no test targets.
See the [delay-baseline instructions and papers](kinematic_irrational_long/README.md).

## Thesis manuscript

[thesis/](thesis/) holds the LaTeX source, bibliography, figures and a compiled PDF of the manuscript, so the text and the code that produced its results live together. See its README for how it is kept in step with Overleaf.

## Running the experiments

In MATLAB, set **Current Folder** to the experiment folder before running a script. Most early scripts use relative filenames and write outputs under the Current Folder. Kolmogorov Codes 30–61 look under `/MATLAB Drive/kolmogorov_high_rank_results` and provide file-selection dialogs when saved inputs are elsewhere. On desktop MATLAB, run `setenv('THESIS_DRIVE_ROOT','/Users/<you>/MATLAB-Drive')` first so those scripts and Code 1's BIN reader use the synced MATLAB Drive folder instead (see `thesis_drive_root.m`). Codes 62–72 read and write under `fullfile(userpath,'drive_mirror')`.

For example, starting from the repository root:

```matlab
cd('scalar_pulse')
run('scalar_pulse_01_dmd.m')
```

To switch to another experiment folder:

```matlab
cd('../kinematic_irrational_long')
run('kinematic_irrational_long_02_dmd.m')
```

The Kolmogorov folder contains the scripts only. Its BIN dataset and generated MAT files must be supplied separately when running those experiments. Code 54 defaults to recovering saved runs without refitting. Its ten runs and result recovery completed successfully. Code 55 reads the saved summary files and exports consolidated tables and PDFs. The Kolmogorov README lists inputs and output locations.

Start with the lower-numbered scripts when generating results from scratch. Some later scripts load saved MAT files from earlier stages; the checked-in results can be used where those inputs are already available. Neural-network scripts require MATLAB Deep Learning Toolbox.

Rerunning a script can update its saved results or create additional plots and tables in its experiment folder. Keep the saved MAT files with their corresponding scripts.

## MATLAB flow generator

[diablo_matlab/](diablo_matlab/) contains the MATLAB translation of the supplied two-dimensional Diablo turbulence solver, the original inputs and restart files, verification references, and source attribution.

From the repository root:

```matlab
cd('diablo_matlab')
run('run_diablo_matlab.m')
```

The launcher runs verification and then a 20-step simulation with MATLAB figures. The port uses code0's rescaling forcing, which does not reproduce the original BIN record; the records used from Code 62 on are generated by the original Fortran solver with its random-phase forcing line (builds and inputs in [diablo_matlab/fortran_check/](diablo_matlab/fortran_check/README_inputs.md)). Full-run settings and retained source conventions are documented in the [solver README](diablo_matlab/README.md). Generated simulation files under `diablo_matlab/runs/` are ignored by Git.
