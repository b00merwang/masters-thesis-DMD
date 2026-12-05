# Code 76 protocol: state-input operator NN at rank 200 on the long runs

Written and committed before the run. Validation only (run 3); run 4, the
untouched test already used once by Code 74, is not read.

## Question

The state-input operator NN (Ã and recent states in, Ã out) is the model
confirmed on the irrational flow (Codes 17–18). On Kolmogorov it failed
at rank 50 (Code 64) and at rank 200 on the short record (Code 67), both
before the long runs showed the short record was the limit (Code 71).
Does it work given the long runs? Same data, basis, window, origins and
scoring as Codes 73 and 75; only the forecaster input differs from Code 75.

## Method

- Ã_k = exact rank-200 piDMD fit (Code 71 basis, w = 50) for every window
  in runs 1–2 (after the Code 71 discard) and as needed in run 3.
- Input: standardized Ã_k and the six latest POD states, each mode divided
  by its training standard deviation (the Code 67 `stateInput`,
  q + 6r = 2,566 + 1,200 = 3,766 inputs). Output: residual for Ã_{k+1}.
- Everything else as Code 75: one tanh layer, width 32, zero-initialized
  output (iteration 0 = frozen DMD), one-step operator + flow loss (block
  by block), l2 = 1e-6, L-BFGS strong-Wolfe, at most 600 iterations,
  checkpoints every 10, patience 100, seeds 1–5, five-seed ensemble.
- Training targets: every second window in runs 1–2 up to the last 1,000
  saves of run 2 (same targets as Code 75, so the comparison is controlled).
- Checkpoint: lowest pooled 20-step resolved-state error ratio (forecast
  vs repeat-last) on the Code 71 holdout (last 1,000 saves of run 2,
  origins every 25). Iteration 0 eligible.
- Scales (operator and state) from the training targets only.
- During a forecast the predicted Ã advances the state, and the new state
  enters the next input (as in Code 67).

## Reported

Run-3 standard_Q at 1, 5, 10, 20 steps and wins over persistence, on all
235 Code 73 origins (the input needs no operator history), beside the
Code 73 snapshot NN (0.469 at 20 steps), Code 75 history NN, persistence,
frozen DMD and measured operators.

## Reading (stated in advance)

- Passes on run 3 (20-step error below persistence, wins at more than half
  the origins): the state-input NN also works on Kolmogorov once data are
  sufficient. A run-4 test would then need its own protocol; run 4 has
  already been read once, so it would be reported as a second look.
- Fails: the operator-output route remains worse than predicting the
  snapshot and refitting, at the same data and rank.

## Outcome (recorded after the run)

Run 2026-12-05 (`long_76/console.txt`). 9,200 training targets, 3,766
inputs. All five seeds kept iteration 0: training made the holdout
rollouts diverge (ratios 34–330 against 3.70 for frozen DMD), so the
state-input NN equals frozen DMD.

| method (235 run-3 origins) | Q at 1 | Q at 5 | Q at 10 | Q at 20 | beats persistence |
|---|---|---|---|---|---|
| State-input NN (operator + states in, operator out) | 0.1197 | 0.3894 | 0.7117 | 2.0151 | 0 / 235 |
| Frozen DMD | 0.1197 | 0.3894 | 0.7117 | 2.0151 | 0 / 235 |
| Persistence | 0.1049 | 0.2708 | 0.3882 | 0.5106 | – |
| NN snapshot model + refit (Code 73) | 0.0974 | 0.2444 | 0.3626 | 0.4694 | 195 / 235 |
| Measured future operators | 0.0847 | 0.1562 | 0.2158 | 0.2792 | 235 / 235 |

Fails, as read in advance: with the long runs, at the same rank and data
under which the snapshot NN beats persistence, the operator-output route
still learns nothing usable. Seeing the states is not enough; predicting
the snapshot and refitting is what works on Kolmogorov.
