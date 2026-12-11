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

## Outcome (2026-12-10, run once; 2,493 s training)
Undertraining check: loss drop over the last 10 epochs 0.07-0.13% per seed (< 1%), not flagged.

| 20-step standard_Q | Run 3 | Run 4 | Run 5 |
|---|---|---|---|
| Koopman, multi-step loss (Code 98) | 0.4250 | 0.4866 | 0.4335 |
| Snapshot NN, multi-step loss (new) | 0.4246 | 0.4846 | 0.4320 |
| Snapshot NN, one-step loss (Code 77) | 0.4405 | 0.4976 | 0.4446 |
| Persistence | 0.5106 | 0.5712 | 0.5136 |

Koopman vs NN-ms gain at 20 steps: run 3 -0.1% [-0.7%, 0.9%], run 4 -0.4% [-0.9%, 0.8%],
run 5 -0.4% [-1.0%, 0.7%]; Koopman better at 124/235, 116/234, 128/247 origins.
NN-ms vs one-step NN: 3.6%, 2.6%, 2.8%. Both multi-step models are worse than the one-step NN at 1 step.

**Primary decision (run 5): tie.** The earlier Koopman gain over the snapshot NN (Codes 98-100) is
attributed to the 20-step training loss, not to the linear Koopman structure. With the same loss, the
linear Koopman forecaster ties the nonlinear snapshot NN on all three runs.

## Addendum (2026-12-10): origins beating persistence (from long_103_results.mat, per-origin errors; no new run)
| | Run 3 | Run 4 | Run 5 |
|---|---|---|---|
| Koopman, multi-step loss | 225 / 235 | 223 / 234 | 240 / 247 |
| Snapshot NN, multi-step loss | 221 / 235 | 216 / 234 | 234 / 247 |
| Snapshot NN, one-step loss | 227 / 235 | 223 / 234 | 239 / 247 |
Koopman and one-step NN counts agree with Codes 98, 99 and 100.
