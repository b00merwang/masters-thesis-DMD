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
| [kinematic_irrational_long/](kinematic_irrational_long/) | Longer-record irrational-frequency flow: training, validation, and fresh tests | 10 | 11 |
| [kolmogorov_flow/](kolmogorov_flow/) | Kolmogorov flow: POD, windowed DMD, neural-network forecasting, and spectral diagnostics | 29 | 0 |

Each folder keeps its scripts and saved results together. Original filenames and numeric prefixes are preserved.

## Running the experiments

In MATLAB, set **Current Folder** to the experiment folder before running a script. The scripts use relative filenames for other scripts and saved results, and write outputs under the Current Folder.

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

The Kolmogorov folder contains the scripts only. Its BIN dataset and generated MAT files must be supplied separately when running those experiments.

Start with the lower-numbered scripts when generating results from scratch. Some later scripts load saved MAT files from earlier stages; the checked-in results can be used where those inputs are already available. Neural-network scripts require MATLAB Deep Learning Toolbox.

Rerunning a script can update its saved results or create additional plots and tables in its experiment folder. Keep the saved MAT files with their corresponding scripts.
