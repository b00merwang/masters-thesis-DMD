# Code 115: a larger learned Koopman dictionary (pre-registered, committed before the run)

**Question.** Random features beat the learned Koopman model, but at unequal size: 5000 random against 200 learned
coordinates (Codes 98, 110). Does a learned dictionary of 1000 features, trained the same way, close the gap?

**Model.** Code 98's chosen configuration, unchanged: 20-step (multistep) loss, K = Psi_Y pinv(Psi_X) inside the loss,
4 x 200 GELU network, Adam one-cycle (peak 1e-3), batch 5000, 300 epochs, lambda = 1, weight decay 1e-6, trained on all
of runs 1-2. **Only change: 1000 learned features instead of 200** (lifted dimension 1200 instead of 400). Five seeds,
ensemble-averaged forecasts, matrix powers. No tuning, no holdout selection (Code 98's selection stands).

**Smoke test (2026-12-15, before this protocol).** Two epochs: 39 s for 1000 features (about 1.6 h per seed at 300 epochs),
113 s for 2000 features (about 4.7 h per seed); K finite. Plan chosen by Brandon: 1000 features only, five seeds
(about 8 h). 2000 features not run.

**Comparators (refitted in double precision, no tuning).** Random features N = 5000 at Code 110's setting (fourier,
scale 0.25, ridge 1e-6); random features N = 1000 at Code 109's setting (fourier, scale 0.5, pseudo-inverse); learned
200 features (Code 98 models); snapshot NN with the 20-step loss (Code 103 models); persistence.

**Scoring.** 20-step standard_Q against the actual field on runs 3 and 4, origins every 20 saves from save 51, block
bootstrap (blocks of 5 origins, 10,000 resamples), as Codes 110 and 114. Runs 5, 6 and 7 are not read.

**Decision (primary: learned 1000 vs random 5000, runs 3 and 4).**
- "learned beats random": learned better by > 1% with interval below 0 on both runs;
- "random beats learned": random better by > 1% with interval above 0 on both runs;
- otherwise "tie".
Reported without rules: learned 1000 vs random 1000 (matched size), vs learned 200, vs the NN; max |eig(K)|.

**Checkpointing.** Each trained seed is saved (long_115/model_1000_seedS.mat); an interrupted run resumes and retrains
nothing already saved.

## Outcome (recorded after the run, 2026-12-15)

Ran on the Mac 08:10-16:59 (five seeds, 1.3-1.4 h each; two pauses from sleep/battery, no recomputation). Final training
loss 0.854-0.855 for every seed (Code 98's 300 epochs; still falling slightly at epoch 300). max |eig(K)| = 1.000.
Comparators reproduce earlier scores (learned 200: 0.425 / 0.487; random 5000: 0.415 / 0.474; NN: 0.425 / 0.485).

20-step standard_Q:

| Forecast | Run 3 (235 origins) | Run 4 (234 origins) |
|---|---|---|
| Learned, 1000 features (20-step loss) | 0.4258 | 0.4884 |
| Learned, 200 features (Code 98) | 0.4250 | 0.4866 |
| Random features, N = 5000 (Code 110) | 0.4145 | 0.4741 |
| Random features, N = 1000 (Code 109 setting) | 0.4370 | 0.4949 |
| Snapshot NN, 20-step loss (Code 103) | 0.4246 | 0.4846 |
| Persistence | 0.5106 | 0.5712 |

Learned 1000 relative to each comparator (negative = learned 1000 better; 95% block-bootstrap interval):

| | Run 3 | Run 4 |
|---|---|---|
| vs random 5000 (primary) | +2.7% [+2.1, +3.4] | +3.0% [+2.3, +3.7] |
| vs random 1000 (matched size) | -2.6% [-3.2, -2.0] | -1.4% [-1.9, -0.8] |
| vs learned 200 | +0.2% [-0.1, +0.6] | +0.3% [-0.1, +0.7] |
| vs snapshot NN | +0.1% [-0.6, +0.9] | +0.4% [-0.5, +1.2] |

**Decision (pre-registered rule): "random (N = 5000) beats learned (1000 features)".**

Reading: five times more learned features changes nothing (tie with learned 200 and with the NN), while random features
keep improving with N. At matched size learned still beats random (by 1.4-2.6%). So learning buys compactness, not
accuracy, and the size objection to the random-feature result is answered. Caveat: Code 98's settings were not retuned
for 1000 features and the loss was still falling at epoch 300; this works against the learned model.
