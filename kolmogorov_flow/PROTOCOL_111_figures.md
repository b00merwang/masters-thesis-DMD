# Code 111: standard figure set (descriptive; no decision rule)

Figures for the thesis and talk, from run 3 (validation) only, with fixed models; no training (the random-feature
model is refitted exactly as Code 109: N = 2000, tanh, scale 0.5, seeds 1-5). Errors are against the actual simulated
field (POD forecast error plus truncation error, as standard_Q). Figures: error vs forecast time; distribution over
starting points; parity plots for the most energetic POD coefficient; flow fields (truth, forecasts, errors) at
0.2, 2 and 4 time units for the median-error start; kinetic-energy spectrum at 4 time units; error along the run;
vorticity snapshots (truth, forecasts, errors) and a data figure (true vorticity over time; actual vs rank-200 POD field); training curves from saved histories (Codes 90, 103; Code 98 saved none); ablation and cost bar charts from recorded
numbers. Output: drive_mirror/long_111.

## Amendment (2026-12-10): vorticity sign and labels (Code 111b)
The vorticity figures plotted u_z - w_x, the negative of the thesis's definition omega = w_x - u_z (colours flipped).
vortField fixed; fig_vorticity_fields and fig_data_and_pod replotted by kolmogorov_flow_111b_replot.m (same start, same models,
no new data). Ablation label "Plain DMD" -> "Plain DMD (no constraint)" (it is Code 90's unconstrained DMD, 0.4695; global piDMD is 0.4692).
Cost axis widened so the 48.0 ms label is not clipped. No numbers changed.
