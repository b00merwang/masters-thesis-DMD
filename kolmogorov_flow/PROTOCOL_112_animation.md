# PROTOCOL 112 — Animation of the true flow and each model's forecast (descriptive)

Registered 2026-12-10, before running.

**Purpose.** Show visually, for one starting point, how each forecast evolves next to the actual flow. Descriptive only; no decision rule, no new scores.

**Data.** Run 3 (validation) only. The starting point is the median-error start of Code 111 (time 402), chosen by Code 111 before this protocol. No reads of runs 4–7.

**Panels (vorticity, x horizontal).**
1. Actual flow.
2. Actual flow projected on the 200 POD modes (the best any of these models can do).
3. Koopman model, 20-step loss (Code 98).
4. Snapshot NN, 20-step loss (Code 103).
5. Random features, N = 5000 (the Code 110 setting: Fourier, scale 0.25, ridge 1e-6, five seeds, refitted on runs 1–2 in **double** precision).
6. Global DMD (Code 87).

**Horizon.** 60 steps (12 time units). Steps 1–20 are the scored horizon; steps 21–60 are marked on screen as beyond it. Each panel shows its relative error against the actual field at the current frame.

**Output.** drive_mirror/long_112/flow_forecasts_run3.mp4 (10 frames per second) and a still of the last scored frame (step 20).

**Checks.** All forecasts finite at all 60 steps (otherwise the panel is labelled "non-finite" and this is reported). The step-20 errors should agree with Code 111's per-start values for this start (Koopman and NN).

## Outcome (2026-12-10)

- Start: index 2011 (time 402.2), as registered. Random-feature fits (double precision) took 49 s.
- All five forecasts finite at all 60 steps.
- Check against Code 111 (20-step score at this start): Koopman 0.3855 vs 0.3855, NN 0.3860 vs 0.3860 — exact match.
- Relative error against the actual field at steps 1 / 10 / 20 / 40 / 60:
  - truth on 200 POD modes: 0.06 / 0.06 / 0.06 / 0.06 / 0.08
  - Koopman, 20-step loss: 0.09 / 0.39 / 0.51 / 0.72 / 0.83
  - NN, 20-step loss: 0.09 / 0.39 / 0.52 / 0.74 / 0.89
  - random features (5,000): 0.10 / 0.39 / 0.50 / 0.70 / 0.82
  - global DMD: 0.10 / 0.42 / 0.61 / 0.81 / 0.88
- Visual: beyond about 4 time units all learned forecasts lose the fine filaments and settle into a smooth, slowly moving pattern of large vortices; the actual flow keeps its thin shear layers.
- Output: drive_mirror/long_112/flow_forecasts_run3.mp4 (3000×2000, 79 frames at 10 fps; start and step 20 held 1 s), still at step 20.

## Amendment (2026-12-10): vorticity sign
Rerun with omega = w_x - u_z (was u_z - w_x, colours flipped). Same start (index 2011), all forecasts finite, scores match Code 111
again (0.3855 / 0.3860). Errors are sign-independent and unchanged.
