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

## Outcome (recorded after the single run, 2026-12-08)

234 run-4 origins (`long_89_console.txt`). Checks: DMD-100 retraining
reproduces Code 86 on run 3 (0.4328); persistence (0.5712), frozen DMD
(5.0898) and measured future operators (0.2935) reproduce Code 74 exactly.

| run 4, 234 origins | Q at 1 | Q at 5 | Q at 10 | Q at 20 | beats persistence | confirmed |
|---|---|---|---|---|---|---|
| **Snapshot NN alone, d = 5 (primary)** | 0.1080 | 0.2611 | 0.3818 | **0.4976** | 223 | yes |
| Snapshot NN + refit, d = 5 | 0.1095 | 0.2724 | 0.3996 | 0.5174 | 208 | yes |
| NN alone, DMD-100 subspace | 0.1557 | 0.2643 | 0.3759 | 0.4923 | 213 | yes |
| Global DMD alone | 0.1253 | 0.2858 | 0.4043 | 0.5269 | 234 | yes |
| Feedback DMD (Oakley) | 0.1332 | 0.4490 | 0.8368 | 4.18 | 0 | no |
| Frozen DMD | 0.1332 | 0.4503 | 0.8554 | 5.09 | 0 | no |
| Measured future operators | 0.0914 | 0.1678 | 0.2295 | 0.2935 | 234 | – |
| Persistence | 0.1161 | 0.2984 | 0.4299 | 0.5712 | – | – |
| Projection floor | 0.0668 | 0.0669 | 0.0669 | 0.0668 | – | – |

Code 74 (same origins): d = 2 NN + refit 0.5275, linear + refit 0.5489.

Operator error against measured future operators:

| method | 1 | 5 | 10 | 20 |
|---|---|---|---|---|
| Snapshot NN + refit, d = 5 | 0.1029 | 0.2776 | 0.4312 | 0.6158 |
| Feedback DMD (Oakley) | 0.1375 | 0.3233 | 0.4698 | 0.6658 |
| Frozen DMD | 0.1910 | 0.4097 | 0.5471 | 0.6976 |

DMD-100 below NN alone at 131 of 234 origins.

**Reading.** Every run-3 finding holds on run 4:
1. Primary confirmed: the snapshot NN alone beats persistence by 13% at 20
   steps (0.498 vs 0.571) and at 223/234 origins, improving on Code 74's
   d = 2 NN + refit (0.528).
2. NN + refit is again slightly worse on the field than NN alone, but gives
   the best operator forecasts (half of frozen DMD's one-step operator
   error; below feedback and frozen at every horizon).
3. DMD-100 is again best at 20 steps (0.492 vs 0.498; 131/234, a small
   margin) and again worse at short horizons (projection floor).
4. The global DMD operator alone beats persistence at every origin (234/234),
   as on run 3; window DMD diverges, and feedback DMD stays near frozen DMD
   (4.18 vs 5.09).
