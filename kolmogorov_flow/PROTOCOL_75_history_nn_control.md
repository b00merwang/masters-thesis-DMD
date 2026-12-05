# Code 75 protocol: operator-history NN control at rank 200 on the long runs

Written and committed before the run. Validation only (run 3); run 4, the
untouched test already used once by Code 74, is not read.

## Question

Does the operator-history NN (Ã in, Ã out) also work once given what made
the snapshot NN work: rank 200 and the long runs? Same data, basis,
window, origins and scoring as Code 73; only the forecaster differs.

## Method

- Ã_k = exact rank-200 piDMD fit (Code 71 basis, w = 50) for every window
  in runs 1–2 (after the Code 71 discard) and as needed in run 3.
- Input: standardized Ã_k and its four previous scaled changes (the Code 64
  history arm, 5 × 2,424 = 12,120 inputs). Output: residual for Ã_{k+1}.
  One tanh layer, width 32, zero-initialized output (iteration 0 = frozen
  DMD), Code 64/67 one-step loss (operator term + flow term, block by
  block), l2 = 1e-6, L-BFGS strong-Wolfe, at most 600 iterations,
  checkpoints every 10, patience 100, seeds 1–5, five-seed ensemble.
- Training targets: every second window in runs 1–2 up to the last 1,000
  saves of run 2 (memory; no input-noise copies, unlike Code 64).
- Checkpoint: lowest pooled 20-step resolved-state error ratio (forecast
  vs repeat-last) on the Code 71 holdout (last 1,000 saves of run 2,
  origins every 25). Iteration 0 eligible.
- Scales from the training targets only.

## Reported

Run-3 standard_Q at 1, 5, 10, 20 steps and wins over persistence, beside
the Code 73 NN snapshot model (0.469 at 20 steps), persistence (0.511),
frozen DMD and measured operators. No gate: this is a control, and no
test follows from it.

Note added before the run: the first Code 73 origin (save 51) has no
operator history (it needs windows ending at saves 47–51), so Code 75 scores
the other 234 run-3 origins; the references are recomputed on those 234.

## Outcome (recorded after the run)

Run 2026-12-05 (`long_75/console.txt`). With the long-run basis, q = 2,566
(12,830 inputs). All five seeds kept iteration 0: training made the holdout
rollouts diverge (ratios 80–240 against 3.70 for frozen DMD), so the
history NN equals frozen DMD.

| method (234 run-3 origins) | Q at 1 | Q at 5 | Q at 10 | Q at 20 | beats persistence |
|---|---|---|---|---|---|
| History NN (operators in, operator out) | 0.1197 | 0.3890 | 0.7111 | 2.0168 | 0 / 234 |
| Frozen DMD | 0.1197 | 0.3890 | 0.7111 | 2.0168 | 0 / 234 |
| Persistence | 0.1049 | 0.2711 | 0.3886 | 0.5112 | – |
| NN snapshot model + refit (Code 73, 235 origins) | 0.0974 | 0.2444 | 0.3626 | 0.4694 | 195 / 235 |
| Measured future operators | 0.0847 | 0.1563 | 0.2160 | 0.2794 | 234 / 234 |

With the same rank, data and scoring under which the snapshot NN beats
persistence, the operator-history NN learns nothing usable.
