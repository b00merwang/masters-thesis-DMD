# Master's Thesis: Dynamic Mode Decomposition

MATLAB experiments on Dynamic Mode Decomposition (DMD) and neural-network forecasting for scalar signals and velocity fields.

## Use of ChatGPT Edu

ChatGPT Edu was used to generate and revise MATLAB code for the experiments in this repository.

## Repository layout

| Folder | Experiments | MATLAB scripts | Saved MAT files |
| --- | --- | ---: | ---: |
| [scalar_pulse/](scalar_pulse/) | Scalar pulse: DMD, neural networks, seeds, windows, time steps, and signal forecasts | 7 | 0 |
| [pulsating_flow/](pulsating_flow/) | Pulsating velocity field: SVD, DMD, and neural-network forecasting | 6 | 1 |
| [kinematic_flow/](kinematic_flow/) | Kinematic flow with a rational frequency ratio: window comparisons, loss functions, diagnostics, and evaluation | 11 | 5 |
| [kinematic_irrational/](kinematic_irrational/) | Kinematic flow with an irrational frequency ratio: SVD, DMD, neural networks, and diagnostics | 5 | 5 |
| [kinematic_irrational_long/](kinematic_irrational_long/) | Longer-record irrational-frequency flow: training, validation, future tests, and a delay-DMD baseline | 11 | 11 |
| [kolmogorov_flow/](kolmogorov_flow/) | Kolmogorov flow: POD, rank sweeps, ordinary and shift-constrained piDMD, neural-network forecasting, and diagnostics | 55 | 0 |

Each folder keeps its scripts and saved results together. Counts above cover numbered experiment scripts. The Kolmogorov folder also includes `readdens.m`, `export_new_kolmogorov_plots.m`, replot helpers for Codes 44 and 52, and saved-run check/recovery helpers for Code 54.

Kolmogorov Codes 30–41 cover the higher-rank and shift-constrained piDMD experiments. Codes 42–49 compare coefficient coupling, window length, linear controls, and recursive NN training. Code 50 consolidates the saved validation results without retraining. Code 51 audits regularization of the piDMD fits against fixed spectral references. Code 52 compares ordinary DMD with soft and exact shift constraints in one fixed basis and window. Code 53 prepares and checks a matched NN comparison of operator loss alone against operator plus flow loss. Code 54 trains those two arms with five paired seeds and selects budgets using validation field error. Code 55 consolidates saved choices, final-budget NN results and the improvement-battery controls without rerunning experiments. See the [Kolmogorov run order](kolmogorov_flow/README.md).

Irrational-flow Code 11 compares delay-coordinate DMD with the existing
validation field forecasts, using the same fitting cutoff and validation
origins. It supplies no analytical frequencies and scores no test targets.
See the [delay-baseline instructions and papers](kinematic_irrational_long/README.md).

## Thesis manuscript

[thesis/](thesis/) holds the LaTeX source, bibliography, figures and a compiled PDF of the manuscript, so the text and the code that produced its results live together. See its README for how it is kept in step with Overleaf.

## Running the experiments

In MATLAB, set **Current Folder** to the experiment folder before running a script. Most early scripts use relative filenames and write outputs under the Current Folder. Later Kolmogorov scripts look under `/MATLAB Drive/kolmogorov_high_rank_results` and provide file-selection dialogs when saved inputs are elsewhere. On desktop MATLAB, run `setenv('THESIS_DRIVE_ROOT','/Users/<you>/MATLAB-Drive')` first so those scripts and Code 1's BIN reader use the synced MATLAB Drive folder instead (see `thesis_drive_root.m`).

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

The launcher runs verification and then a 20-step simulation with MATLAB figures. The MATLAB checks and short run passed. A comparison against execution of the original Fortran solver remains outstanding. Full-run settings and retained source conventions are documented in the [solver README](diablo_matlab/README.md). Generated simulation files under `diablo_matlab/runs/` are ignored by Git.
