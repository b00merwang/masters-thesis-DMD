# Code 87 protocol: global DMD backbone + NN correction

Written and committed before the run (queued behind Codes 85 and 86).
Validation only (run 3); run 4 is not read.

## Question

Can the eigenvalues of DMD (frequencies and growth rates) help the forecast
when they are built in as structure? Each step is the global DMD prediction
plus a learned correction:

  x̂_{t+1} = A_g x_t + NN(x_t, …, x_{t−4})

A_g is one global piDMD operator (all global eigenvalues |λ| < 1 in Code 80,
so the backbone is stable). Unlike Code 79 (window operator refit from
predictions, which diverged), A_g is fixed. In global DMD coordinates this is
z_{t+1} = Λ z_t + correction, the same model in a rotated basis.

## Model

Code 84 snapshot NN, d = 5 (rank 200, width 256, zero-initialized output,
l2 = 1e-6, exactly 50 L-BFGS iterations, seeds 1–5, ensemble), same examples
as Code 84 (all t ≥ 5 in the training runs). Only the baseline of the residual
changes: u_{t+1} = scaled(A_g x_t) + NN(·) instead of u_t + NN(·). A_g is the
exact global piDMD fit on the training pairs of the same phase (without the
holdout for selection; all of runs 1–2 for the final model).

## Selection (runs 1–2 only)

Train on runs 1–2 without the last 1,000 saves of run 2; Code 84 holdout
origins (10, 35, …) and free-run ratio to persistence. **Rule:** the backbone
counts as helping if its 20-step holdout ratio is more than 1% below Code 84's
d = 5 (0.8660, same training examples and origins).

## Run 3

Retrain on all of runs 1–2; standard_Q at 1, 5, 10, 20 steps on the 235 Code 73
origins, wins over persistence, per-origin comparison with Code 84's NN alone
(0.4405, recomputed); the global DMD operator alone (x_{t+h} = A_g^h x_t) as
reference.

## Outcome (recorded after the run)

Run 2026-12-08 (`long_87/console.txt`). Global operators stable (max |λ| =
0.9997).

Holdout: backbone ratio [0.805 0.920 0.914 0.861] vs Code 84 d = 5 at 0.866
(20 steps): 0.6% lower, **does not pass** the 1% rule.

Run 3 (235 origins):

| model | Q at 1 | Q at 5 | Q at 10 | Q at 20 | beats persistence |
|---|---|---|---|---|---|
| Global DMD backbone + NN | 0.0977 | 0.2324 | 0.3396 | 0.4385 | 224 |
| NN alone, d = 5 (Code 84) | 0.0970 | 0.2319 | 0.3401 | 0.4405 | 227 |
| **Global DMD alone** | 0.1148 | 0.2592 | 0.3642 | **0.4692** | **235** |
| Persistence | 0.1049 | 0.2708 | 0.3882 | 0.5106 | – |

Backbone below NN alone at 134 of 235 origins.

Reading, as stated in advance: the backbone does not count as helping (holdout
gain 0.6%; run-3 gain 0.5%, 134/235). Unplanned but notable: the global DMD
operator alone, with no learning, beats persistence at every one of the 235
origins at 20 steps (0.469 vs 0.511), whereas window DMD diverges (frozen 2.02).
A single stable global operator is a strong long-horizon baseline.
