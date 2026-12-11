# Code 108: would a bigger NN beat the Koopman model? (pre-registered, committed before the run)

Why: Code 103 showed the snapshot NN trained with the 20-step loss ties the Koopman model. That NN kept the Code 77
architecture (one tanh layer of 256 units), while the Koopman model had an improvement search (Code 98). The headline
"Koopman matches the NN" needs a check that a larger NN does not win.

Candidates (all d = 5 snapshot inputs, residual output, zero-initialised last layer, Code 77 normalisation, trained
with the Code 103 recipe: 20-step relative loss, Adam, one-cycle lr_max 1e-3, batch 5000, 100 epochs, weight decay 1e-6;
lr_max 3e-4 fallback if a loss becomes non-finite):
- base: 1 x 256 tanh (Code 103 architecture)
- wide: 1 x 512 tanh
- deep2: 2 x 256 tanh
- deep3gelu: 3 x 256 GELU
Selection: each trained with seeds 1-2 on runs 1-2 minus the last 1000 saves of run 2; score = pooled 20-step POD-space
error / persistence on the held-out 1000 saves (origins every 20). A bigger architecture is selected only if its
score is more than 1% below base; otherwise base is kept, the study stops, and "Koopman matches the NN" stands.
(The normalisation m0, bs comes from all of runs 1-2, as in Codes 77 and 103.)

If a bigger architecture is selected: retrain it on all of runs 1-2 with seeds 1-5 (ensemble average), score on runs 3
and 4 (20-step standard_Q, as Code 103) against the Koopman multi-step model (Code 98) and the base NN (Code 103).
Decision: gain g = (Q20(bigger NN) - Q20(Koopman)) / Q20(bigger NN) with the Code 103 block bootstrap, on each run.
- "bigger NN beats Koopman": g < -1% with interval below 0 on both runs 3 and 4
- "Koopman beats the bigger NN": g > 1% with interval above 0 on both runs
- otherwise "tie: Koopman matches the bigger NN".
Run 5 is not used (read twice). Runs 6 and 7 are incomplete and unread; not used.
A smoke test (1 epoch, seed 1, holdout only) checked the code; it read no test data.

## Outcome (2026-12-10, run once)
Run-2 holdout, 20-step error / persistence (2 seeds each): base 0.9002, wide 0.9222, deep2 0.9043, deep3gelu 0.9294.
No bigger architecture beats base; base kept and the study stopped by the pre-registered rule (runs 3 and 4 not scored).
**"Koopman matches the NN" stands**: larger snapshot NNs trained with the same 20-step loss did not improve on the
Code 103 network.
