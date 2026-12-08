# Code 89 protocol: final look at run 4 for the fixed models of Codes 77–88

Written and committed before the run. Run once (the script refuses to run
again).

## Status of run 4

Run 4 was read once, in Code 74 (linear snapshot model + refit and the d = 2
snapshot NN + refit). Those results stand unchanged. This is a **second**
look, disclosed as such. Every model below was fixed on runs 1–3 before this
protocol was written; nothing is trained, tuned or chosen on run 4, and no
model is dropped after the run.

## Models (all trained on runs 1–2 only)

1. **Primary: snapshot NN alone, d = 5** (Code 77 networks, chosen in Codes
   77/84), loaded from `long_77_models.mat` unchanged.
2. **Snapshot NN + refit, d = 5** (same networks; exact rank-200 piDMD refit,
   w = 50, on the window with the predicted snapshots appended). Gives the
   operator forecasts.
3. **NN alone in the DMD-100 subspace** (Code 86). Retrained with Code 86's
   settings and seeds (training-only basis W); Code 88 showed this
   retraining reproduces Code 86 exactly (run 3: 0.4328). The run-3 score is
   printed as a check.
4. **Global DMD alone** (A_g fit on runs 1–2), loaded from
   `long_87_models.mat`.
5. **Feedback DMD** (Oakley; Code 83) and **frozen DMD**.
6. References: persistence, measured future operators, projection floor;
   Code 74's d = 2 NN + refit (0.5275) and linear model (0.5489) quoted.

## Data and scoring

Exactly as Code 74: run 4 projected onto the Code 71 rank-200 basis; origins
every 20 saves from save 51 (234 origins); standard_Q at 1, 5, 10, 20 steps;
wins over persistence per origin (20-step Q). Operator error against the
measured future operators (as Code 81/83) for NN + refit, feedback DMD and
frozen DMD.

## Pass rule (per learned or DMD method, as Code 74)

Confirmed if the 20-step standard_Q is below persistence **and** the method
beats persistence at more than half of the origins.

Also reported, without a pass rule:
- DMD-100 below NN alone: pooled 20-step Q and per-origin count (run 3:
  0.4328 vs 0.4405, 147/235 against POD-100; this compares with the rank-200
  NN).
- Global DMD alone vs persistence (run 3: 235/235).
- Operator error at 1 and 20 steps: NN + refit vs feedback vs frozen (run 3:
  0.099/0.615 vs 0.135/0.660 vs 0.187/0.688).

Results are reported as they come out, including any reversal of a run-3
finding.
