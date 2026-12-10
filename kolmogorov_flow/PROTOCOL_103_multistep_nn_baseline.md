# Code 103: fair baseline — snapshot NN trained with the same 20-step loss (pre-registered, committed before the run)

Why: the Koopman model's gain over the snapshot NN appeared only when its training loss changed from
one step to 20 steps (Code 98: one-step Koopman 0.440 vs NN 0.441; 20-step Koopman 0.425). The NN was
only ever trained on one step. This test gives the NN the same 20-step loss, so the comparison
separates the effect of the model (DMD in learned coordinates) from the effect of the training loss.

NN-ms (new): same architecture and inputs as Code 77 (d = 5 snapshots, one hidden layer of 256 tanh units,
residual output with zero-initialised last layer, same normalisation m0, bs), trained from scratch on all
of runs 1-2 with the Koopman recipe of Code 98 (Adam, one-cycle schedule, lr_max = 1e-3, batch 5000) but
100 epochs instead of 300 (a smoke test on run 1 measured 4.1 s per iteration, so 300 epochs x 5 seeds would
take about 5 hours), weight decay 1e-6, 5 seeds (ensemble average of increments, as Code 77).
Loss: (1/20) sum_{h=1..20} mean ||u_{t+h} - uhat_{t+h}|| / ||u_{t+h}||, with uhat from rolling the network
on its own outputs (same form as the Koopman multi-step term). No hyperparameter search.
Undertraining check (reported, declared now): if any seed's mean loss over its last 10 epochs is more than 1%
below its mean over the 10 epochs before, the NN-ms result is flagged "possibly undertrained"; a Koopman win
is then not counted as settled.
Fallback (declared now): if a seed's loss becomes non-finite, that seed is retrained once with lr_max = 3e-4.

Compared on 20-step standard_Q (pooled, as Codes 98-100): Koopman multi-step (Code 98 models, unchanged),
NN-ms, snapshot NN one-step (Code 77), persistence.

Runs: run 3 (validation), run 4 (repeated check; fifth look), run 5. Run 5 was read once by Code 100; this is
a second reading, for a model trained without any access to it. Stated here so it is not hidden.

Primary decision, on run 5, gain g = (Q20(NN-ms) - Q20(Koopman)) / Q20(NN-ms), with the Code 100
block bootstrap (blocks of 5 origins, 10,000 resamples, rng(1)) of the per-origin gain:
- "DMD gain holds": g > 1% and the 95% interval lies above 0.
- "NN-ms better": g < -1% and the 95% interval lies below 0.
- otherwise "tie": the earlier gain is attributed to the training loss; Koopman ties a multi-step NN.
Runs 3 and 4: same statistics, reported, no separate rule. Also reported: NN-ms vs one-step NN.
