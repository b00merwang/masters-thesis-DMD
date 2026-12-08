# Code 85 protocol: DMD features as extra NN inputs (operators in, state out)

Written and committed before the run. Validation only (run 3); run 4 is not
read. Option A of the Dec 8 discussion.

## Question

The window operator Ã_k summarizes the last 51 states (about 10 time units),
while the snapshot NN sees 5 (about 1 time unit). Does giving the NN DMD
information as extra inputs, which it may use or ignore, improve the state
forecast?

## Models (same examples, same NN)

Code 84's chosen model: rank 200, d = 5 input states, one tanh layer of width
256, zero-initialized residual output u_{t+1} = u_t + NN(·), l2 = 1e-6, exactly
50 L-BFGS iterations, seeds 1–5, ensemble. All three use the same training
examples (t ≥ 51, so every example has a full window):

- **Base:** inputs [u_t; …; u_{t−4}] (1,000).
- **A1:** base inputs plus the scaled DMD one-step prediction (Ã_t x̃_t − μ)/σ
  (1,200).
- **A2:** base inputs plus f_t = diag(W⁻¹ Ã_t W), standardized with training
  statistics (1,200), where W is Code 80's fixed real DMD basis: how each
  fixed global DMD mode evolves under the current window operator.

Ã_t is the exact rank-200 piDMD fit (w = 50) on the window ending at t. During
a forecast the window is updated with the NN's own predictions and Ã refit at
each step, so the features use only past and predicted states.

## Selection (runs 1–2 only)

Train each model on runs 1–2 without the last 1,000 saves of run 2 (scaling
and feature statistics from that set). Holdout: last 1,000 saves of run 2,
origins every 25 with a full window; free-run state error relative to
persistence at 1, 5, 10, 20 steps. **Rule:** a DMD variant counts as helping
if its 20-step holdout ratio is more than 1% below Base's.

## Run 3 (all three, retrained on all of runs 1–2)

Field standard_Q at 1, 5, 10, 20 steps on the 235 Code 73 origins, wins over
persistence, and per-origin comparison of A1 and A2 against Base. Only
variants that passed the holdout rule count as a result; the others are
reported as context.

## Outcome (recorded after the run)

Run 2026-12-08 (`long_85/console.txt`).

Holdout (ratio to persistence):

| model | 1 step | 5 steps | 10 steps | 20 steps | passes rule |
|---|---|---|---|---|---|
| Base | 0.803 | 0.918 | 0.930 | 0.878 | – |
| A1: + DMD one-step prediction | 0.787 | 0.932 | 0.963 | 0.897 | no |
| A2: + global-mode dynamics | 0.837 | 0.936 | 0.952 | 0.912 | no |

Run 3 (235 origins):

| model | Q at 1 | Q at 5 | Q at 10 | Q at 20 | beats persistence | below Base |
|---|---|---|---|---|---|---|
| Base | 0.0970 | 0.2321 | 0.3403 | 0.4403 | 225 | – |
| A1 | 0.0954 | 0.2320 | 0.3447 | 0.4509 | 212 | 39 |
| A2 | 0.0994 | 0.2371 | 0.3465 | 0.4495 | 214 | 53 |
| Persistence | 0.1049 | 0.2708 | 0.3882 | 0.5106 | – | – |

Reading, as stated in advance: neither DMD variant passes; run 3 agrees (A1
and A2 are below Base at only 39 and 53 of 235 origins at 20 steps). The DMD
one-step prediction helps slightly at one step (0.0954 vs 0.0970) and hurts
afterwards, consistent with the features degrading once the window contains
predicted states. The window operator's information is already contained in
the recent states the NN sees.
