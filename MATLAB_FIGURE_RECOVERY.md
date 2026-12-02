# Recover the original MATLAB figures

Download `replay_original_matlab_plots.m` into MATLAB. Point it at the folder containing your saved experiment results; subfolders are searched.

```matlab
figure_bank = replay_original_matlab_plots('/MATLAB Drive');
```

To recover one experiment family:

```matlab
figure_bank = replay_original_matlab_plots('/MATLAB Drive','kolmogorov_flow');
```

The utility contains the original plotting sections from the 68 numbered experiment scripts at commit `fdf76f74b46558eccfb905dce1bb5b7b0d4ad0cb`. It does not execute those scripts or modify them. The standalone `readdens.m` reference script is excluded.

## Output

A new timestamped folder and ZIP contain:

- Native `.fig` files that open in MATLAB.
- Vector PDF and 300 dpi PNG exports of the same figures.
- `figure_manifest.csv`: each figure's script, source URL, titles, and filenames.
- `recovery_report.csv`: completed scripts, missing results, and replay or export failures.

Figures are exported one experiment at a time and then closed to keep the graphics client responsive. The first recovered figure opens in MATLAB when the batch finishes. Open any saved `.fig` file to review the others.

## What can be recovered

53 scripts contain explicit result saves, covering up to 132 original figures. Recovery depends on those MAT files being retained and matching the source version. Some test plots were conditional in the original scripts.

The following 15 early scripts did not save their results automatically:

- `scalar_pulse_01_dmd` through `scalar_pulse_07_w1_signal`.
- `pulsating_flow_01_svd` through `pulsating_flow_05_multistep_training`.
- `kinematic_flow_01_svd` through `kinematic_flow_03_windows`.

For one of these early scripts, a separately retained **full workspace from that exact run** can be used if named `<script_name>_workspace.mat`. Do not rename unrelated result files to fill these gaps. Closed figures without retained plotting data cannot be recovered from the source alone.

When several copies of a result filename exist, the utility stops that script instead of choosing a record. Use a narrower root folder.

## Scope and checks

No training, neural-network evaluation, model selection, BIN loading, or DMD operator fitting is performed. Plotting aliases are restored from saved tables and arrays. A few original plots also require norms, eigenvalues, or propagation of already-saved operator forecasts to reconstruct their displayed curves.

The original plotting commands, labels, and layouts are retained. Original embedded image-export calls and completion messages are replaced by the batch exporter.

The source was checked for balanced MATLAB blocks, unique helper names, expected saved-variable names, and the absence of training and network-evaluation calls. It has **not been executed in MATLAB**. Saved-file versions that differ from the repository may need an adapter correction; those are recorded in `recovery_report.csv`.

No thesis figures are selected in this step.
