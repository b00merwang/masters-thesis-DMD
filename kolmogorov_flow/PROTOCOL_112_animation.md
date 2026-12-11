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
